
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIB_DIR = ROOT / "mobile" / "lib"
OUTPUT_FILE = Path(__file__).resolve().parent / "translation_audit_result.json"

PATTERNS = [
    re.compile(r'"([^"\\]+)"\s*\.tr'),
    re.compile(r"'([^'\\]+)'\s*\.tr"),
]

LANG_BLOCK_RE = re.compile(r'"([a-z]{2})"\s*:\s*\{')
KEY_RE = re.compile(r'"([^"\\]+)"\s*:\s*"')


def collect_used_keys():
    used_keys = set()

    for dart_file in LIB_DIR.rglob("*.dart"):
        try:
            content = dart_file.read_text(encoding="utf-8")
        except (OSError, UnicodeError):
            continue

        for pattern in PATTERNS:
            used_keys.update(pattern.findall(content))

    return used_keys


def collect_translations():
    translations = {}

    for translation_file in LIB_DIR.rglob("translation.dart"):
        try:
            content = translation_file.read_text(encoding="utf-8")
        except (OSError, UnicodeError):
            continue

        position = 0

        while True:
            match = LANG_BLOCK_RE.search(content, position)
            if not match:
                break

            language = match.group(1)
            start = match.end()
            brace_count = 1
            index = start

            while index < len(content) and brace_count > 0:
                if content[index] == "{":
                    brace_count += 1
                elif content[index] == "}":
                    brace_count -= 1
                index += 1

            block = content[start:index]
            keys = set(KEY_RE.findall(block))

            translations.setdefault(language, set()).update(keys)
            position = index

    return translations


def main():
    if not LIB_DIR.is_dir():
        raise SystemExit(f"Flutter lib directory not found: {LIB_DIR}")

    used_keys = collect_used_keys()
    translations = collect_translations()

    all_defined = set().union(*translations.values()) if translations else set()

    missing_per_lang = {}

    for language, keys in sorted(translations.items()):
        missing = sorted(used_keys - keys)

        missing_per_lang[language] = {
            "defined_count": len(keys),
            "missing_count": len(missing),
            "missing_keys": missing,
        }

    report = {
        "project": "Sifonet",
        "source_directory": "mobile/lib",
        "used_keys_count": len(used_keys),
        "translations_languages": sorted(translations.keys()),
        "missing_per_lang": missing_per_lang,
        "undefined_used_keys": sorted(used_keys - all_defined),
    }

    OUTPUT_FILE.write_text(
        json.dumps(report, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )

    print(f"Report written to: {OUTPUT_FILE.relative_to(ROOT)}")
    print(f"Used translation keys: {len(used_keys)}")
    print(f"Languages: {', '.join(sorted(translations.keys()))}")
    print(f"Undefined keys: {len(report['undefined_used_keys'])}")

    for language, result in missing_per_lang.items():
        print(
            f"{language}: {result['missing_count']} missing "
            f"out of {result['defined_count']} defined keys"
        )


if __name__ == "__main__":
    main()
