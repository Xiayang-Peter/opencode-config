---
name: process-and-performance
description: Find what is consuming CPU, memory, disk or network on Linux and macOS, inspect processes and open files, and trace a misbehaving process with ps, top/btop, vm_stat, lsof, strace/dtruss, perf/sample and systemd tools. USE WHEN the user asks why the machine is slow, hot, out of memory or disk, which process is using a port or file, how to trace or safely kill a process, or how to read load and memory pressure.
---

# Process and Performance

Measure before changing anything. "Slow" is CPU, memory pressure, disk I/O, network, or thermal throttling - each has a different first command.

## Snapshot

```bash
uptime                            # load average: 1m, 5m, 15m
ps aux --sort=-%cpu | head        # Linux: top CPU
ps aux --sort=-%mem | head        # Linux: top memory
ps -Ao pid,%cpu,%mem,etime,comm -r | head   # macOS/BSD: sort by CPU
```

Load average is runnable + uninterruptible tasks; on a 8-core box a load near 8 is saturated, not a bug. High load with low CPU usually means I/O wait.

Live views: `btop` (both, best default), `htop`, `top`. On macOS `top -o cpu` / `top -o mem`.

## Memory

```bash
free -h                           # Linux
vmstat 1 5                        # Linux: si/so swapping, wa I/O wait
cat /proc/meminfo | head
```

```bash
vm_stat                           # macOS page counts
memory_pressure                   # macOS: system-wide pressure
sysctl -n hw.memsize              # total RAM in bytes
```

Real trouble is **swap activity** and **memory pressure**, not a large `used` number - Linux uses spare RAM for cache. On macOS watch `Pages wired`, `compressed`, and swapouts.

OOM kill evidence:

```bash
dmesg -T | grep -i 'killed process'          # Linux
journalctl -k | grep -i -E 'oom|out of memory'
log show --last 10m --predicate 'eventMessage CONTAINS "memorystatus"'   # macOS
```

## CPU, disk, network per process

```bash
top -b -n1 -o %CPU | head -15
iostat -x 1 3                     # Linux (sysstat); macOS has iostat but fewer fields
iotop -oPa                        # Linux: per-process disk I/O
systemd-cgtop                     # Linux: per-cgroup CPU/mem/IO
```

```bash
powermetrics --samplers cpu_power -n 5 -i 1000    # macOS, sudo: power/thermal
pmset -g therm                                    # macOS thermal state
```

Network per process: `lsof -i -nP` (both), `ss -tunap` (Linux), `nettop` (macOS).

## Processes, trees, files

```bash
pgrep -af PATTERN                 # find by name/args
pstree -p [PID]                   # tree (brew install pstree on macOS)
ps -eo pid,ppid,lstart,etime,cmd | grep PATTERN   # when did it start
lsof -p PID                       # files, sockets, libs
lsof +D /path                     # who holds a directory
```

Find what holds a port or deleted file: `lsof -i :PORT`, `lsof | grep deleted` (space can be reclaimed only after the holder exits or is restarted).

## Trace a process

```bash
strace -f -p PID -e trace=file,network          # Linux: syscalls
strace -c -p PID                                # Linux: syscall summary
perf top -p PID                                 # Linux: sampling profiler
perf record -g -p PID -- sleep 10 && perf report
```

```bash
sudo dtruss -p PID                              # macOS (SIP restricts system binaries)
sample PID 5 -file /tmp/sample.txt              # macOS: stack sample
spindump                                        # macOS: system-wide hang report
```

If ptrace is blocked, check `kernel.yama.ptrace_scope` (Linux, `/proc/sys/kernel/yama/ptrace_scope`); `1` allows tracing your own children only.

## Signals and safe kills

```bash
kill -TERM PID                    # ask it to exit (default, safe)
kill -INT PID                     # Ctrl-C equivalent
kill -KILL PID                    # last resort: no cleanup, can corrupt state
pkill -TERM -f 'pattern'          # match full command line; confirm with pgrep first
```

Rules: print the PID and command (`ps -p PID -o pid,cmd`) before killing; never `kill -9 1`; prefer restarting a systemd unit (`sudo systemctl restart UNIT`) so the supervisor cleans up.

## Services and logs

```bash
systemctl list-units --failed
systemctl status UNIT
journalctl -u UNIT --since "15 min ago" -p warning
```

macOS: `launchctl print gui/$(id -u)/LABEL`, `log show --last 5m --predicate 'process == "NAME"'`.

## Tips

- `nice -n 10 CMD` lowers CPU priority; `ionice -c2 -n7 CMD` (Linux) lowers disk priority.
- `cpulimit -p PID -l 50` (optional) caps a runaway CPU process when you cannot kill it.
- `caffeinate -i` (macOS) prevents idle sleep; `systemd-inhibit` (Linux) does the equivalent for a command.
- A laptop that is hot but not busy is often `powermetrics`/`pmset -g therm` showing thermal throttling, not a runaway process.
