#!/bin/sh
# The in-OS agents (kernel/agents.glo on kernel/agentkit.glo): boot headless,
# no network, and read the transcript of kernel/test_agents.glo:
#   a calm day (six goals, all done first time), a goal recalled from the
#   blackboard, days with the gremlin loose (repairs and rescues), a goal
#   given up after three tries, and every view working at the end.
set -e
cd "$(dirname "$0")/.."
make -s build/test_agents.iso
out=$(timeout 90 qemu-system-i386 -cdrom build/test_agents.iso -nic none -m 128 -display none \
  -device isa-debug-exit,iobase=0xf4,iosize=0x04 -no-reboot -serial stdio 2>&1 | tr -d '\r') || true
echo "$out"
fail() { echo "agents: FAIL ($1)"; exit 1; }
echo "$out" | grep -q '^6 done, 0 given up; 36 messages' || fail "calm day"
[ "$(echo "$out" | grep -c '^checker: .* ok, ')" -ge 20 ] || fail "checker oks"
echo "$out" | grep -q 'I remember this one' || fail "recall"
echo "$out" | grep -q '^    \. you       -> planner   GOAL' || fail "trace"
echo "$out" | grep -q '^gremlin: ' || fail "gremlin"
echo "$out" | grep -q '^fixer: .* -> ' || fail "fixer"
echo "$out" | grep -q '^watchdog: .*went quiet' || fail "watchdog"
echo "$out" | grep -q 'giving up after 3 tries' || fail "give up"
echo "$out" | grep -q '^  id name' || fail "ps"
echo "$out" | grep -q '^  task goal' || fail "tasks"
echo "$out" | grep -q '^  goal .* (recalled' || fail "memory"
echo "$out" | grep -q 'the agents are stuck' && fail "stuck"
echo "$out" | grep -q '^agents ok' || fail "did not finish"
echo "agents: pass"
