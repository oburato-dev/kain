#!/bin/bash
# Dump undefined symbols from the latest kain run-session reports.
for f in /mnt/t/toolchain/Kain/benchmark/.kain/reports/run/session-*.json; do
  echo "=== $f"
  python3 - "$f" <<'EOF'
import json, re, sys
d = json.load(open(sys.argv[1]))
s = json.dumps(d)
undefs = sorted(set(re.findall(r"undefined reference to [`']([^'`]+)[`']", s)))
for m in undefs[:20]:
    print("UNDEF:", m)
if not undefs:
    print("(no undefined-reference lines; showing error tail)")
    i = s.find("error")
    print(s[i:i+600])
EOF
done
