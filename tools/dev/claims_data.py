#!/usr/bin/python3 -I
"""The data of the Wolfram Physics entity stores, generated from the claims catalog and formal/.

    /usr/bin/python3 -I tools/dev/claims_data.py            write WolframPhysics/Data/WolframPhysicsClaims.wl
    /usr/bin/python3 -I tools/dev/claims_data.py --check    write nothing; fail when the committed file is stale

The four entity types of docs/notes/Formalization.md ("Formal layer and entity stores") are read from
two inputs and from nothing else, so the data file is never edited by hand:

- docs/research/wpp-formal-claims.md: the claims ("## Claims by topic", one "#### <Name>" entry each),
  the concepts ("## Concepts"), the sources ("## Sources") and the witness systems ("## Witness
  systems", a table);
- the Lean library formal/WolframPhysicsProofs/: a declaration's doc comment may carry lines of the exact
  form "Settles: ClaimName (1), OtherClaim (2)", naming the claims the declaration settles and the
  reading of each by its catalog number; and the string systems the library defines as literals, which
  are the catalog's witness systems with the same rules up to the names of the letters, and the theorems
  about them, whose statements give the systems' proved properties (proved_properties).

The data file is one Wolfram Language association, {type -> {entity name -> {property -> value}}}, of
strings, integers, booleans, lists and associations only; EntityStores.wl reads it with Get.

Every input is parsed strictly. The run fails, naming the file and the line, on: a field the format
does not have; a reading whose assessment does not begin with a verdict of the catalog's vocabulary
(provable, refutable, definitional, open, hole); a Concepts entry, a source key or a Settles claim name
with no entry; a Settles reading number the claim does not have; a Settles line that is not in a
declaration's doc comment or whose doc comment is followed by no declaration; a concept Function that the
paclet does not export; a count the catalog states that the entries do not have; a Lean def named
system<Name> for a catalog row <Name> that is not that row's system; two theorems that contradict each
other on a property of one system.

Exit status: 0 when the data was written (or, with --check, is current); 1 with --check when the
committed file differs from what the inputs give (run this script again and commit the file); 2 when
an input does not parse, with every error printed as <file>:<line>: <message>.

Python 3 standard library only. Its test is tools/dev/claims_data_test.py.
"""

import os
import re
import sys

REPOSITORY = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CATALOG = os.path.join("docs", "research", "wpp-formal-claims.md")
FORMAL = os.path.join("formal", "WolframPhysicsProofs")
KERNEL = os.path.join("WolframPhysics", "Kernel")
OUTPUT = os.path.join("WolframPhysics", "Data", "WolframPhysicsClaims.wl")

VERDICTS = ("provable", "refutable", "definitional", "open", "hole")
CLAIM_KINDS = ("definition", "implication", "theorem-like", "equivalence", "property of a system", "derivation step")
SYSTEM_KINDS = (
	"StringRewriting", "HypergraphRewriting", "AbstractRewriting", "CausalGraph", "Graph", "Lattice", "QuantumSystem"
)
SOURCE_ROLES = ("primary", "comparison", "auxiliary")
CLAIM_FIELDS = (
	"Source", "Quote", "Also", "Kind", "Topic", "Concepts", "Other concepts", "Readings", "Library notions", "Difficulty", "Notes"
)
CLAIM_REQUIRED = ("Source", "Quote", "Kind", "Topic", "Concepts", "Readings", "Library notions", "Difficulty")
SOURCE_FIELDS = ("Role", "Authors", "Title", "Year", "Venue", "arXiv", "URLs", "Provenance")
CAMEL_CASE = re.compile(r"[A-Z][A-Za-z0-9]*\Z")
SOURCE_KEY = re.compile(r"[A-Z][A-Za-z0-9.]*\Z")

# The witness properties a Lean statement can give, by the shape of the statement:
# "S.P s" for the two readings of causal invariance, "P S.Step s" for the abstract rewriting
# properties from a start, and "S.TotalBranchPairCausalInvariant" with no start. A property of every
# string, "P S.Step" (TOTAL_PROPERTIES), gives the property from the system's initial state when it
# is asserted, and nothing when it is negated.
LEAN_PROPERTIES = {
	"GraphCausalInvariant": "GraphCausalInvariant",
	"BranchPairCausalInvariant": "BranchPairCausalInvariant",
	"TerminatingFrom": "Terminating",
	"LocallyConfluentFrom": "LocallyConfluent",
	"ConfluentFrom": "Confluent",
	"TotalBranchPairCausalInvariant": "TotalBranchPairCausalInvariant",
}
TOTAL_PROPERTIES = {"Terminating": "Terminating", "LocallyConfluent": "LocallyConfluent", "Confluent": "Confluent"}


class ParseErrors(Exception):
	"""Every error of a run, each a (file, line, message) triple."""

	def __init__(self, errors):
		super().__init__("\n".join(f"{file}:{line}: {message}" for file, line, message in errors))
		self.errors = errors


class Reporter:
	"""Collects the errors of one input file, so that one run names all of them."""

	def __init__(self, file):
		self.file = file
		self.errors = []

	def error(self, line, message):
		self.errors.append((self.file, line, message))


# === the catalog ===


def section_bounds(lines, reporter):
	"""The line ranges (0-based, end exclusive) of the catalog's sections, by their headings."""
	headings = {
		"summary": "## Summary table",
		"claims": "## Claims by topic",
		"concepts": "## Concepts",
		"sources": "## Sources",
		"systems": "## Witness systems",
	}
	starts = {}
	for key, heading in headings.items():
		found = [index for index, line in enumerate(lines) if line == heading]
		if len(found) != 1:
			reporter.error(1, f"the catalog has {len(found)} lines \"{heading}\"; it needs exactly one")
		else:
			starts[key] = found[0]
	if len(starts) != len(headings):
		raise ParseErrors(reporter.errors)
	order = ["summary", "claims", "concepts", "sources", "systems"]
	if [starts[key] for key in order] != sorted(starts[key] for key in order):
		reporter.error(starts["summary"] + 1, "the sections are not in the order summary, claims, concepts, sources, witness systems")
		raise ParseErrors(reporter.errors)
	after_systems = next(
		(index for index in range(starts["systems"] + 1, len(lines)) if lines[index].startswith("## ")),
		len(lines),
	)
	ends = {"summary": starts["claims"], "claims": starts["concepts"], "concepts": starts["sources"], "sources": starts["systems"], "systems": after_systems}
	return {key: (starts[key], ends[key]) for key in order}


def stated_count(line, noun):
	"""The number a line such as "116 claims." or "278 concepts, merged ..." states, else None."""
	match = re.match(r"(\d+) " + noun + r"\b", line)
	return int(match.group(1)) if match else None


def split_field(line):
	"""A field line "- Name: value" as (name, value), else None."""
	match = re.match(r"- ([A-Za-z][A-Za-z ]*?): (.*)\Z", line) or re.match(r"- ([A-Za-z][A-Za-z ]*?):\Z", line)
	if not match:
		return None
	return match.group(1), (match.group(2) if match.lastindex == 2 else "")


def parse_reading(body, line_number, reporter):
	"""One reading "<reading> : <verdict ...>[ ; <reason>]": its text, its verdict and its assessment, the
	text after the separator. The separator is the first " : " followed by a verdict of the vocabulary."""
	match = re.search(r" : (" + "|".join(VERDICTS) + r")\b", body)
	if not match:
		reporter.error(line_number, "the reading has no verdict: its assessment must begin with " + ", ".join(VERDICTS) + ", after \" : \"")
		return None
	reading = body[: match.start()].strip()
	if not reading:
		reporter.error(line_number, "the reading has a verdict but no text")
		return None
	return {"Reading": reading, "Verdict": match.group(1), "Assessment": body[match.start() + 3 :].strip()}


def parse_claims(lines, bounds, reporter):
	start, end = bounds
	claims = {}
	topic = None
	topic_line = None
	topic_count = None
	topic_claims = []

	def close_topic():
		if topic is not None and topic_count is not None and topic_count != len(topic_claims):
			reporter.error(topic_line, f"the topic \"{topic}\" states {topic_count} claims and has {len(topic_claims)}")

	current = None
	in_readings = False
	for index in range(start + 1, end):
		line = lines[index]
		number = index + 1
		if line == "":
			in_readings = False
			continue
		if line.startswith("### "):
			close_topic()
			match = re.match(r"### Topic: (.+)\Z", line)
			if not match:
				reporter.error(number, "a heading of the claims section must be \"### Topic: <topic>\"")
				topic = None
				continue
			topic, topic_line, topic_count, topic_claims = match.group(1), number, None, []
			current = None
			continue
		if line.startswith("#### "):
			name = line[5:]
			if not CAMEL_CASE.match(name):
				reporter.error(number, f"the claim name \"{name}\" is not CamelCase")
			if name in claims:
				reporter.error(number, f"the claim \"{name}\" has two entries")
			if topic is None:
				reporter.error(number, "a claim entry before any \"### Topic:\" heading")
			current = {"Line": number, "Topic heading": topic, "Fields": {}, "Also": [], "Readings": []}
			claims[name] = current
			topic_claims.append(name)
			in_readings = False
			continue
		if current is None:
			count = stated_count(line, "claims?")
			if count is not None and topic is not None and topic_count is None:
				topic_count = count
			else:
				reporter.error(number, "text outside a claim entry")
			continue
		reading_match = re.match(r"  (\d+)\. (.*)\Z", line)
		if reading_match:
			if not in_readings:
				reporter.error(number, "a numbered reading outside the Readings field")
				continue
			expected = len(current["Readings"]) + 1
			if int(reading_match.group(1)) != expected:
				reporter.error(number, f"reading {reading_match.group(1)} where reading {expected} was expected")
			parsed = parse_reading(reading_match.group(2), number, reporter)
			if parsed:
				parsed["Line"] = number
				current["Readings"].append(parsed)
			continue
		field = split_field(line)
		if field is None:
			reporter.error(number, "a line that is neither a field \"- Name: value\" nor a reading \"  n. ...\"")
			continue
		key, value = field
		in_readings = key == "Readings"
		if key not in CLAIM_FIELDS:
			reporter.error(number, f"unknown field \"{key}\"; a claim has the fields " + ", ".join(CLAIM_FIELDS))
			continue
		if key == "Also":
			current["Also"].append(value)
			continue
		if key in current["Fields"]:
			reporter.error(number, f"a second \"{key}\" field")
			continue
		if key == "Readings" and value != "":
			reporter.error(number, "the Readings field takes no value on its own line; its readings follow, numbered")
		current["Fields"][key] = (value, number)
	close_topic()

	return claims


def parse_source_field(value, number, sources, reporter):
	"""A claim's Source field "<Key>, <location>, <URL>": the key, the location and the URL."""
	match = re.match(r"([^,]+), (.+), (https?://\S+)\Z", value)
	if not match:
		reporter.error(number, "the Source field must be \"<source key>, <location>, <URL>\"")
		return None
	key, location, url = match.groups()
	if key not in sources:
		reporter.error(number, f"the source \"{key}\" has no entry under \"## Sources\"")
	return {"Source": key, "Location": location, "URL": url}


def parse_quote(value, number, reporter):
	match = re.match(r"\"(.*)\"\Z", value)
	if not match:
		reporter.error(number, "the Quote field must be the quotation alone, in straight double quotes")
		return None
	return match.group(1)


def parse_concepts(lines, bounds, sources, exported, reporter):
	start, end = bounds
	concepts = {}
	stated = None
	stated_line = None
	current = None
	for index in range(start + 1, end):
		line = lines[index]
		number = index + 1
		if line == "":
			continue
		if line.startswith("### "):
			name = line[4:]
			if not CAMEL_CASE.match(name):
				reporter.error(number, f"the concept name \"{name}\" is not CamelCase")
			if name in concepts:
				reporter.error(number, f"the concept \"{name}\" has two entries")
			current = {"Line": number, "Definitions": [], "DefinitionNote": None, "FormalNotions": [], "Function": None}
			concepts[name] = current
			continue
		if current is None:
			count = stated_count(line, "concepts")
			if count is not None and stated is None:
				stated, stated_line = count, number
			else:
				reporter.error(number, "text outside a concept entry")
			continue
		definition = re.match(r"- Definition in ([^,:]+), (.*?): \"(.*)\Z", line)
		if definition:
			key, location, rest = definition.groups()
			if key not in sources:
				reporter.error(number, f"the source \"{key}\" has no entry under \"## Sources\"")
			# the quotation ends at the last straight double quote that closes it: one followed by the end of
			# the line, or by a remark in parentheses, a comma, a semicolon or a full stop
			closing = re.match(r"(.*?)\"((?:\s*[(,;.].*)?)\Z", rest)
			if not closing:
				reporter.error(number, "the definition's quotation does not close with a straight double quote")
				continue
			definition = {"Source": key, "Location": location, "Quote": closing.group(1)}
			if closing.group(2).strip():
				definition["Remark"] = closing.group(2).strip()
			current["Definitions"].append(definition)
			continue
		field = split_field(line)
		if field is None:
			reporter.error(number, "a line that is not a field of a concept")
			continue
		key, value = field
		if key == "Definition":
			if current["DefinitionNote"] is not None:
				reporter.error(number, "a second \"Definition\" field")
			if current["Definitions"]:
				reporter.error(number, "a \"Definition\" note beside quoted definitions: a concept has either")
			current["DefinitionNote"] = value
		elif key == "Formal notion":
			current["FormalNotions"].append(value)
		elif key == "Function":
			if current["Function"] is not None:
				reporter.error(number, "a second \"Function\" field")
			if value not in exported:
				reporter.error(number, f"\"{value}\" is not a symbol the paclet exports (PackageExported under {KERNEL})")
			current["Function"] = value
		else:
			reporter.error(
				number,
				f"unknown field \"{key}\"; a concept has the fields \"Definition in <source>, <location>: \"<quote>\"\", "
				"Definition, Formal notion and Function",
			)
	for name, concept in concepts.items():
		if not concept["Definitions"] and concept["DefinitionNote"] is None:
			reporter.error(concept["Line"], f"the concept \"{name}\" has neither a quoted definition nor a Definition note")
	if stated is None:
		reporter.error(start + 1, "the concepts section does not state its count (\"<n> concepts\")")
	elif stated != len(concepts):
		reporter.error(stated_line, f"the catalog states {stated} concepts and has {len(concepts)}")
	return concepts


def parse_sources(lines, bounds, reporter):
	start, end = bounds
	sources = {}
	stated = None
	stated_line = None
	current = None
	for index in range(start + 1, end):
		line = lines[index]
		number = index + 1
		if line == "":
			continue
		if line.startswith("### "):
			key = line[4:]
			if not SOURCE_KEY.match(key):
				reporter.error(number, f"the source key \"{key}\" must be letters and digits, with dots only (an arXiv number)")
			if key in sources:
				reporter.error(number, f"the source \"{key}\" has two entries")
			current = {"Line": number, "Fields": {}}
			sources[key] = current
			continue
		if current is None:
			count = stated_count(line, "sources")
			if count is not None and stated is None:
				stated, stated_line = count, number
			else:
				reporter.error(number, "text outside a source entry")
			continue
		field = split_field(line)
		if field is None or field[0] not in SOURCE_FIELDS:
			reporter.error(
				number,
				("unknown field \"" + field[0] + "\"" if field else "a line that is not a field")
				+ "; a source has the fields " + ", ".join(SOURCE_FIELDS),
			)
			continue
		key, value = field
		if key in current["Fields"]:
			reporter.error(number, f"a second \"{key}\" field")
			continue
		current["Fields"][key] = (value, number)
	result = {}
	for key, entry in sources.items():
		fields = entry["Fields"]
		missing = [field for field in SOURCE_FIELDS if field not in fields]
		if missing:
			reporter.error(entry["Line"], f"the source \"{key}\" lacks the fields " + ", ".join(missing))
			continue
		role = fields["Role"][0]
		if role not in SOURCE_ROLES:
			reporter.error(fields["Role"][1], "the Role must be one of " + ", ".join(SOURCE_ROLES))
		year = fields["Year"][0]
		if not (year == "not stated" or re.match(r"\d{4}\Z", year)):
			reporter.error(fields["Year"][1], "the Year must be four digits or \"not stated\"")
		urls = fields["URLs"][0].split(", ")
		for url in urls:
			if not re.match(r"https?://\S+\Z", url):
				reporter.error(fields["URLs"][1], f"\"{url}\" is not a URL; URLs are separated by \", \"")
		authors = fields["Authors"][0]
		arxiv = fields["arXiv"][0]
		if not (arxiv == "none" or re.match(r"(\d{4}\.\d{4,5}|[a-z\-]+/\d{7})(v\d+)?\Z", arxiv)):
			reporter.error(fields["arXiv"][1], "the arXiv field must be an arXiv identifier, with its version if known, or \"none\"")
		venue = fields["Venue"][0]
		result[key] = {
			"Label": fields["Title"][0],
			"Role": role,
			"Authors": [] if authors == "not stated" else authors.split(", "),
			"Title": fields["Title"][0],
			"Year": None if year == "not stated" else int(year),
			"Venue": None if venue == "not stated" else venue,
			"ArXivIdentifier": None if arxiv == "none" else arxiv,
			"URLs": urls,
			"Provenance": fields["Provenance"][0],
		}
	if stated is None:
		reporter.error(start + 1, "the sources section does not state its count (\"<n> sources\")")
	elif stated != len(sources):
		reporter.error(stated_line, f"the catalog states {stated} sources and has {len(sources)}")
	return result


def entity_name(system):
	"""The entity name of a witness system: its catalog name, with a prime written Prime (A' is APrime)."""
	return system.replace("'", "Prime")


def parse_string_rules(text, number, reporter):
	""""AA -> B, A -> C, from AAA" as ([["AA", "B"], ["A", "C"]], "AAA"); the empty string is "(empty)"."""
	items = text.split(", ")
	initial = None
	if items and items[-1].startswith("from "):
		initial = items.pop()[5:]
	rules = []
	for item in items:
		match = re.match(r"([A-Z]+|\(empty\)) -> ([A-Z]+|\(empty\))\Z", item)
		if not match:
			reporter.error(number, f"\"{item}\" is not a string rule \"<letters> -> <letters>\", with (empty) for the empty string")
			continue
		rules.append([side.replace("(empty)", "") for side in match.groups()])
	if initial is not None and not re.match(r"[A-Z]+\Z", initial):
		reporter.error(number, f"the initial state \"{initial}\" must be capital letters")
		initial = None
	if not rules:
		reporter.error(number, "a string rewriting system with no rules")
	return rules, initial


def parse_systems(lines, bounds, reporter):
	start, end = bounds
	header = "| Name | Kind | Rules, initial state | What it witnesses |"
	rows = [index for index in range(start + 1, end) if lines[index].startswith("|")]
	if not rows or lines[rows[0]] != header:
		reporter.error(start + 1, f"the witness systems table must have the header {header}")
		return {}
	if len(rows) < 2 or not re.match(r"\|( --- \|)+\Z", lines[rows[1]]):
		reporter.error(rows[0] + 2, "the table header must be followed by its separator row")
		return {}
	systems = {}
	for index in rows[2:]:
		number = index + 1
		cells = [cell.strip() for cell in lines[index].strip().strip("|").split(" | ")]
		if len(cells) != 4:
			reporter.error(number, "a row of the witness systems table must have four cells")
			continue
		name, kind, specification, description = cells
		if not re.match(r"[A-Z][A-Za-z0-9]*'?\Z", name):
			reporter.error(number, f"the system name \"{name}\" must be CamelCase, with at most a final prime")
			continue
		if entity_name(name) in systems:
			reporter.error(number, f"the system \"{name}\" has two rows")
		if kind not in SYSTEM_KINDS:
			reporter.error(number, f"the kind \"{kind}\" is not one of " + ", ".join(SYSTEM_KINDS))
		system = {
			"CatalogName": name,
			"Line": number,
			"Label": "System " + name,
			"Kind": kind,
			"Specification": specification,
			"Description": description,
		}
		if kind == "StringRewriting":
			rules, initial = parse_string_rules(specification, number, reporter)
			system["Rules"] = rules
			system["InitialState"] = initial
		systems[entity_name(name)] = system
	return systems


# === witness systems named in a reading ===


def witness_pattern(systems):
	"""A system is named in a reading as "System <Name>", or in a list after "Systems" ("Systems A, B and B'").
	A name of more than one letter (other than a numeral word such as Four) is also recognized on its own, as
	a whole word: a single letter is a letter of a string far more often than a system. Our call, revisitable."""
	names = sorted((system["CatalogName"] for system in systems.values()), key=len, reverse=True)
	alternatives = "|".join(re.escape(name) for name in names)
	boundary_before = r"(?<![\w'\-])"
	boundary_after = r"(?![\w'\-])"
	single = re.compile(r"\bSystem (" + alternatives + r")" + boundary_after)
	plural = re.compile(
		r"\bSystems ((?:" + alternatives + r")" + boundary_after + r"(?:(?:, | and | or )(?:" + alternatives + r")" + boundary_after + r")*)"
	)
	bare_names = [name for name in names if len(name.rstrip("'")) > 1 and name not in ("Four",)]
	bare = re.compile(boundary_before + r"(" + "|".join(re.escape(name) for name in bare_names) + r")" + boundary_after) if bare_names else None
	return single, plural, bare


def witnesses_in(text, patterns):
	single, plural, bare = patterns
	found = []
	for match in single.finditer(text):
		found.append(match.group(1))
	for match in plural.finditer(text):
		found.extend(re.split(r", | and | or ", match.group(1)))
	if bare:
		found.extend(match.group(1) for match in bare.finditer(text))
	seen = []
	for name in found:
		if name not in seen:
			seen.append(name)
	return seen


# === the Lean library ===


def lean_code_and_comments(text):
	"""The text with every comment and string blanked to spaces (newlines kept, so positions and line
	numbers agree), and the comments as (kind, start, end, body): kind "doc" for /-- -/, "module" for /-! -/,
	"block" for /- -/ and "line" for --. Block comments nest, as in Lean."""
	code = list(text)
	comments = []
	index = 0
	length = len(text)

	def blank(start, stop):
		for position in range(start, stop):
			if code[position] != "\n":
				code[position] = " "

	while index < length:
		if text.startswith("--", index):
			stop = text.find("\n", index)
			stop = length if stop < 0 else stop
			comments.append(("line", index, stop, text[index + 2 : stop]))
			blank(index, stop)
			index = stop
		elif text.startswith("/-", index):
			kind = "doc" if text.startswith("/--", index) else "module" if text.startswith("/-!", index) else "block"
			depth = 0
			position = index
			while position < length:
				if text.startswith("/-", position):
					depth += 1
					position += 2
				elif text.startswith("-/", position):
					depth -= 1
					position += 2
					if depth == 0:
						break
				else:
					position += 1
			body_start = index + (3 if kind != "block" else 2)
			comments.append((kind, index, position, text[body_start : max(body_start, position - 2)]))
			blank(index, position)
			index = position
		elif text[index] == '"':
			position = index + 1
			while position < length and text[position] != '"':
				position += 2 if text[position] == "\\" else 1
			blank(index, min(position + 1, length))
			index = position + 1
		else:
			index += 1
	return "".join(code), comments


DECLARATION = re.compile(
	r"(?P<prefix>(?:@\[[^\]]*\]\s*)*(?:(?:private|protected|noncomputable|partial|unsafe|nonrec)\s+)*)"
	r"(?P<keyword>theorem|lemma|def|abbrev|instance|structure|class|inductive|axiom|opaque)\b"
	r"(?P<rest>[^\n]*)"
)


def line_of(text, position):
	return text.count("\n", 0, position) + 1


def namespace_at(code):
	"""For each line of the code (comments blanked), the namespace in force there, as a dotted string."""
	stack = []
	result = []
	for line in code.split("\n"):
		stripped = line.strip()
		match = re.match(r"namespace (\S+)\Z", stripped)
		if match:
			stack.append(("namespace", match.group(1)))
		elif re.match(r"(noncomputable )?section\b", stripped):
			stack.append(("section", stripped.split()[-1] if len(stripped.split()) > 1 and stripped.split()[-1] != "section" else ""))
		elif re.match(r"end\b", stripped):
			if stack:
				stack.pop()
		result.append(".".join(name for kind, name in stack if kind == "namespace"))
	return result


def declaration_name(rest):
	"""The declared name in the text after the keyword, or None for an anonymous instance."""
	match = re.match(r"\s+([^\s:({\[⦃]+)", rest)
	if not match or match.group(1) in (":=", "where"):
		return None
	return match.group(1)


def qualified(namespace, name):
	if name.startswith("_root_."):
		return name[len("_root_.") :]
	return namespace + "." + name if namespace else name


def lean_signature(code, start):
	"""The text of a declaration from its name to its ":=" at bracket depth 0, and the text after the ":=" to
	the next blank line (its body, read for defs only); both "" past a blank line with no ":=" before it."""
	depth = 0
	position = start
	while position < len(code):
		character = code[position]
		if character in "([{⦃⟨":
			depth += 1
		elif character in ")]}⦄⟩":
			depth -= 1
		elif depth == 0 and code.startswith(":=", position):
			end = code.find("\n\n", position)
			return code[start:position], code[position + 2 : len(code) if end < 0 else end]
		elif depth == 0 and code.startswith("\n\n", position):
			break
		position += 1
	return code[start:position], ""


def parse_lean(repository, formal_directory, claims, reporter_for):
	"""The declarations of formal/ with their statements, and the Settles tags of their doc comments.
	Returns (declarations, settles): declarations maps a full name to (file, line, keyword, signature, body),
	the signature and the body on one line each; settles is a list of (declaration, claim, reading, file, line).
	A Settles line is a comment line that begins with "Settles:"; a mention of the word inside a line is prose."""
	declarations = {}
	settles = []
	files = sorted(
		os.path.join(directory, name)
		for directory, _, names in os.walk(formal_directory)
		for name in names
		if name.endswith(".lean")
	)
	for path in files:
		relative = os.path.relpath(path, repository)
		reporter = reporter_for(relative)
		with open(path, encoding="utf-8") as handle:
			text = handle.read()
		code, comments = lean_code_and_comments(text)
		namespaces = namespace_at(code)
		for match in re.finditer(r"(?m)^[ \t]*" + DECLARATION.pattern, code):
			name = declaration_name(match.group("rest"))
			if name is None:
				continue
			line = line_of(code, match.start("keyword"))
			full = qualified(namespaces[line - 1], name)
			name_end = match.start("rest") + match.group("rest").index(name) + len(name)
			signature, body = lean_signature(code, name_end)
			declarations[full] = (relative, line, match.group("keyword"), " ".join(signature.split()), " ".join(body.split()))
		settled_lines = set()
		for kind, start, stop, body in comments:
			body_line = line_of(text, start)
			for offset, comment_line in enumerate(body.split("\n")):
				if not comment_line.lstrip().startswith("Settles:"):
					continue
				number = body_line + offset
				settled_lines.add(number)
				if kind != "doc":
					reporter.error(number, "a Settles line must be in the doc comment (/-- -/) of the declaration it names")
					continue
				match = re.match(r"\s*Settles: (.+?)\s*\Z", comment_line)
				if not match:
					reporter.error(number, "a Settles line must read \"Settles: ClaimName (1), OtherClaim (2)\" on a line of its own")
					continue
				following = re.match(r"\s*" + DECLARATION.pattern, code[stop:])
				name = declaration_name(following.group("rest")) if following else None
				if name is None:
					reporter.error(number, "the doc comment of a Settles line is followed by no named declaration")
					continue
				declaration_line = line_of(code, stop + following.start("keyword"))
				full = qualified(namespaces[declaration_line - 1], name)
				seen = set()
				for item in match.group(1).split(", "):
					entry = re.match(r"([A-Za-z][A-Za-z0-9]*) \((\d+)\)\Z", item)
					if not entry:
						reporter.error(number, f"\"{item}\" is not \"ClaimName (n)\"")
						continue
					claim, reading = entry.group(1), int(entry.group(2))
					if claim not in claims:
						reporter.error(number, f"the claim \"{claim}\" has no entry in the catalog")
						continue
					if not 1 <= reading <= len(claims[claim]["Readings"]):
						reporter.error(number, f"the claim \"{claim}\" has {len(claims[claim]['Readings'])} readings, not a reading {reading}")
						continue
					if (claim, reading) in seen:
						reporter.error(number, f"\"{claim} ({reading})\" twice on one line")
						continue
					seen.add((claim, reading))
					settles.append((full, claim, reading, relative, number))
		for offset, raw in enumerate(text.split("\n")):
			if raw.lstrip().startswith("Settles:") and offset + 1 not in settled_lines:
				reporter.error(offset + 1, "a Settles line outside any comment")
	return declarations, settles


def lean_word(lean_list, lists):
	"""A Lean list of letters, [.A, .B] or the name of a def holding one, as the string "AB"; None for any
	other term."""
	lean_list = lists.get(lean_list, lean_list).strip()
	match = re.match(r"\[(.*)\]\Z", lean_list)
	if not match:
		return None
	items = [item.strip() for item in match.group(1).split(",") if item.strip()]
	if not all(re.match(r"\.[A-Z]\Z", item) for item in items):
		return None
	return "".join(item[1] for item in items)


def lean_rules(body, lists):
	"""The rules of a Lean string system written as a literal, "⟨[([.A], [.B]), ([.A], [.C])]⟩", as
	[["A", "B"], ["A", "C"]]; None for a system written any other way."""
	match = re.match(r"⟨\[(.*)\]⟩\Z", body)
	if not match:
		return None
	pair = r"\((\[[^\]]*\]|\w+),\s*(\[[^\]]*\]|\w+)\)"
	# a literal and nothing else: the pairs, separated by commas
	if re.sub(pair, "", match.group(1)).replace(",", "").strip():
		return None
	rules = [[lean_word(left, lists), lean_word(right, lists)] for left, right in re.findall(pair, match.group(1))]
	if not rules or any(side is None for rule in rules for side in rule):
		return None
	return rules


def renaming(source_rules, target_rules):
	"""The renaming of letters that makes the rules source_rules, in their order, the rules target_rules, as
	a dict letter -> letter; None when there is none. Renaming the letters of a string rewriting system is
	an isomorphism of its rewriting relation, so it keeps every property LEAN_PROPERTIES names."""
	if len(source_rules) != len(target_rules):
		return None
	letters = {}
	for source_rule, target_rule in zip(source_rules, target_rules):
		for source, target in zip(source_rule, target_rule):
			if len(source) != len(target):
				return None
			for letter, image in zip(source, target):
				if letters.setdefault(letter, image) != image:
					return None
	if len(set(letters.values())) != len(letters):
		return None
	return letters


def renamed(word, letters):
	"""word with its letters renamed; a letter the renaming does not name keeps its name, unless that name is
	the image of another letter, and then None."""
	images = set(letters.values())
	result = []
	for letter in word:
		if letter in letters:
			result.append(letters[letter])
		elif letter in images:
			return None
		else:
			result.append(letter)
	return "".join(result)


def proved_properties(declarations, systems, reporter_for):
	"""The properties of the catalog's witness systems that the Lean theorems state, with the Lean defs of
	each system. A Lean string system (a def of type StringSystem Letter written as a literal) is a catalog
	system when its rules are the catalog system's, in order, up to the names of the letters: the Lean
	letters are A, B, C, X and Y, and the catalog may name them otherwise. A theorem whose statement is one of
	the shapes of LEAN_PROPERTIES and TOTAL_PROPERTIES, about such a system, gives the property, True or
	(under a negation) False, to every catalog system it is, when its start is that system's initial state
	under the renaming. A def named system<Name> for a catalog row <Name> (system A' for the row A') must be
	that row's system: anything else is an error, since the catalog and formal/ then disagree."""
	# the defs of letter lists, "def aaaa : List Letter := [.A, .A, .A, .A]", and of the string systems
	lists = {}
	for name, (file, line, keyword, signature, body) in declarations.items():
		if keyword == "def" and signature == ": List Letter":
			lists[name.rsplit(".", 1)[-1]] = body
	string_systems = {key: system for key, system in systems.items() if system["Kind"] == "StringRewriting"}
	lean_systems = {}
	for name, (file, line, keyword, signature, body) in declarations.items():
		if keyword != "def" or signature != ": StringSystem Letter":
			continue
		short = name.rsplit(".", 1)[-1]
		rules = lean_rules(body, lists)
		matches = {}
		if rules is not None:
			for key, system in string_systems.items():
				letters = renaming(rules, system["Rules"])
				if letters is not None:
					matches[key] = letters
		named = entity_name(short[len("system") :]) if short.startswith("system") else None
		if named in systems and named not in matches:
			reporter_for(file).error(
				line,
				f"{short} is not the catalog's system {systems[named]['CatalogName']}: its rules, {rules}, are not "
				f"{systems[named].get('Rules')} up to the names of the letters",
			)
		lean_systems[short] = (name, matches)
	result = {key: {"Properties": {}, "Definitions": []} for key in systems}
	for short, (name, matches) in lean_systems.items():
		for key in matches:
			result[key]["Definitions"].append(name)
	subject = r"(?P<system>[A-Za-z_][\w']*)"
	start = r"(?P<start>\[[^\]]*\]|\w+)"
	for name, (file, line, keyword, signature, body) in declarations.items():
		if keyword not in ("theorem", "lemma") or not signature.startswith(":"):
			continue
		statement = signature[1:].strip()
		negated = statement.startswith("¬")
		statement = statement.lstrip("¬").strip()
		shape = (
			re.match(subject + r"\.(?P<property>GraphCausalInvariant|BranchPairCausalInvariant) " + start + r"\Z", statement)
			or re.match(r"(?P<property>TerminatingFrom|LocallyConfluentFrom|ConfluentFrom) " + subject + r"\.Step " + start + r"\Z", statement)
			or re.match(subject + r"\.(?P<property>TotalBranchPairCausalInvariant)\Z", statement)
			or re.match(r"(?P<property>Terminating|LocallyConfluent|Confluent) " + subject + r"\.Step\Z", statement)
		)
		if not shape or shape.group("system") not in lean_systems:
			continue
		if shape.group("property") in TOTAL_PROPERTIES:
			# a property of every string gives the property from the initial state; its negation does not
			if negated:
				continue
			property_name = TOTAL_PROPERTIES[shape.group("property")]
		else:
			property_name = LEAN_PROPERTIES[shape.group("property")]
		lean_start = lean_word(shape.group("start"), lists) if shape.groupdict().get("start") is not None else None
		for key, letters in lean_systems[shape.group("system")][1].items():
			if shape.groupdict().get("start") is not None:
				if lean_start is None or renamed(lean_start, letters) != systems[key].get("InitialState"):
					continue
			entry = result[key]["Properties"].setdefault(property_name, {"Value": not negated, "Theorems": []})
			if entry["Value"] != (not negated):
				reporter_for(file).error(
					line, f"{name} contradicts {entry['Theorems'][0]} on the property {property_name} of the system {systems[key]['CatalogName']}"
				)
				continue
			entry["Theorems"].append(name)
	return result


# === the paclet's exports ===


def exported_symbols(kernel_directory):
	names = set()
	for directory, _, files in os.walk(kernel_directory):
		for file in files:
			if file.endswith(".wl"):
				with open(os.path.join(directory, file), encoding="utf-8") as handle:
					names.update(re.findall(r"(?m)^PackageExported\[(\$?[A-Za-z][A-Za-z0-9]*)\]", handle.read()))
	return names


# === the data ===


def build(repository=None, catalog=CATALOG, formal=FORMAL, kernel=KERNEL):
	"""The data of the four entity types, or ParseErrors with every error found."""
	repository = repository or REPOSITORY
	reporters = {}

	def reporter_for(file):
		return reporters.setdefault(file, Reporter(file))

	catalog_reporter = reporter_for(catalog)
	with open(os.path.join(repository, catalog), encoding="utf-8") as handle:
		lines = handle.read().split("\n")
	bounds = section_bounds(lines, catalog_reporter)
	sources = parse_sources(lines, bounds["sources"], catalog_reporter)
	exported = exported_symbols(os.path.join(repository, kernel))
	concepts = parse_concepts(lines, bounds["concepts"], sources, exported, catalog_reporter)
	systems = parse_systems(lines, bounds["systems"], catalog_reporter)
	raw_claims = parse_claims(lines, bounds["claims"], catalog_reporter)
	summary_total, total_line = None, None
	for index in range(*bounds["summary"]):
		count = stated_count(lines[index], "claims")
		if count is not None:
			summary_total, total_line = count, index + 1
			break
	if summary_total is None:
		catalog_reporter.error(bounds["summary"][0] + 1, "the summary does not state the number of claims (\"<n> claims.\")")
	elif summary_total != len(raw_claims):
		catalog_reporter.error(total_line, f"the summary states {summary_total} claims and the catalog has {len(raw_claims)}")

	patterns = witness_pattern(systems) if systems else None
	claims = {}
	for name, entry in raw_claims.items():
		fields = entry["Fields"]
		missing = [field for field in CLAIM_REQUIRED if field not in fields]
		if missing:
			catalog_reporter.error(entry["Line"], f"the claim \"{name}\" lacks the fields " + ", ".join(missing))
			continue
		source = parse_source_field(*fields["Source"], sources, catalog_reporter)
		quote = parse_quote(*fields["Quote"], catalog_reporter)
		kind, kind_line = fields["Kind"]
		if kind not in CLAIM_KINDS:
			catalog_reporter.error(kind_line, f"the kind \"{kind}\" is not one of " + ", ".join(CLAIM_KINDS))
		topic, topic_line = fields["Topic"]
		if topic != entry["Topic heading"]:
			catalog_reporter.error(topic_line, f"the Topic \"{topic}\" is not the topic of its heading, \"{entry['Topic heading']}\"")
		# "Concepts" names concepts with an entry; "Other concepts" the notions a claim uses that have none
		concept_names = [] if fields["Concepts"][0] == "none" else fields["Concepts"][0].split(", ")
		for concept in concept_names:
			if concept not in concepts:
				catalog_reporter.error(fields["Concepts"][1], f"the concept \"{concept}\" has no entry under \"## Concepts\"")
		other_concepts = fields["Other concepts"][0].split(", ") if "Other concepts" in fields else []
		for concept in other_concepts:
			if not CAMEL_CASE.match(concept):
				catalog_reporter.error(fields["Other concepts"][1], f"the concept name \"{concept}\" is not CamelCase")
			elif concept in concepts:
				catalog_reporter.error(fields["Other concepts"][1], f"\"{concept}\" has an entry under \"## Concepts\": it belongs in Concepts")
		if not entry["Readings"]:
			catalog_reporter.error(fields["Readings"][1], "the claim has no reading")
		readings = []
		for number, reading in enumerate(entry["Readings"], start=1):
			readings.append(
				{
					"Number": number,
					"Reading": reading["Reading"],
					"Verdict": reading["Verdict"],
					"Assessment": reading["Assessment"],
					"WitnessSystems": [
						entity_name(system)
						for system in (witnesses_in(reading["Reading"] + " : " + reading["Assessment"], patterns) if patterns else [])
					],
					"Theorems": [],
				}
			)
		claim = {"Label": name}
		if source:
			claim.update(source)
		claim["Quote"] = quote
		if entry["Also"]:
			claim["Also"] = entry["Also"]
		claim.update(
			{
				"Kind": kind,
				"Topic": topic,
				"Concepts": concept_names,
				"OtherConcepts": other_concepts,
				"Readings": readings,
				"LibraryNotions": fields["Library notions"][0],
				"Difficulty": fields["Difficulty"][0],
			}
		)
		if "Notes" in fields:
			claim["Notes"] = fields["Notes"][0]
		claims[name] = claim

	# the summary's verdict counts: how many claims have at least one reading of each verdict
	verdict_line = None
	for index in range(*bounds["summary"]):
		if lines[index].find("Claims with at least one reading of each kind:") >= 0:
			verdict_line = index
			break
	if verdict_line is None:
		catalog_reporter.error(bounds["summary"][0] + 1, "the summary does not state its verdict counts (\"Claims with at least one reading of each kind: provable <n>, ...\")")
	else:
		stated = dict((verdict, int(count)) for verdict, count in re.findall(r"\b(" + "|".join(VERDICTS) + r") (\d+)", lines[verdict_line].split("each kind:", 1)[1]))
		actual = {verdict: sum(1 for claim in claims.values() if any(reading["Verdict"] == verdict for reading in claim["Readings"])) for verdict in VERDICTS}
		if stated != actual:
			catalog_reporter.error(verdict_line + 1, "the summary's verdict counts are " + ", ".join(f"{verdict} {stated.get(verdict)}" for verdict in VERDICTS) + "; the claims give " + ", ".join(f"{verdict} {actual[verdict]}" for verdict in VERDICTS))

	declarations, settles = parse_lean(repository, os.path.join(repository, formal), raw_claims, reporter_for)
	for declaration, claim, reading, file, line in settles:
		if claim in claims:
			theorems = claims[claim]["Readings"][reading - 1]["Theorems"]
			if declaration not in theorems:
				theorems.append(declaration)
	proved = proved_properties(declarations, systems, reporter_for) if systems else {}

	errors = [error for reporter in reporters.values() for error in reporter.errors]
	if errors:
		raise ParseErrors(errors)

	# the reverse links: the claims citing each source, using each concept, naming each system
	source_claims = {key: [] for key in sources}
	concept_claims = {key: [] for key in concepts}
	system_claims = {key: [] for key in systems}
	for name, claim in claims.items():
		source_claims[claim["Source"]].append(name)
		for concept in claim["Concepts"]:
			if name not in concept_claims[concept]:
				concept_claims[concept].append(name)
		for reading in claim["Readings"]:
			for system in reading["WitnessSystems"]:
				if name not in system_claims[system]:
					system_claims[system].append(name)

	concept_data = {}
	for name, concept in concepts.items():
		data = {"Label": name}
		if concept["Definitions"]:
			data["Definitions"] = concept["Definitions"]
		if concept["DefinitionNote"] is not None:
			data["DefinitionNote"] = concept["DefinitionNote"]
		if concept["FormalNotions"]:
			data["FormalNotions"] = concept["FormalNotions"]
		if concept["Function"]:
			data["Function"] = concept["Function"]
		data["Claims"] = concept_claims[name]
		concept_data[name] = data

	source_data = {}
	for key, source in sources.items():
		data = {field: value for field, value in source.items() if value is not None and value != []}
		data["Claims"] = source_claims[key]
		source_data[key] = data

	system_data = {}
	for key, system in systems.items():
		data = {"Label": system["Label"], "Kind": system["Kind"], "Specification": system["Specification"]}
		if "Rules" in system:
			data["Rules"] = system["Rules"]
			if system["InitialState"] is not None:
				data["InitialState"] = system["InitialState"]
		data["Description"] = system["Description"]
		data["ProvedProperties"] = proved[key]["Properties"] if key in proved else {}
		data["FormalDefinitions"] = proved[key]["Definitions"] if key in proved else []
		data["Claims"] = system_claims[key]
		system_data[key] = data

	return {
		"Generator": "tools/dev/claims_data.py",
		"Inputs": [catalog.replace(os.sep, "/"), os.path.basename(os.path.normpath(formal))],
		"WolframPhysicsClaim": claims,
		"WolframPhysicsConcept": concept_data,
		"WolframPhysicsSource": source_data,
		"WolframPhysicsSystem": system_data,
	}


def wolfram_string(text):
	"""A Wolfram Language string literal for text, ASCII only: a backslash and a double quote escaped, every
	other character outside printable ASCII written as \\:xxxx (or \\|xxxxxx past the Basic Multilingual
	Plane), so that Get reads back exactly text whatever the encoding it reads the file in."""
	pieces = ['"']
	for character in text:
		code = ord(character)
		if character in '\\"':
			pieces.append("\\" + character)
		elif 32 <= code < 127:
			pieces.append(character)
		elif code < 0x10000:
			pieces.append("\\:%04x" % code)
		else:
			pieces.append("\\|%06x" % code)
	pieces.append('"')
	return "".join(pieces)


def wolfram_expression(value, depth=0):
	"""The data as a Wolfram Language expression: an association for a dict, a list for a list, True, False,
	an integer or a string; one key of an association per line down to the entities, compact below them."""
	if isinstance(value, bool):
		return "True" if value else "False"
	if isinstance(value, int):
		return str(value)
	if isinstance(value, str):
		return wolfram_string(value)
	if isinstance(value, list):
		return "{" + ", ".join(wolfram_expression(item, depth + 1) for item in value) + "}"
	if isinstance(value, dict):
		if depth < 2:
			indent = "\t" * (depth + 1)
			items = (",\n" + indent).join(wolfram_string(key) + " -> " + wolfram_expression(item, depth + 1) for key, item in value.items())
			return "<|\n" + indent + items + "\n" + "\t" * depth + "|>"
		return "<|" + ", ".join(wolfram_string(key) + " -> " + wolfram_expression(item, depth + 1) for key, item in value.items()) + "|>"
	raise TypeError(f"no Wolfram Language form for {value!r}")


def serialize(data):
	"""The data file's text: one Wolfram Language association, which Get reads, after a comment that says
	where it comes from."""
	return (
		"(* Generated from the claims catalog and proof annotations by tools/dev/claims_data.py.\n"
		"   Regenerate with uv run --no-project python tools/dev/claims_data.py. *)\n\n"
		+ wolfram_expression(data)
		+ "\n"
	)


def main(arguments):
	check = arguments == ["--check"]
	if arguments and not check:
		print(__doc__.split("\n\n")[1], file=sys.stderr)
		return 2
	try:
		data = build()
		text = serialize(data)
	except ParseErrors as failure:
		for file, line, message in failure.errors:
			print(f"{file}:{line}: {message}", file=sys.stderr)
		print(f"claims_data: {len(failure.errors)} error(s); nothing written", file=sys.stderr)
		return 2
	output = os.path.join(REPOSITORY, OUTPUT)
	if check:
		try:
			with open(output, encoding="utf-8") as handle:
				current = handle.read()
		except FileNotFoundError:
			current = None
		if current != text:
			print(f"claims_data: {OUTPUT} is stale; run /usr/bin/python3 -I tools/dev/claims_data.py and commit it", file=sys.stderr)
			return 1
		print(f"claims_data: {OUTPUT} is current")
		return 0
	os.makedirs(os.path.dirname(output), exist_ok=True)
	with open(output, "w", encoding="utf-8") as handle:
		handle.write(text)
	print(
		"claims_data: wrote {} ({} claims, {} concepts, {} sources, {} systems)".format(
			OUTPUT,
			len(data["WolframPhysicsClaim"]),
			len(data["WolframPhysicsConcept"]),
			len(data["WolframPhysicsSource"]),
			len(data["WolframPhysicsSystem"]),
		)
	)
	return 0


if __name__ == "__main__":
	sys.exit(main(sys.argv[1:]))
