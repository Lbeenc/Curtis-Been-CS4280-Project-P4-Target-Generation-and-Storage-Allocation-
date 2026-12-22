#!/usr/bin/env bash
# Runs the compiler on sample programs. Usage: make && tests/run.sh
cd "$(dirname "$0")" || exit 1
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp ./*.fs25s2 "$tmp"
fail=0

check() {   # name, passed (0 = yes)
    if [ "$2" -eq 0 ]; then echo "PASS $1"; else echo "FAIL $1"; fail=1; fi
}

# A valid program must compile to the expected assembly.
../compile "$tmp/loop" && diff loop.expected.asm "$tmp/loop.asm"
check "loop compiles to the expected assembly" $?

# Invalid programs must be rejected with the right message.
rejects() {   # file, expected message
    out=$(../compile "$tmp/$1" 2>&1)
    [ $? -ne 0 ] && grep -qF "$2" <<< "$out"
    check "$1 is rejected" $?
}
rejects undefined "used before definition on line 3"
rejects redefined "redefined on line 2"
rejects syntax "expected ':' after print statement"

exit $fail
