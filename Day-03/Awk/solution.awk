#!/usr/bin/awk -f

# Usage: cat example | ./solution.awk -v part=1
# Runs on any POSIX awk; check_awk() stops early if this awk lacks a feature the solver uses.

function fail(msg) {
    print "solution.awk: " msg > "/dev/stderr"
    exit 1
}

# gawk reports its version in PROCINFO; other awks have no in-script version
function awk_name() {
    if ("version" in PROCINFO)
        return "gawk " PROCINFO["version"]
    return "this awk (run awk --version to see which)"
}

function unsupported(feature) {
    fail(awk_name() " failed the " feature " check, so it cannot run this solver.\n" \
         "Run the solver with gawk or another POSIX awk instead, for example:\n" \
         "  cat example | gawk -f solution.awk -v part=1")
}

# Find the next mul(X,Y), do(), or don't() in s; sets RSTART and RLENGTH
function next_op(s) {
    return match(s, /mul\([0-9]+,[0-9]+\)|do\(\)|don't\(\)/)
}

# Run every awk feature the solver uses on a known string
function check_awk(    nums) {
    if (next_op("x$mul(12,34)!") != 3 || RLENGTH != 10)
        unsupported("match() on mul(X,Y)")
    if (next_op("mul(1,2]don't()") != 9 || RLENGTH != 7)
        unsupported("match() on don't()")
    if (next_op("mul( 1,2)do()") != 10 || RLENGTH != 4)
        unsupported("match() on do()")
    if (substr("mul(12,34)", 5, 10 - 5) != "12,34")
        unsupported("substr()")
    if (split("12,34", nums, ",") != 2 || nums[1] * nums[2] != 408)
        unsupported("split()")
}

function solve(part1,    total, active, line, status, nlines, op, nums) {
    total = 0
    active = 1
    while ((status = (getline line)) > 0) {
        nlines++
        while (next_op(line)) {
            op = substr(line, RSTART, RLENGTH)
            if (op == "don't()") {
                active = 0
            } else if (op == "do()") {
                active = 1
            } else if (active || part1) {
                # Strip "mul(" and ")" to get the two numbers
                split(substr(op, 5, RLENGTH - 5), nums, ",")
                total += nums[1] * nums[2]
            }
            line = substr(line, RSTART + RLENGTH)
        }
    }
    if (status < 0)
        fail("could not read the puzzle input from stdin")
    if (nlines == 0)
        fail("no puzzle input on stdin; pipe it in, for example:\n  cat example | ./solution.awk -v part=" part)
    return total
}

BEGIN {
    check_awk()
    if (part != 1 && part != 2)
        fail("pick a part with -v part=1 or -v part=2, for example:\n  cat example | ./solution.awk -v part=1")
    print solve(part == 1)
}
