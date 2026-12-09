"""Parse every YAML file under the given directories with Ansible's own loader.

ansible-playbook --syntax-check does not open files loaded by include_tasks, so this catches errors it misses.
"""

import sys
from pathlib import Path

from ansible.parsing.dataloader import DataLoader

loader = DataLoader()
failures = 0

for root in sys.argv[1:]:
    for path in sorted(p for p in Path(root).rglob("*") if p.suffix in (".yml", ".yaml")):
        try:
            loader.load_from_file(str(path))
        except Exception as error:
            failures += 1
            print(f"{path}: {error}", file=sys.stderr)

sys.exit(1 if failures else 0)
