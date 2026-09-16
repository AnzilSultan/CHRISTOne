import os
import re

lib_dir = os.path.join('d:', '\\Christ', 'Project', 'MainProject', 'lib')

if not os.path.exists(lib_dir):
    print("Lib dir not found")
    exit(1)

import_pattern = re.compile(r'''import\s+['"]([^'"]+)['"]''')

broken_imports = []

for root, _, files in os.walk(lib_dir):
    for file in files:
        if file.endswith('.dart'):
            file_path = os.path.join(root, file)
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
                
            for match in import_pattern.finditer(content):
                import_path = match.group(1)
                
                # Check package imports
                if import_path.startswith('package:christone/'):
                    rel_path = import_path.replace('package:christone/', '')
                    target_path = os.path.join(lib_dir, rel_path.replace('/', '\\'))
                    if not os.path.exists(target_path):
                        broken_imports.append(f"{file_path}: {import_path}")
                
                # Check relative imports
                elif not import_path.startswith('package:') and not import_path.startswith('dart:'):
                    target_path = os.path.normpath(os.path.join(root, import_path.replace('/', '\\')))
                    if not os.path.exists(target_path):
                        broken_imports.append(f"{file_path}: {import_path}")

if broken_imports:
    print("BROKEN IMPORTS FOUND:")
    for b in broken_imports:
        print(b)
else:
    print("NO BROKEN IMPORTS FOUND.")
