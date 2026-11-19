// shared/qmd/qmd-search.mjs — search the current repository through the QMD daemon, with a CLI fallback.
import { execFileSync, spawn } from 'node:child_process';
import { rmSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { parseArgs } from 'node:util';
import { collectionName, deviceEnv, readJson, runQmdCli, setupStatePath, stateDir } from './qmd-lib.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const daemonFile = () => join(stateDir(), 'daemon.json');

export function toCliResults(items, collection) {
  return items.map((item) => {
    const prefix = `qmd://${collection}/`;
    const path = String(item.file || '').startsWith(prefix) ? item.file.slice(prefix.length) : item.file;
    return { path, line: item.line ?? null, score: item.score, snippet: item.snippet ?? '' };
  });
}

const notRunning = (message, cause) => Object.assign(new Error(message, { cause }), { notRunning: true });

export async function callDaemon(path, body, { file = daemonFile(), fetchImpl = fetch } = {}) {
  const info = readJson(file, null);
  if (!info?.port || !info?.token) throw notRunning('daemon not running');
  let response;
  try {
    response = await fetchImpl(`http://127.0.0.1:${info.port}${path}`, {
      method: 'POST', headers: { 'x-qmd-token': info.token, 'content-type': 'application/json' },
      body: JSON.stringify(body), signal: AbortSignal.timeout(600_000) });
  } catch (error) {
    // fetch rejects with a TypeError when the connection is refused or reset; a timeout is a different error.
    if (error instanceof TypeError) throw notRunning('daemon not reachable', error);
    throw error;
  }
  if (response.status === 403) {
    // Whatever listens there does not know this token, so daemon.json is stale.
    rmSync(file, { force: true });
    throw notRunning('daemon rejected the token');
  }
  if (!response.ok) throw new Error(`daemon answered ${response.status}`);
  return response.json();
}

async function healthy(info, fetchImpl) {
  try {
    const response = await fetchImpl(`http://127.0.0.1:${info.port}/health`, { headers: { 'x-qmd-token': info.token }, signal: AbortSignal.timeout(2000) });
    return response.ok && (await response.json()).service === 'ai-config-qmd';
  } catch {
    return false;
  }
}

export async function startDaemon({ spawnChild = spawn, file = daemonFile(), fetchImpl = fetch } = {}) {
  // After a crash daemon.json keeps the dead daemon's port and token, so a lost race must not trust that token unchecked.
  const staleToken = readJson(file, null)?.token;
  const device = readJson(setupStatePath(), {}).device || 'cpu';
  const child = spawnChild(process.execPath, [join(here, 'qmd-daemon.mjs')], { detached: true, stdio: 'ignore', windowsHide: true, env: deviceEnv(device) });
  let failure = null;
  let lostRace = false; // exit code 0: another launch holds the start lock or a daemon already runs
  child.once('error', (error) => { failure = error; });
  child.once('exit', (code) => {
    if (code === 0) lostRace = true;
    else failure ||= new Error(`daemon exited with code ${code}`);
  });
  child.unref();
  const deadline = Date.now() + 120_000;
  while (Date.now() < deadline) {
    await new Promise((done) => setTimeout(done, 500));
    if (failure) throw failure;
    const info = readJson(file, null);
    if (!info?.port || !info?.token) continue;
    if (info.pid === child.pid) return;
    if (lostRace && (info.token !== staleToken || await healthy(info, fetchImpl))) return;
  }
  throw new Error('daemon did not start within 120 s');
}

function runCli(args) {
  const device = readJson(setupStatePath(), {}).device || 'cpu';
  return JSON.parse(runQmdCli(args, { env: deviceEnv(device), windowsHide: true }));
}

export async function runSearch({ root, query, topK, daemon = callDaemon, startDaemon: start = startDaemon, cli = runCli }) {
  const body = { repo: root, query, limit: topK };
  const ask = async () => {
    const reply = await daemon('/search', body);
    if (!Array.isArray(reply?.results)) throw new Error('daemon reply has no results');
    return reply.results;
  };
  try {
    try {
      return await ask();
    } catch (error) {
      if (!error.notRunning) throw error;
      await start();
      return await ask();
    }
  } catch {
    const collection = collectionName(root);
    return toCliResults(await cli(['query', query, '--json', '-n', String(topK), '-c', collection, '--chunk-strategy', 'auto']), collection);
  }
}

// Hits from the user's own collections are qmd:// URIs, which only QMD can resolve to a file; no model is loaded.
export function getDocument(uri, cli = runQmdCli) {
  if (!/^qmd:\/\/[^/]+\/.+/.test(uri)) throw new Error('--get needs a qmd://<collection>/<path> URI');
  return cli(['get', uri], { windowsHide: true });
}

async function main() {
  const { values } = parseArgs({ options: { query: { type: 'string' }, 'top-k': { type: 'string', default: '5' }, root: { type: 'string' }, stop: { type: 'boolean' }, get: { type: 'string' } } });
  if (values.stop) {
    try { await callDaemon('/stop', {}); } catch { /* nothing running */ }
    return;
  }
  if (values.get !== undefined) {
    process.stdout.write(getDocument(values.get));
    return;
  }
  if (!values.query?.trim()) throw new Error('--query is required');
  const root = resolve(values.root || execFileSync('git', ['rev-parse', '--show-toplevel'], { encoding: 'utf8' }).trim());
  const topK = Math.min(Math.max(Number(values['top-k']) || 5, 1), 20);
  process.stdout.write(JSON.stringify(await runSearch({ root, query: values.query, topK }), null, 2) + '\n');
}

if (import.meta.url === pathToFileURL(process.argv[1] || '').href) {
  main().catch((error) => { console.error(`semantic-search: ${error.message}`); process.exit(1); });
}
