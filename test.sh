#!/usr/bin/env bash
set -euo pipefail
mkdir -p evidence
./run.sh > evidence/upstream.json
python3 - <<'EOF'
import json
rows=json.load(open('evidence/upstream.json'))
assert {row['project'] for row in rows} == {'lfs','jhalfs','kernel-center'}
assert all(len(blob['oid']) == 40 for row in rows for blob in row['files'])
EOF
