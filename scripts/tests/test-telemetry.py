import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parent.parent.parent


class TelemetryTests(unittest.TestCase):
    def test_bash_record_disable_and_summary(self):
        bash = shutil.which('bash')
        if os.name == 'nt':
            candidate = Path(os.environ.get('ProgramFiles', 'C:/Program Files')) / 'Git/bin/bash.exe'
            bash = str(candidate) if candidate.exists() else None
        if not bash:
            self.skipTest('Bash unavailable')
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            script = root / 'scripts/commands/telemetry.sh'
            script.parent.mkdir(parents=True)
            shutil.copy(ROOT / 'scripts/commands/telemetry.sh', script)
            (root / 'shared/hooks/scripts').mkdir(parents=True)
            shutil.copy(ROOT / 'shared/hooks/scripts/resolve-python.sh', root / 'shared/hooks/scripts/resolve-python.sh')
            env = dict(os.environ, AI_CONFIG_TELEMETRY='1')
            result = subprocess.run([bash, str(script), 'record', 'subagent-stop', '--role', 'reviewer', '--filesRead', '3', '--outcome', 'findings'], env=env, capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            event = json.loads((root / '.ai-session/telemetry.jsonl').read_text().strip())
            self.assertEqual(event['role'], 'reviewer')
            self.assertEqual(event['filesRead'], 3)
            self.assertNotIn('prompt', event)
            disabled = dict(env, AI_CONFIG_TELEMETRY='0')
            subprocess.run([bash, str(script), 'record', 'ignored'], env=disabled, check=True)
            summary = subprocess.run([bash, str(script), 'summary'], env=env, capture_output=True, text=True, check=True)
            self.assertIn('reviewer: runs 1 findings 1', summary.stdout)


if __name__ == '__main__':
    unittest.main()
