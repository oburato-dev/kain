#!/bin/bash
# WSL-side runnable-case runs (files WITH fn main that pass check).
exec > /tmp/wsl-run2.log 2>&1
set -u
export PATH="$HOME/.cargo/bin:$PATH"
export KAIN_HOME="/home/zenta/.kain"
KAIN="$KAIN_HOME/bin/kain"
cd /mnt/t/toolchain/Kain || exit 99
for f in benchmark/cases_v2/core_os.kn benchmark/cases_v2/yon_micro_runner.kn; do
  n="$(basename "$f")"
  echo "### run $n"
  if out="$(timeout 280 "$KAIN" run "$f" --target llvm 2>&1)"; then
    echo "PASS(run) $n"
    echo "$out" | tail -n 4 | sed 's/^/    /'
  else
    echo "FAIL(run) $n"
    echo "$out" | tail -n 8 | sed 's/^/    /'
  fi
done
echo RUN2DONE
