---
name: macos-system-admin
description: macOS administration from the terminal - Homebrew, launchd services, defaults, Keychain, diskutil, softwareupdate, sips, pbcopy/pbpaste, osascript/JXA, Shortcuts, and network diagnostics. USE WHEN the user asks to install software with brew, manage a launchd service, read or write a macOS preference, inspect disks or Time Machine, run AppleScript automation, copy to the clipboard, convert images, or troubleshoot macOS from the shell.
---

# macOS System Administration

Confirm the OS and CPU before choosing paths or flags - Apple Silicon and Intel differ in Homebrew prefixes.

```bash
sw_vers                          # ProductName, ProductVersion, BuildVersion
uname -m                         # arm64 (Apple Silicon) or x86_64 (Intel)
echo $SHELL
```

Homebrew prefix: `/opt/homebrew` on Apple Silicon, `/usr/local` on Intel. Never hard-code it; use `$(brew --prefix)`.

## Homebrew

```bash
brew --prefix
brew install PKG                 # formula (CLI)
brew install --cask APP          # GUI app
brew search TERM
brew list
brew upgrade
brew doctor                      # diagnose PATH/permission problems
```

Declarative setup: keep a `Brewfile` and run `brew bundle install --file Brewfile`; `brew bundle dump --force` regenerates it.

Services managed by brew:

```bash
brew services list
brew services start NAME
brew services restart NAME
```

## launchd (the macOS service manager)

```bash
launchctl list                              # running jobs (PID, status, label)
launchctl print gui/$(id -u)/LABEL         # detailed state for a user job
launchctl kickstart -k gui/$(id -u)/LABEL  # restart a job
```

Plists: `~/Library/LaunchAgents/` (user), `/Library/LaunchAgents/` (all users), `/Library/LaunchDaemons/` (system, no login). Modern commands:

```bash
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.example.job.plist
launchctl bootout   gui/$(id -u) ~/Library/LaunchAgents/com.example.job.plist
launchctl enable    gui/$(id -u)/com.example.job
```

Legacy `launchctl load`/`unload` still works but `bootstrap`/`bootout` is preferred. After editing a plist, bootout then bootstrap again.

## defaults (preferences)

```bash
defaults read com.apple.dock
defaults read -g                          # global domain
defaults write com.apple.dock autohide -bool true
defaults delete com.apple.dock autohide
killall Dock                              # apply for apps that cache prefs
```

`defaults` reads/writes the user preference domain; some system settings are protected by SIP and only change through System Settings or a configuration profile.

## Keychain and security

```bash
security list-keychains
security find-generic-password -s SERVICE -w    # print a password
security add-generic-password -a ACCOUNT -s SERVICE -w PASSWORD -U
security find-identity -v -p codesigning        # signing identities
spctl --status                                  # Gatekeeper
xattr -d com.apple.quarantine APP.app           # clear quarantine (only when trusted)
```

Never print a secret into shell history with `-w` when you can pipe it or use `-l` to label only.

## Disks, backups, updates

```bash
diskutil list
diskutil info disk0
df -h
tmutil listlocalsnapshots /
tmutil status
```

```bash
softwareupdate -l                 # available updates
sudo softwareupdate --install --all
mas list                          # App Store apps (brew install mas)
mas upgrade
```

## Clipboard, files, images

```bash
pbcopy  < file.txt                # copy stdin to clipboard
pbpaste > file.txt                # clipboard to stdout
open .                            # reveal in Finder
open -a "App Name" FILE
```

```bash
sips -Z 1600 image.png            # resize longest side to 1600 px
sips -s format jpeg image.png --out image.jpg
textutil -convert txt file.rtf
qlmanage -t -s 800 -o . file.pdf  # thumbnail
```

## Automation

```bash
osascript -e 'display notification "Done" with title "Build"'
osascript -e 'tell application "Finder" to empty trash'
osascript -l JavaScript -e 'Application("Finder").windows.length'   # JXA
shortcuts list
shortcuts run "Shortcut Name"
```

## Network

```bash
networksetup -listallhardwareports
ipconfig getifaddr en0            # current IP on Wi-Fi (en0 on most Macs)
lsof -i :8080
ping -c 3 HOST
dig +short HOST
```

Flush DNS:

```bash
sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder
```

Wi-Fi power:

```bash
networksetup -setairportpower en0 off
networksetup -setairportpower en0 on
```

## Power and sleep

```bash
pmset -g                          # current power settings
caffeinate -dimsu                  # keep awake while a task runs
caffeinate -t 3600 sleep           # stay awake for one hour
```

## Safety rules

- Do not disable SIP (`csrutil disable`) unless the user explicitly asks and understands the consequence.
- Do not `sudo rm -rf` inside `/System`, `/Library`, or `~/Library` without naming the exact path first.
- `defaults write` affects the current user; confirm before changing an app-wide or system-wide setting.
- On Apple Silicon, a `bad CPU type` error means an x86_64 binary under Rosetta; check `file BINARY` and `arch -arm64`.
