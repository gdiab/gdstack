#!/usr/bin/env bash
# Regression tests for gdstack's write_env in template.sh. Run with any bash:
#   bash skills/engineering/wizard/tests/test_write_env.sh
# Each case runs in a fresh temporary directory and a fresh shell.
set -uo pipefail

here=$(cd "$(dirname "$0")" && pwd)
lib=$(mktemp)
sed -n '1,/^# STAGES: author/p' "$here/../template.sh" > "$lib"
bash_bin=${BASH_UNDER_TEST:-bash}
failures=0

mode() { stat -c %a "$1" 2>/dev/null || stat -f %Lp "$1"; }
temps() { find . -maxdepth 3 -name '.wizard-env.*' | wc -l | tr -d ' '; }
check() {
  local name="$1" got="$2" want="$3"
  if [[ "$got" == "$want" ]]; then printf 'ok   %s\n' "$name"
  else printf 'FAIL %s\n  want: %s\n  got:  %s\n' "$name" "$want" "$got"; failures=$((failures + 1)); fi
}
run() { "$bash_bin" -c "source '$lib'; $1" 2>&1; }
fresh() { cd "$(mktemp -d)" || exit 1; }

fresh; printf "A='1'\n" > .env; chmod 640 .env
run 'write_env B 2 >/dev/null'
check "append keeps other keys and mode" "$(tr '\n' ' ' < .env)$(mode .env)" "A='1' B='2' 640"

fresh; printf "A='1'\nB='2'\n" > .env
run 'write_env A 9 >/dev/null'
check "replace changes only that key" "$(tr '\n' ' ' < .env)" "B='2' A='9' "

fresh; mkdir store; printf "S='1'\n" > store/real.env; chmod 600 store/real.env; ln -s store/real.env .env
run 'write_env T 2 >/dev/null'
check "symlink kept, real file updated" "$([[ -L .env ]] && echo link) $(tr '\n' ' ' < store/real.env)$(mode store/real.env)" "link S='1' T='2' 600"

fresh; run 'write_env N 1 >/dev/null'
check "new file at 0600, no temp left" "$(cat .env) $(mode .env) $(temps)" "N='1' 600 0"

fresh; printf "A='1'\n" > .env
check "value with apostrophe and \$ round-trips" "$(run "write_env V \"it's \\\$x\" >/dev/null; source .env; printf '%s' \"\$V\"")" "it's \$x"

fresh; ln -s b .env; ln -s .env b
check "symlink loop refused" "$(run 'set +e; write_env X 1 >/dev/null 2>&1; echo $?')" "1"

if [[ $(id -u) -ne 0 ]]; then
  fresh; printf "A='1'\nB='2'\n" > .env; chmod 200 .env
  out=$(run 'set +e; write_env C 3 >/dev/null 2>&1; echo $?'); chmod 600 .env
  check "unreadable .env left whole, returns 1" "$out $(tr '\n' ' ' < .env)$(temps)" "1 A='1' B='2' 0"
fi

for sig in INT TERM; do
  fresh; printf "A='1'\n" > .env
  out=$(run "trap 'echo caller-ran' $sig; mv() { kill -s $sig \$\$; command mv \"\$@\"; }
    write_env B 2 >/dev/null; echo rc=\$?; trap -p $sig; unset -f mv; kill -s $sig \$\$")
  check "$sig during the swap: write completes, no temp" "$(tr '\n' ' ' < .env)$(temps)" "A='1' B='2' 0"
  check "$sig during the swap: caller trap restored and still fires" "$(echo "$out" | tr '\n' '|')" \
    "rc=0|trap -- 'echo caller-ran' SIG$sig|caller-ran|"
done

fresh; printf "A='1'\n" > .env
check "no caller trap: default handling restored" "$(run 'write_env B 2 >/dev/null; trap -p INT TERM; kill -INT $$; echo not-reached'; echo "exit=$?")" "exit=130"

fresh; printf "A='1'\n" > .env
check "caller TERM handler that returns keeps its trap after a failed write" \
  "$(run "set +e; trap 'echo caller' TERM; chmod 200 .env; write_env C 3 >/dev/null 2>&1; echo rc=\$?; trap -p TERM" | tr '\n' '|')" \
  "rc=1|trap -- 'echo caller' SIGTERM|"
chmod 600 .env 2>/dev/null

# shellcheck disable=SC2016  # the inner shell expands $BASH_VERSION
printf '\n%s\n' "$([[ $failures -eq 0 ]] && echo "all write_env cases passed ($("$bash_bin" -c 'echo $BASH_VERSION'))" || echo "$failures failed")"
exit $(( failures > 0 ))
