#!/usr/bin/env python3
"""Verify Editroom-owned explicit Chinese lookups and list UI-literal review candidates.

This is a static, conservative scanner, not a UI crawler. An entry in the
catalog does not by itself prove every runtime call site resolves it.
"""
from argparse import ArgumentParser
from collections import Counter
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "Editroom"
PRINTF = re.compile(r"(?<!%)%(?:\d+\$)?(lld|@|d|s|f|u|\.\d+f)")
LITERAL = re.compile(r'"((?:\\.|[^"\\])+)"')
OWNED = re.compile(r'EditroomLocalization\.(?:text|format)\("((?:\\.|[^"\\])+)"')
UI_SITE = re.compile(r'\b(?:Text|Button|TextField|Toggle|Label|Menu|ActionItem|CommandMenu|Window|Picker)\s*\(|\.(?:alert|help|accessibilityLabel|navigationTitle)\(|\b(?:messageText|informativeText|prompt|importError)\s*=')


def no_duplicate_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"Duplicate catalog key: {key}")
        result[key] = value
    return result


def normalize(value):
    value = re.sub(r"\\u\{([0-9a-fA-F]+)\}", lambda m: chr(int(m.group(1), 16)), value)
    return value.replace(r"\n", "\n").replace(r'\"', '"')


def check():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--report", action="store_true", help="List remaining UI-literal review candidates")
    args = parser.parse_args()
    catalog = json.loads((SRC / "Localizable.xcstrings").read_text(encoding="utf-8"),
                         object_pairs_hook=no_duplicate_keys)
    assert catalog["sourceLanguage"] == "en" and catalog["version"] == "1.0"
    strings = catalog["strings"]
    for english, record in strings.items():
        unit = record["localizations"]["zh-Hans"]["stringUnit"]
        assert unit["state"] == "translated" and unit["value"], english
        assert Counter(PRINTF.findall(english)) == Counter(PRINTF.findall(unit["value"])), english
    references = set()
    files = sorted(SRC.rglob("*.swift"))
    for f in files:
        source = f.read_text(encoding="utf-8")
        for value in OWNED.findall(source):
            if r"\(" not in value:
                references.add(normalize(value))
        if args.report:
            for line_no, line in enumerate(source.splitlines(), 1):
                if line.lstrip().startswith("//") or not UI_SITE.search(line):
                    continue
                for literal in LITERAL.findall(line):
                    value = normalize(literal)
                    if value in strings or r"\(" in value or not re.search(r"[A-Za-z]{2}", value):
                        continue
                    if re.fullmatch(r"[a-z][a-z0-9_.]+", value):  # identifiers and SF Symbols
                        continue
                    print(f"{f.relative_to(ROOT)}:{line_no}: {value!r}")
    missing = references - strings.keys()
    assert not missing, f"Missing catalog keys: {sorted(missing)}"
    print(f"Verified {len(strings)} entries, {len(references)} explicit literal keys, {len(files)} Swift files.")


if __name__ == "__main__":
    check()
