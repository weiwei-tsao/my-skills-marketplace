"""The four research skills ship identical copies of references/access.md.

Run: python3 -m unittest discover -s vetting -p 'test_*.py'
"""

import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
SKILLS = (
    "en-community-digest",
    "member-site-digest",
    "xhs-topic-digest",
    "shortlist-crosscheck",
)


def copy_path(skill: str) -> pathlib.Path:
    return ROOT / "plugins" / skill / "skills" / skill / "references" / "access.md"


class SharedAccessRules(unittest.TestCase):
    def test_every_skill_has_a_copy(self):
        for skill in SKILLS:
            with self.subTest(skill=skill):
                self.assertTrue(copy_path(skill).is_file(), f"{skill} is missing references/access.md")

    def test_copies_are_identical(self):
        reference = copy_path(SKILLS[0]).read_bytes()
        for skill in SKILLS[1:]:
            with self.subTest(skill=skill):
                self.assertEqual(
                    copy_path(skill).read_bytes(), reference,
                    f"{skill}/references/access.md differs from {SKILLS[0]}'s; edit all four together",
                )

    def test_each_skill_points_to_it(self):
        for skill in SKILLS:
            with self.subTest(skill=skill):
                text = (copy_path(skill).parents[1] / "SKILL.md").read_text(encoding="utf-8")
                self.assertIn("references/access.md", text, f"{skill}/SKILL.md never mentions references/access.md")


if __name__ == "__main__":
    unittest.main()
