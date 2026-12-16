#!/usr/bin/python3 -I
"""Tests of tools/dev/claims_data.py on a fixture repository: a small catalog, a Lean library with Settles
lines and a witness system, and a kernel that exports one function.

    /usr/bin/python3 -I tools/dev/claims_data_test.py

Exit status 0 when every test passes. Python 3 standard library only.
"""

import os
import shutil
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import claims_data  # noqa: E402

CATALOG = """# Fixture catalog

## Summary table

2 claims.

| Identifier | Topic | Source and location | Assessment |
| --- | --- | --- | --- |
| FirstClaim | Rewriting | KeyOne, section 1 | 1 refutable; 2 provable |
| SecondClaim | Rewriting | KeyOne, section 2 | 1 definitional; 2 open |

Claims with at least one reading of each kind: provable 1, refutable 1, definitional 1, open 1, hole 0.

## Claims by topic

### Topic: Rewriting

2 claims.

#### FirstClaim
- Source: KeyOne, section 1, https://example.org/one
- Quote: "every branch pair resolves"
- Kind: theorem-like
- Topic: Rewriting
- Concepts: Confluence
- Readings:
  1. System A is confluent : refutable ; System A has the normal forms B and C
  2. a reading : with a colon : provable ; under reading 1
- Library notions: Relation.Join
- Difficulty: low

#### SecondClaim
- Source: KeyOne, section 2, https://example.org/one
- Quote: "a definition"
- Kind: definition
- Topic: Rewriting
- Concepts: none
- Other concepts: ContinuumLimit
- Readings:
  1. the definition : definitional
  2. the open part : open ; nobody knows
- Library notions: none
- Difficulty: research
- Notes: a note

## Concepts

1 concepts, merged.

### Confluence
- Definition in KeyOne, section 2: "every two reducts join" (a remark)
- Formal notion: Relation.Join
- Function: ConfluentQ

## Sources

1 sources.

### KeyOne
- Role: primary
- Authors: A. Author, B. Author
- Title: The First Source
- Year: 2020
- Venue: not stated
- arXiv: 2001.00001v2
- URLs: https://example.org/one
- Provenance: the fixture

## Witness systems

One row per system.

| Name | Kind | Rules, initial state | What it witnesses |
| --- | --- | --- | --- |
| A | StringRewriting | A -> B, A -> C, from A | two normal forms |
| Merge | AbstractRewriting | see the entries | a merge |
"""

LEAN = """import Mathlib

/-! Module documentation. It may mention Settles lines in prose without being one. -/

namespace WolframPhysics

/-- The system A. -/
def systemA : StringSystem Letter := ⟨[([.A], [.B]), ([.A], [.C])]⟩

/-- A first theorem, with a nested /- block -/ comment.
Settles: FirstClaim (1), SecondClaim (2) -/
theorem systemA_not_confluentFrom : ¬ ConfluentFrom systemA.Step [.A] := by
  sorry

namespace StringSystem

/-- Settles: FirstClaim (2) -/
@[simp] protected theorem nested_theorem : True :=
  trivial

end StringSystem

section Splits

/-- A lemma in a section, which adds nothing to its name.
  Settles: SecondClaim (1)
-/
lemma in_section : True := trivial

end Splits

end WolframPhysics
"""

KERNEL = """PackageExported[ConfluentQ]
ConfluentQ[rules_, start_] := True
"""


class Fixture(unittest.TestCase):
	def setUp(self):
		self.directory = tempfile.mkdtemp(prefix="claims_data_test")
		self.write(claims_data.CATALOG, CATALOG)
		self.write(os.path.join(claims_data.FORMAL, "Fixture.lean"), LEAN)
		self.write(os.path.join(claims_data.KERNEL, "Rewriting", "Fixture.wl"), KERNEL)

	def tearDown(self):
		shutil.rmtree(self.directory)

	def write(self, relative, text):
		path = os.path.join(self.directory, relative)
		os.makedirs(os.path.dirname(path), exist_ok=True)
		with open(path, "w", encoding="utf-8") as handle:
			handle.write(text)

	def replace(self, relative, old, new):
		path = os.path.join(self.directory, relative)
		with open(path, encoding="utf-8") as handle:
			text = handle.read()
		self.assertEqual(text.count(old), 1, f"the fixture has {old!r} {text.count(old)} times")
		with open(path, "w", encoding="utf-8") as handle:
			handle.write(text.replace(old, new))

	def build(self):
		return claims_data.build(repository=self.directory)

	def errors(self):
		with self.assertRaises(claims_data.ParseErrors) as caught:
			self.build()
		return caught.exception.errors

	def line_containing(self, file, marker):
		"""The number of the first line of the fixture file that contains marker."""
		with open(os.path.join(self.directory, file), encoding="utf-8") as handle:
			for number, line in enumerate(handle.read().split("\n"), start=1):
				if marker in line:
					return number
		self.fail(f"no line of {file} contains {marker!r}")

	def assertError(self, file, marker, fragment):
		"""An error naming the line of file that contains marker, with fragment in its message."""
		line = self.line_containing(file, marker)
		errors = self.errors()
		self.assertTrue(
			any(error[0] == file and error[1] == line and fragment in error[2] for error in errors),
			f"no error at {file}:{line} containing {fragment!r}; the errors were {errors}",
		)


LEAN_FILE = os.path.join(claims_data.FORMAL, "Fixture.lean")


class SettlesTest(Fixture):
	def test_settles_attach_to_the_readings_they_name(self):
		claims = self.build()["WolframPhysicsClaim"]
		first, second = claims["FirstClaim"]["Readings"], claims["SecondClaim"]["Readings"]
		self.assertEqual(first[0]["Theorems"], ["WolframPhysics.systemA_not_confluentFrom"])
		self.assertEqual(first[1]["Theorems"], ["WolframPhysics.StringSystem.nested_theorem"])
		self.assertEqual(second[0]["Theorems"], ["WolframPhysics.in_section"])
		self.assertEqual(second[1]["Theorems"], ["WolframPhysics.systemA_not_confluentFrom"])

	def test_no_settles_lines_is_no_theorems(self):
		self.write(LEAN_FILE, "namespace WolframPhysics\n\ntheorem t : True := trivial\n\nend WolframPhysics\n")
		claims = self.build()["WolframPhysicsClaim"]
		self.assertEqual([reading["Theorems"] for reading in claims["FirstClaim"]["Readings"]], [[], []])

	def test_unknown_claim(self):
		self.replace(LEAN_FILE, "Settles: FirstClaim (2) -/", "Settles: NoSuchClaim (2) -/")
		self.assertError(LEAN_FILE, "NoSuchClaim", "\"NoSuchClaim\" has no entry")

	def test_reading_out_of_range(self):
		self.replace(LEAN_FILE, "Settles: FirstClaim (2) -/", "Settles: FirstClaim (3) -/")
		self.assertError(LEAN_FILE, "FirstClaim (3)", "has 2 readings, not a reading 3")

	def test_malformed_item(self):
		self.replace(LEAN_FILE, "Settles: FirstClaim (2) -/", "Settles: FirstClaim 2 -/")
		self.assertError(LEAN_FILE, "FirstClaim 2", "is not \"ClaimName (n)\"")

	def test_no_declaration_follows(self):
		self.replace(LEAN_FILE, "/-- Settles: FirstClaim (2) -/\n@[simp]", "/-- Settles: FirstClaim (2) -/\nend StringSystem\nnamespace StringSystem\n@[simp]")
		self.assertError(LEAN_FILE, "Settles: FirstClaim (2)", "followed by no named declaration")

	def test_doc_comment_at_end_of_file(self):
		self.replace(LEAN_FILE, "end WolframPhysics\n", "end WolframPhysics\n\n/-- Settles: FirstClaim (1) -/\n")
		self.assertError(LEAN_FILE, "/-- Settles: FirstClaim (1)", "followed by no named declaration")

	def test_settles_in_a_line_comment(self):
		self.replace(LEAN_FILE, "lemma in_section", "-- Settles: FirstClaim (1)\nlemma in_section")
		self.assertError(LEAN_FILE, "-- Settles: FirstClaim (1)", "must be in the doc comment")

	def test_settles_in_a_module_comment(self):
		self.replace(LEAN_FILE, "/-! Module documentation.", "/-!\nSettles: FirstClaim (1)\nModule documentation.")
		self.assertError(LEAN_FILE, "Settles: FirstClaim (1)", "must be in the doc comment")


class CatalogTest(Fixture):
	def test_the_fixture_builds(self):
		data = self.build()
		self.assertEqual([len(data[key]) for key in ("WolframPhysicsClaim", "WolframPhysicsConcept", "WolframPhysicsSource", "WolframPhysicsSystem")], [2, 1, 1, 2])
		first = data["WolframPhysicsClaim"]["FirstClaim"]
		self.assertEqual(first["LibraryNotions"], "Relation.Join")
		self.assertEqual(first["Readings"][1]["Reading"], "a reading : with a colon")
		self.assertEqual(first["Readings"][0]["WitnessSystems"], ["A"])
		self.assertEqual(data["WolframPhysicsClaim"]["SecondClaim"]["OtherConcepts"], ["ContinuumLimit"])
		self.assertEqual(data["WolframPhysicsConcept"]["Confluence"]["Function"], "ConfluentQ")
		self.assertEqual(data["WolframPhysicsConcept"]["Confluence"]["Definitions"][0]["Remark"], "(a remark)")
		self.assertEqual(data["WolframPhysicsSource"]["KeyOne"]["Authors"], ["A. Author", "B. Author"])
		self.assertEqual(data["WolframPhysicsSystem"]["A"]["Rules"], [["A", "B"], ["A", "C"]])

	def test_proved_properties(self):
		system = self.build()["WolframPhysicsSystem"]["A"]
		self.assertEqual(system["ProvedProperties"], {"Confluent": {"Value": False, "Theorems": ["WolframPhysics.systemA_not_confluentFrom"]}})
		self.assertEqual(system["FormalDefinitions"], ["WolframPhysics.systemA"])

	def test_a_system_named_for_a_row_must_be_that_row(self):
		self.replace(LEAN_FILE, "([.A], [.C])]⟩", "([.A], [.B, .C])]⟩")
		self.assertError(LEAN_FILE, "def systemA", "is not the catalog's system A")

	def test_a_theorem_from_another_start_proves_nothing_of_the_row(self):
		self.replace(LEAN_FILE, "systemA.Step [.A] :=", "systemA.Step [.A, .A] :=")
		self.assertEqual(self.build()["WolframPhysicsSystem"]["A"]["ProvedProperties"], {})

	def test_a_system_with_its_letters_renamed_is_the_row(self):
		self.replace(
			LEAN_FILE,
			"end WolframPhysics\n",
			"def renamedA : StringSystem Letter :=\n  ⟨[([.X], [.Y]), ([.X], [.C])]⟩\n\n"
			"theorem renamedA_not_branchPairCausalInvariant : ¬ renamedA.BranchPairCausalInvariant [.X] := by\n  sorry\n\n"
			"theorem renamedA_from_another_start : renamedA.GraphCausalInvariant [.Y] := by\n  sorry\n\n"
			"end WolframPhysics\n",
		)
		system = self.build()["WolframPhysicsSystem"]["A"]
		self.assertEqual(system["FormalDefinitions"], ["WolframPhysics.systemA", "WolframPhysics.renamedA"])
		self.assertEqual(
			system["ProvedProperties"]["BranchPairCausalInvariant"],
			{"Value": False, "Theorems": ["WolframPhysics.renamedA_not_branchPairCausalInvariant"]},
		)
		self.assertNotIn("GraphCausalInvariant", system["ProvedProperties"])

	def test_contradicting_theorems(self):
		self.replace(
			LEAN_FILE,
			"end WolframPhysics\n",
			"theorem systemA_confluentFrom : ConfluentFrom systemA.Step [.A] := by\n  sorry\n\nend WolframPhysics\n",
		)
		self.assertError(LEAN_FILE, "theorem systemA_confluentFrom", "contradicts")

	def test_unknown_field(self):
		self.replace(claims_data.CATALOG, "- Notes: a note", "- Remarks: a note")
		self.assertError(claims_data.CATALOG, "- Remarks:", "unknown field \"Remarks\"")

	def test_reading_without_a_verdict(self):
		self.replace(claims_data.CATALOG, "the open part : open ; nobody knows", "the open part : unclear ; nobody knows")
		self.assertError(claims_data.CATALOG, "the open part", "the reading has no verdict")

	def test_concept_with_no_entry(self):
		self.replace(claims_data.CATALOG, "- Concepts: Confluence", "- Concepts: Confluence, Termination")
		self.assertError(claims_data.CATALOG, "Termination", "the concept \"Termination\" has no entry")

	def test_other_concept_with_an_entry(self):
		self.replace(claims_data.CATALOG, "- Other concepts: ContinuumLimit", "- Other concepts: Confluence")
		self.assertError(claims_data.CATALOG, "- Other concepts:", "it belongs in Concepts")

	def test_function_not_exported(self):
		self.replace(claims_data.CATALOG, "- Function: ConfluentQ", "- Function: NoSuchFunctionQ")
		self.assertError(claims_data.CATALOG, "NoSuchFunctionQ", "not a symbol the paclet exports")

	def test_stated_counts(self):
		self.replace(claims_data.CATALOG, "2 claims.\n\n| Identifier", "3 claims.\n\n| Identifier")
		self.assertError(claims_data.CATALOG, "3 claims.", "states 3 claims and the catalog has 2")

	def test_verdict_counts(self):
		self.replace(claims_data.CATALOG, "provable 1, refutable 1,", "provable 2, refutable 1,")
		self.assertError(claims_data.CATALOG, "each kind:", "the claims give provable 1, refutable 1, definitional 1, open 1, hole 0")

	def test_unknown_source(self):
		self.replace(claims_data.CATALOG, "- Source: KeyOne, section 1,", "- Source: KeyTwo, section 1,")
		self.assertError(claims_data.CATALOG, "KeyTwo", "the source \"KeyTwo\" has no entry")


class CheckTest(Fixture):
	def test_check_detects_a_stale_file(self):
		saved = claims_data.REPOSITORY
		claims_data.REPOSITORY = self.directory
		try:
			with open(os.devnull, "w") as quiet:
				standard_output, standard_error = sys.stdout, sys.stderr
				sys.stdout = sys.stderr = quiet
				try:
					self.assertEqual(claims_data.main(["--check"]), 1)
					self.assertEqual(claims_data.main([]), 0)
					self.assertEqual(claims_data.main(["--check"]), 0)
					self.replace(claims_data.CATALOG, "- Notes: a note", "- Notes: another note")
					self.assertEqual(claims_data.main(["--check"]), 1)
				finally:
					sys.stdout, sys.stderr = standard_output, standard_error
		finally:
			claims_data.REPOSITORY = saved


if __name__ == "__main__":
	unittest.main()
