#!/usr/bin/env bash
# Regression tests for gdstack's write_env in template.sh. Run with any bash:
#   bash skills/engineering/wizard/tests/test_write_env.sh
#   BASH_UNDER_TEST=/bin/bash bash skills/engineering/wizard/tests/test_write_env.sh   # macOS bash 3.2
# Each case runs in its own directory under one temporary root, removed on exit.
set -uo pipefail

here=$(cd "$(dirname "$0")" && pwd)
root=$(mktemp -d)
trap 'chmod -R u+rwx "$root" 2>/dev/null; rm -rf "$root"' EXIT
lib="$root/lib.sh"
sed -n '1,/^# STAGES: author/p' "$here/../template.sh" > "$lib"
bash_bin=${BASH_UNDER_TEST:-bash}
failures=0
cases=0

mode() { stat -c %a "$1" 2>/dev/null || stat -f %Lp "$1"; }
temps() { find . -maxdepth 3 -name '.wizard-env.*' | wc -l | tr -d ' '; }
check() {
  local name="$1" got="$2" want="$3"
  if [[ "$got" == "$want" ]]; then printf 'ok   %s\n' "$name"
  else printf 'FAIL %s\n  want: %s\n  got:  %s\n' "$name" "$want" "$got"; failures=$((failures + 1)); fi
}
run() { "$bash_bin" -c "source '$lib'; $1" 2>&1; }
fresh() { cases=$((cases + 1)); mkdir "$root/case$cases" && cd "$root/case$cases" || exit 1; }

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
  out=$(run "set +e; trap 'echo caller' TERM; write_env C 3 >/dev/null 2>&1; echo rc=\$?; trap -p TERM" | tr '\n' '|')
  chmod 600 .env
  check "unreadable .env left whole, returns 1, caller trap untouched" "$out$(tr '\n' ' ' < .env)$(temps)" \
    "rc=1|trap -- 'echo caller' SIGTERM|A='1' B='2' 0"
fi

# A signal to the worker alone (sent from inside it, just before the rename).
for pair in INT:130 TERM:143; do
  sig=${pair%%:*} code=${pair##*:}
  fresh; printf "A='1'\n" > .env
  out=$(run "set +e; trap 'echo caller-ran' $sig; mv() { sh -c 'kill -s $sig \$PPID'; sleep 1; command mv \"\$@\"; }
    write_env B 2 >/dev/null 2>&1; echo rc=\$?; trap -p $sig" | tr '\n' '|')
  check "$sig to the worker: .env unchanged, no temp, caller trap untouched" "$out$(tr '\n' ' ' < .env)$(temps)" \
    "rc=$code|trap -- 'echo caller-ran' SIG$sig|A='1' 0"
done

# Ctrl-C: INT to the whole process group, as a terminal sends it, while the write is stuck.
group_interrupt() {
  local script="$1" pid start
  set -m
  "$bash_bin" -c "source '$lib'; $script" > out 2>&1 &
  pid=$!
  set +m
  sleep 1
  start=$SECONDS
  kill -s INT -- "-$pid"
  wait "$pid"
  echo "exit=$? waited=$(( SECONDS - start < 5 ? 0 : 1 ))"
}
fresh; printf "A='1'\n" > .env
status=$(group_interrupt 'mv() { sleep 30; command mv "$@"; }; write_env B 2; echo not-reached')
check "Ctrl-C during a stuck write stops at once, .env unchanged, no temp" \
  "$status $(tr '\n' ' ' < .env)$(temps) $(grep -c not-reached out)" "exit=130 waited=0 A='1' 0 0"

fresh; printf "A='1'\n" > .env
status=$(group_interrupt "set +e; trap 'echo caller-ran' INT; mv() { sleep 30; command mv \"\$@\"; }; write_env B 2; echo rc=\$?; trap -p INT")
check "Ctrl-C with a caller trap that returns: write fails cleanly, trap kept" \
  "$status $(tr '\n' '|' < out)$(tr '\n' ' ' < .env)$(temps)" \
  "exit=0 waited=0 caller-ran|rc=130|trap -- 'echo caller-ran' SIGINT|A='1' 0"

fresh; printf "A='1'\n" > .env
status=$(group_interrupt "trap 'echo caller-ran' INT; mv() { sleep 30; command mv \"\$@\"; }; write_env B 2; echo not-reached")
check "Ctrl-C with a returning caller trap under the wizard's set -e: wizard stops" \
  "$status $(tr '\n' '|' < out)$(tr '\n' ' ' < .env)$(temps)" "exit=130 waited=0 caller-ran|A='1' 0"

fresh; printf "A='1'\n" > .env
check "no caller trap: default handling still applies after a write" \
  "$(run 'write_env B 2 >/dev/null; trap -p INT TERM; kill -s INT $$; echo not-reached'; echo "exit=$?")" "exit=130"

# shellcheck disable=SC2016  # the inner shell expands $BASH_VERSION
version=$("$bash_bin" -c 'echo $BASH_VERSION')
if (( failures == 0 )); then printf '\nall write_env cases passed (bash %s)\n' "$version"
else printf '\n%s failed (bash %s)\n' "$failures" "$version"; fi
exit $(( failures > 0 ))
