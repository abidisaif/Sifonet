
# Developer Tools

This directory contains helper tools for maintaining the Sifonet project.

## Translation Audit

`translation_audit.py` checks translation keys used in the Flutter application against the keys defined in the translation files.

### Requirements

- Python 3.10 or later
- No external Python packages are required.

### Project Structure

The script scans:

```text
mobile/
|-- lib/
    |-- core/localization/translation.dart
    |-- modules/admin/core/localization/translation.dart
    |-- modules/delivery/core/localization/translation.dart
```

### Run the Audit

From the repository root, execute:

```bash
python tools/translation_audit.py
```

On Windows, you can also use:

```powershell
py tools/translation_audit.py
```

### Audit Results

The script generates:

```text
tools/translation_audit_result.json
```

The report includes:

- Number of translation keys detected in Dart source files.
- Languages detected in translation files.
- Number of defined translation keys per language.
- Missing translation keys for each language.
- Used keys that are not defined in any detected translation language.

The generated JSON report is intended for local development and is excluded from version control.

### Known Limitations

- The audit currently uses regular expressions rather than a full Dart parser.
- Dynamic translation keys may not be detected.
- Complex Dart string expressions and unusual translation map structures may not be parsed correctly.
- The results should be reviewed before making changes to translation files.

### Contributing

If you improve this tool, please keep it compatible with the current Flutter project structure and update this documentation when its behavior changes.
