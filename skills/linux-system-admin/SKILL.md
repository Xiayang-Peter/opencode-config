---
name: linux-system-admin
description: Day-to-day Linux administration from the shell across Fedora/Bazzite (rpm-ostree, dnf, flatpak), Debian/Ubuntu (apt), and Arch (pacman) - packages, systemd units and logs, disks, processes, network, users, permissions, and safe changes on immutable hosts. USE WHEN the user asks to install/remove/update software, enable or debug a systemd service, read journal logs, check disk space, ports, processes or permissions, configure a firewall, or manage a Fedora Atomic/Bazzite system.
---

# Linux System Administration

Work out the distro and whether it is immutable **before** suggesting any install command. The wrong package manager is the most common failure.

```bash
cat /etc/os-release          # ID, VERSION_ID
command -v rpm-ostree && rpm-ostree status   # Fedora Atomic / Bazzite
uname -m                     # x86_64, aarch64
```

## Package management

| Distro | Install | Search | Remove | Update |
|---|---|---|---|---|
| Fedora (traditional) | `sudo dnf install PKG` | `dnf search TERM` | `sudo dnf remove PKG` | `sudo dnf upgrade` |
| Bazzite / Silverblue / Kinoite (immutable) | `rpm-ostree install PKG` then **reboot** | `dnf search` (rpm) or `flatpak search` | `rpm-ostree uninstall PKG` | `rpm-ostree upgrade` |
| Debian / Ubuntu | `sudo apt install PKG` | `apt search TERM` | `sudo apt remove PKG` | `sudo apt update && sudo apt upgrade` |
| Arch | `sudo pacman -S PKG` | `pacman -Ss TERM` | `sudo pacman -Rns PKG` | `sudo pacman -Syu` |
| Any (GUI apps) | `flatpak install flathub APP_ID` | `flatpak search TERM` | `flatpak uninstall APP_ID` | `flatpak update` |

On an immutable host, **never run `sudo dnf install`** - it changes the running root, is lost on the next update, and can brick the deployment. Layered packages go through `rpm-ostree`; for a mutable toolchain use `distrobox` or `toolbox`.

```bash
# immutable host: layered package + reboot
rpm-ostree install htop && systemctl reboot

# mutable container for dev tooling instead of layering
distrobox create --name dev --image fedora:latest
distrobox enter dev
```

## systemd

```bash
systemctl status UNIT            # state + recent log lines
systemctl start|stop|restart UNIT
sudo systemctl enable --now UNIT # enable at boot and start now
systemctl list-units --failed    # what broke
systemctl --user status UNIT     # per-user services (no sudo)
```

Logs (journald):

```bash
journalctl -u UNIT -f            # follow one unit
journalctl -u UNIT --since "1 hour ago"
journalctl -b -p err             # this boot, errors only
journalctl -b -1                 # previous boot
journalctl --disk-usage
```

User units live in `~/.config/systemd/user/`; after editing one run `systemctl --user daemon-reload`.

## Disks, processes, network

```bash
df -h                            # mounted filesystems and free space
du -sh DIR                       # size of one directory
lsblk -f                         # block devices, filesystems, UUIDs
ncdu /                           # interactive disk usage (install ncdu)
lsof -i :8080                    # what holds a port
ss -tlnp                         # listening TCP sockets + process
ps aux --sort=-%mem | head       # top memory consumers
pgrep -af PATTERN                # find a process by name
```

```bash
ip -brief addr                   # interfaces
nmcli device status              # NetworkManager state
nmcli connection up NAME
ping -c 3 HOST
dig +short HOST                  # DNS answer
```

## Users, permissions, firewall

```bash
id USER                          # uid, gid, groups
sudo usermod -aG GROUP USER      # add to group (re-login to apply)
sudo chown -R USER:GROUP PATH
chmod 600 FILE                   # owner read/write only
```

```bash
sudo firewall-cmd --list-all                 # firewalld (Fedora)
sudo firewall-cmd --add-service=http --permanent && sudo firewall-cmd --reload
sudo ufw status                              # ufw (Debian/Ubuntu)
```

## Flatpak specifics

```bash
flatpak list --app
flatpak run APP_ID
flatpak override --user --filesystem=home APP_ID   # grant access
flatpak info --show-permissions APP_ID
```

## Safety rules

- Read the command before running it; prefer `--dry-run`/`-s` where available.
- `rpm-ostree` changes need a reboot and can be rolled back with `rpm-ostree rollback`.
- Never chain `rm -rf` with a variable you have not printed first.
- Do not disable SELinux or a firewall to "make it work"; find the denied action in `journalctl -t setroubleshoot` or `ausearch -m avc -ts recent`.
- On Bazzite, package and OS changes go through `ujust` recipes when one exists (`ujust --list`).

## Time and hostname

```bash
timedatectl                      # timezone, NTP sync state
hostnamectl
```
