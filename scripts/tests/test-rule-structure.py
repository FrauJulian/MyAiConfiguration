import importlib.util
from pathlib import Path
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
SPEC = importlib.util.spec_from_file_location('validate_config', ROOT / 'scripts/checks/validate-config.py')
VALIDATE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(VALIDATE)


class RuleStructureTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.package = Path(directory.name)
        self.write('rules/lang/index.md', '# Lang Rules\n\n| Topic | `references/a.md` |\n')
        self.write('rules/lang/references/a.md', '# Lang A\n\n* Rule.\n')
        self.write('rules/git.md', '# Git Guidelines\n')
        self.write('AGENTS.md', 'Load `rules/lang/index.md` and `rules/git.md`.\n')

    def write(self, relative, text):
        path = self.package / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding='utf-8')

    def assertRejected(self, fragment):
        with self.assertRaisesRegex(ValueError, fragment):
            VALIDATE.validate_rule_tree(self.package)

    def test_accepts_consistent_tree(self):
        VALIDATE.validate_rule_tree(self.package)

    def test_rejects_missing_level_one_heading(self):
        self.write('rules/lang/references/a.md', '## Forms\n')
        self.assertRejected('level-1 heading')

    def test_rejects_duplicate_titles(self):
        self.write('rules/other.md', '# Lang A\n')
        self.assertRejected('must be unique')

    def test_rejects_unlinked_reference(self):
        self.write('rules/lang/references/b.md', '# Lang B\n')
        self.assertRejected('not linked')

    def test_rejects_dangling_index_link(self):
        self.write('rules/lang/index.md', '# Lang Rules\n\n`references/a.md` `references/missing.md`\n')
        self.assertRejected('links missing rule')

    def test_rejects_route_to_missing_rule(self):
        self.write('AGENTS.md', 'Load `rules/lang/gone.md`.\n')
        self.assertRejected('routes to missing rule')

    def test_rejects_skill_route_to_missing_topic_rule(self):
        self.write('skills/review/SKILL.md', 'Apply `rules/lang/references/a.md` and `rules/lang/references/gone.md`.\n')
        self.assertRejected('routes to missing rule rules/lang/references/gone.md')

    def test_rejects_claude_route_to_missing_skill(self):
        self.write('CLAUDE.md', 'Invoke `rules-lang`.\n')
        self.write('skills/rules-lang/SKILL.md', '---\nname: rules-lang\n---\n')
        VALIDATE.validate_rule_routing(self.package)
        self.write('CLAUDE.md', 'Invoke `rules-lang` and `rules-missing`.\n')
        with self.assertRaisesRegex(ValueError, 'missing skill rules-missing'):
            VALIDATE.validate_rule_routing(self.package)

    def test_rejects_skill_route_to_removed_topic_skill(self):
        self.write('CLAUDE.md', 'Invoke `rules-lang`.\n')
        self.write('skills/rules-lang/SKILL.md', '---\nname: rules-lang\n---\n')
        self.write('skills/review/SKILL.md', 'Load `rules-lang-a`.\n')
        with self.assertRaisesRegex(ValueError, 'missing skill rules-lang-a'):
            VALIDATE.validate_rule_routing(self.package)


if __name__ == '__main__':
    unittest.main()
