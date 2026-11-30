#!/bin/bash
# WSL-side Kain compiler test sweep (runs INSIDE WSL).
# Phase 1: kain check over benchmark/cases_v2/*.kn
# Phase 2: kain run --target llvm over a small runnable subset
# Phase 3: kain check over selected T:/kainprojects entries
exec > /tmp/wsl-test.log 2>&1
set -u
export PATH="$HOME/.cargo/bin:$PATH"
export KAIN_HOME="/home/zenta/.kain"
KAIN="$KAIN_HOME/bin/kain"
cd /mnt/t/toolchain/Kain || exit 99
echo "=== kain under test: $($KAIN --version 2>&1) ==="

pass=0; fail=0; failed_list=""
echo ""
echo "############ PHASE 1: check cases_v2 ############"
for f in benchmark/cases_v2/*.kn; do
  name="$(basename "$f")"
  if out="$("$KAIN" check "$f" 2>&1)"; then
    echo "PASS(check) $name"
    pass=$((pass+1))
  else
    echo "FAIL(check) $name"
    echo "$out" | head -n 4 | sed 's/^/    /'
    fail=$((fail+1))
    failed_list="$failed_list check:$name"
  fi
done

echo ""
echo "############ PHASE 2: run selected cases natively ############"
for f in benchmark/cases_v2/core_micro.kn benchmark/cases_v2/math_pack.kn benchmark/cases_v2/core_actor.kn; do
  name="$(basename "$f")"
  [ -f "$f" ] || { echo "SKIP(run) $name (missing)"; continue; }
  if out="$(timeout 240 "$KAIN" run "$f" --target llvm 2>&1)"; then
    echo "PASS(run) $name"
    echo "$out" | tail -n 3 | sed 's/^/    /'
    pass=$((pass+1))
  else
    echo "FAIL(run) $name"
    echo "$out" | tail -n 6 | sed 's/^/    /'
    fail=$((fail+1))
    failed_list="$failed_list run:$name"
  fi
done

echo ""
echo "############ PHASE 3: kainprojects spot checks ############"
for f in /mnt/t/kainprojects/doom-kain/main.kn /mnt/t/kainprojects/kainc/kainc.kn /mnt/t/kainprojects/MarkScript/markscript.kn; do
  [ -f "$f" ] || { echo "SKIP(check) $f (missing)"; continue; }
  if out="$(timeout 180 "$KAIN" check "$f" 2>&1)"; then
    echo "PASS(check) $f"
    pass=$((pass+1))
  else
    echo "FAIL(check) $f"
    echo "$out" | head -n 4 | sed 's/^/    /'
    fail=$((fail+1))
    failed_list="$failed_list check:$f"
  fi
done

echo ""
echo "=========== SUMMARY: pass=$pass fail=$fail ==========="
echo "failed:$failed_list"
echo "WSL_TEST_EXIT:$([ "$fail" = 0 ] && echo 0 || echo 1)"
