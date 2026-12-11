---
name: backup-and-sync
description: Back up and synchronise files safely on Linux and macOS with rsync, restic, borg, rclone and Time Machine, including dry-runs, checksums, encrypted snapshots, retention and restore drills. USE WHEN the user asks to back up a folder, mirror or sync two machines or drives, set up an encrypted backup, restore lost files, verify a backup, or compare Time Machine and command-line options.
---

# Backup and Sync

A backup you have not restored is a guess. Always do a restore drill into a temporary directory before trusting a new setup.

## Rules

1. **3-2-1**: three copies, two media, one off-site.
2. **Dry-run first** for anything with `--delete`.
3. **Verify** with checksums or a test restore, not just exit code 0.
4. Keep the backup target **read-only** where possible; a backup that is mounted read-write can be encrypted by ransomware too.

## rsync (file trees, local or over SSH)

Trailing slash matters: `SRC/` copies the **contents**, `SRC` copies the **directory itself**.

```bash
rsync -aHAX --info=progress2 --dry-run SRC/ DEST/   # preview
rsync -aHAX --info=progress2 SRC/ DEST/             # copy
rsync -aHAX --delete --info=progress2 SRC/ DEST/    # mirror (DEST loses extra files)
```

- `-a` archive (recursive, perms, times, symlinks, owner/group)
- `-H` hard links, `-A` ACLs, `-X` xattrs
- macOS extended attributes need `-E`; on Linux `-X` covers xattrs
- `-n` is the short dry-run; `--checksum` compares content instead of size+mtime (slower, accurate)
- `--exclude-from=FILE`, `--filter=':- .gitignore'`

Remote and snapshot copies:

```bash
rsync -avz -e ssh ./ user@host:/srv/data/
rsync -a --link-dest=../latest SRC/ snapshots/$(date +%F)/   # hardlink snapshots
```

macOS ships an old rsync 2.6.9; `--info=progress2` fails there. `brew install rsync` gives 3.x (install as `rsync`, or use `grsync` if installed alongside).

## restic (encrypted, deduplicated, incremental)

```bash
export RESTIC_REPOSITORY=/mnt/backup/restic
export RESTIC_PASSWORD_FILE=~/.config/secrets/restic-pass   # mode 600
restic init
restic backup --exclude-caches --exclude='*.iso' ~/Documents ~/Pictures
restic snapshots
restic check
restic restore latest --target /tmp/restore
restic forget --keep-daily 7 --keep-weekly 4 --keep-monthly 12 --prune
```

Also supports `-r sftp:user@host:/path`, S3, B2, and `restic mount` for browsing snapshots. Keep the password file backed up separately; without it the repository is unrecoverable.

## borg (encrypted, deduplicated)

```bash
borg init --encryption=repokey-blake2 /mnt/backup/repo
borg create --stats --compression zstd,3 /mnt/backup/repo::'{now:%Y-%m-%d}' ~/Documents
borg list /mnt/backup/repo
borg extract /mnt/backup/repo::ARCHIVE
borg check /mnt/backup/repo
borg prune --keep-daily 7 --keep-weekly 4 --keep-monthly 12 /mnt/backup/repo
```

Export the key (`borg key export --paper`) and store it off the backup machine.

## rclone (cloud and remote storage)

```bash
rclone config                         # add a remote once
rclone sync SRC remote:DEST --dry-run --progress
rclone copy SRC remote:DEST --progress
rclone check SRC remote:DEST
rclone lsd remote:
```

`sync` deletes on the destination; `copy` never deletes. For a backup, prefer `copy` plus versioning on the remote.

## macOS Time Machine

```bash
tmutil destinationinfo
tmutil status
tmutil startbackup --block
tmutil listbackups
tmutil localsnapshot                 # APFS local snapshot
tmutil delete -d /Volumes/Backup -t 2026-01-01-120000
```

Time Machine excludes: `tmutil addexclusion PATH`. It handles system state; use rsync/restic for project trees and servers.

## Verify and restore

```bash
# checksum both sides (GNU vs macOS)
sha256sum FILE 2>/dev/null || shasum -a 256 FILE

# content comparison
diff -r SRC/ /tmp/restore/ | head
rsync -aHXn --checksum --itemize-changes SRC/ DEST/
```

Exclude churn that bloats backups: caches (`~/.cache`, `~/Library/Caches`), `node_modules`, build dirs, VM images, and anything reproducible. Do not exclude `.git` if the repo history is not pushed elsewhere.
