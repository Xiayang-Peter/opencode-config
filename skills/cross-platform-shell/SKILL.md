---
name: cross-platform-shell
description: Write and debug shell scripts and one-liners that must run on both Linux (GNU coreutils) and macOS (BSD userland) - OS detection, GNU-vs-BSD flag differences for sed, date, stat, readlink, grep, base64, tar, checksums, clipboard and open commands, and portable POSIX sh patterns. USE WHEN a script or command must work on both Linux and macOS, or a command works on one OS and fails on the other.
---

# Cross-Platform Shell (Linux + macOS)

The same command often fails across platforms because macOS ships **BSD** userland while Linux ships **GNU** coreutils. Detect first, branch only where needed.

```bash
case "$(uname -s)" in
  Darwin) OS=mac ;;
  Linux)  OS=linux ;;
  *)      OS=unknown ;;
esac
```

## GNU vs BSD quick reference

| Task | GNU / Linux | BSD / macOS |
|---|---|---|
| In-place sed | `sed -i 's/a/b/' f` | `sed -i '' 's/a/b/' f` |
| sed extended regex | `sed -E` (also works on macOS) | `sed -E` |
| Date, N days ago | `date -d '-1 day' +%F` | `date -v-1d +%F` |
| Epoch from date | `date -d "$d" +%s` | `date -j -f "%Y-%m-%d" "$d" +%s` |
| File metadata | `stat -c '%s %Y' f` | `stat -f '%z %m' f` |
| Resolve symlink | `readlink -f f` | `readlink f` or `realpath f` (no `-f`) |
| `grep -P` | supported | **not** in BSD grep; use `ggrep -P` or `rg` |
| `xargs -r` | supported | not supported; guard empty input |
| `find -printf` | supported | not supported; use `find -exec` |
| Base64 decode | `base64 -d` | `base64 -D` (or `openssl base64 -d`) |
| SHA-256 | `sha256sum f` | `shasum -a 256 f` |
| MD5 | `md5sum f` | `md5 f` |
| Hex dump | `xxd` | `xxd` (brew) or `hexdump -C` |
| File type | `file -b f` | `file -b f` |
| Timeout | `timeout 5 cmd` | `gtimeout 5 cmd` (brew coreutils) |

Portable alternatives that avoid the branch:

```bash
# in-place edit without -i portability issues
tmp=$(mktemp) && sed 's/a/b/' f > "$tmp" && mv "$tmp" f

# epoch -> date, both
date -r "$epoch" +%F 2>/dev/null || date -d "@$epoch" +%F

# checksum, both
if command -v sha256sum >/dev/null; then sha256sum f; else shasum -a 256 f; fi
```

## Portable script baseline

```bash
#!/usr/bin/env bash
set -euo pipefail
```

- `#!/usr/bin/env bash` works on both when bash exists; macOS ships bash 3.2, so avoid bash 4+ features (`mapfile`, associative arrays, `${var,,}`) unless you require a newer bash. For maximum portability use `#!/bin/sh` and avoid `[[ ]]`, arrays, `local`, and `==`.
- Test for commands with `command -v NAME >/dev/null 2>&1`, not `which`.
- Print with `printf '%s\n'`, not `echo -e`.
- Quote every expansion: `"$var"`, `"${arr[@]}"`.
- Provide a no-op default: `"${1:-}"`.

## Bytes, sorting, and locale

```bash
LC_ALL=C sort          # identical ordering on both platforms
LC_ALL=C grep
```

`sort -V`, `sort --parallel`, and `sort -h` differ; `-h` is not on older macOS. Do numeric/version sorting explicitly when it matters.

## Desktop integration

| Action | Linux | macOS |
|---|---|---|
| Copy to clipboard | `wl-copy` (Wayland), `xclip -selection clipboard` (X11) | `pbcopy` |
| Paste | `wl-paste`, `xclip -o -sel clip` | `pbpaste` |
| Open file/URL | `xdg-open` | `open` |
| Notification | `notify-send "Title" "Body"` | `osascript -e 'display notification "Body" with title "Title"'` |
| Screenshot | `grim`, `gnome-screenshot`, `spectacle` | `screencapture -x out.png` |
| Watch files | `inotifywait -m DIR` | `fswatch DIR` (brew) |
| CPU count | `nproc` | `sysctl -n hw.ncpu` |
| RAM total | `free -h` | `sysctl -n hw.memsize` |
| User home | `$HOME` | `$HOME` (same) |
| Terminal size | `tput cols lines` | `tput cols lines` |

## Archives

```bash
tar -czf out.tgz DIR              # same flags on both
tar -xzf out.tgz
unzip archive.zip                 # both
zip -r out.zip DIR
```

`tar --exclude` placement and `--no-same-owner` differ; on macOS, BSD tar reads zip natively. Always verify with `tar -tzf` before extracting over existing files.

## Debugging "works on Linux, fails on macOS"

1. Run `uname -s` and `command -v CMD` on the failing host.
2. Check the flag against the table above - the usual suspects are `sed -i`, `date -d`, `readlink -f`, `grep -P`, `xargs -r`, and `stat -c`.
3. Reproduce with the portable alternative from this file.
4. If a tool must exist on both, install it via the package manager (`brew install coreutils findutils gnu-sed grep gnu-tar` puts `gsed`, `gfind`, `gdate`, `ggrep`, `gtar` on PATH).
