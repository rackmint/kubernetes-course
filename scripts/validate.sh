#!/usr/bin/env bash
# Maintainer check: YAML syntax (broken/ examples are expected to be MISLEADING, not invalid YAML, except bad-indent),
# shell syntax, and kubeconform if installed.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 - <<'PY'
import glob, sys
try:
    import yaml
except ImportError:
    sys.exit("PyYAML not installed (pip install pyyaml)")
n = 0
for f in sorted(glob.glob("**/*.yaml", recursive=True)):
    if f.endswith("bad-indent.yaml"):          # intentionally invalid YAML
        try: list(yaml.safe_load_all(open(f))); sys.exit(f"{f} should be invalid YAML")
        except yaml.YAMLError: continue
    if f.endswith("yaml-basics.yaml") or f.startswith("scripts/kind-config"):
        list(yaml.safe_load_all(open(f))); n += 1; continue
    docs = list(yaml.safe_load_all(open(f)))
    for d in docs:
        assert d is None or isinstance(d, dict), f"{f}: not a mapping"
    n += 1
print(f"{n} YAML files OK")
PY
for f in scripts/*.sh 0*/*.sh 1*/*.sh; do [[ -f "$f" ]] && bash -n "$f"; done
echo "shell syntax OK"
command -v kubeconform >/dev/null && kubeconform -ignore-missing-schemas -summary $(find 0* 1* -name '*.yaml' -not -path '*broken*' -not -name 'yaml-basics.yaml') || echo "(kubeconform not installed: manifests not schema-checked)"
