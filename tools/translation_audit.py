import os, re, json, sys
root = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
used_keys = set()
pattern_double = re.compile(r'"([^"\\]+)"\s*\.tr')
pattern_single = re.compile(r"'([^'\\]+)'\s*\.tr")
# gather used keys
for dirpath, dirnames, filenames in os.walk(os.path.join(root, 'lib')):
    for fname in filenames:
        if not fname.endswith('.dart'):
            continue
        path = os.path.join(dirpath, fname)
        try:
            text = open(path, 'r', encoding='utf-8').read()
        except Exception as e:
            continue
        for m in pattern_double.finditer(text):
            used_keys.add(m.group(1))
        for m in pattern_single.finditer(text):
            used_keys.add(m.group(1))

# gather translations
translation_files = []
for dirpath, dirnames, filenames in os.walk(os.path.join(root, 'lib')):
    for fname in filenames:
        if fname == 'translation.dart':
            translation_files.append(os.path.join(dirpath, fname))

translations = {}
lang_block_re = re.compile(r'\s*"([a-z]{2})"\s*:\s*{')
key_re = re.compile(r'\s*"([^"\\]+)"\s*:\s*"')
for tf in translation_files:
    try:
        text = open(tf, 'r', encoding='utf-8').read()
    except Exception as e:
        continue
    pos = 0
    while True:
        m = lang_block_re.search(text, pos)
        if not m:
            break
        lang = m.group(1)
        start = m.end()
        # find matching closing brace for this language block
        brace = 1
        i = start
        keys = set()
        while i < len(text) and brace > 0:
            ch = text[i]
            if ch == '{':
                brace += 1
            elif ch == '}':
                brace -= 1
            i += 1
        block = text[start:i]
        for km in key_re.finditer(block):
            keys.add(km.group(1))
        if lang in translations:
            translations[lang].update(keys)
        else:
            translations[lang] = keys
        pos = i

# aggregate
all_defined = set()
for kset in translations.values():
    all_defined.update(kset)

undefined_used = sorted([k for k in used_keys if k not in all_defined])
missing_per_lang = {}
for lang, keys in translations.items():
    missing = sorted([k for k in used_keys if k not in keys])
    missing_per_lang[lang] = {
        'defined_count': len(keys),
        'missing_count': len(missing),
        'missing_keys_sample': missing[:200]
    }

out = {
    'workspace_root': root,
    'translation_files': translation_files,
    'used_keys_count': len(used_keys),
    'used_keys_sample': sorted(list(used_keys))[:200],
    'translations_languages': list(translations.keys()),
    'missing_per_lang': missing_per_lang,
    'undefined_used_keys': undefined_used,
}
open(os.path.join(root, 'tools', 'translation_audit_result.json'), 'w', encoding='utf-8').write(json.dumps(out, ensure_ascii=False, indent=2))
print('WROTE', os.path.join(root, 'tools', 'translation_audit_result.json'))
print('used_keys_count:', len(used_keys))
print('translations_languages:', list(translations.keys()))
print('undefined_used_keys_count:', len(undefined_used))
if len(undefined_used) > 0:
    print('undefined_used_keys_sample:', undefined_used[:50])

