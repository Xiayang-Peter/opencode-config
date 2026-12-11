---
name: network-diagnostics
description: Diagnose connectivity, DNS, routing, ports, latency, TLS and packet loss from the Linux and macOS command line with ping, dig, curl, ss/lsof, traceroute/mtr, tcpdump and openssl. USE WHEN the user asks why a host is unreachable, DNS is failing, a port is not listening, a site is slow or timing out, TLS fails, or they need a scoped packet capture.
---

# Network Diagnostics

Work bottom-up and stop at the first broken layer. Testing the application before DNS and the port wastes time.

```
link -> local IP -> default route -> ICMP -> DNS -> TCP port -> TLS -> HTTP
```

## Interface, IP, route

```bash
ip -brief addr                    # Linux
ip route                          # Linux default route
ifconfig                          # macOS (and older Linux)
ipconfig getifaddr en0            # macOS Wi-Fi IP
route -n get default              # macOS gateway
```

Link check: `ip link` / `ifconfig -a`; Wi-Fi `nmcli device status` (Linux), `networksetup -listallhardwareports` (macOS).

## Reachability and DNS

```bash
ping -c 4 1.1.1.1                 # IP reachability, skips DNS
ping -c 4 example.com             # adds DNS + routing
```

If the IP pings but the name does not, it is DNS.

```bash
dig +short example.com
dig +short example.com @1.1.1.1   # bypass the local resolver
dig +trace example.com            # walk from the root
host -t A example.com
nslookup example.com
```

macOS cache: `dscacheutil -q host -a name example.com`; flush with `sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder`.
Linux/systemd-resolved: `resolvectl status`, `resolvectl query example.com`; flush `sudo resolvectl flush-caches`.

## Latency and path

```bash
traceroute example.com
mtr -rwzbc 20 example.com         # Linux; on macOS mtr needs sudo
tracepath example.com
```

Rising latency or `* * *` partway through usually means a lossy upstream or a firewall dropping probes; `mtr` shows per-hop loss over many probes.

## Ports and sockets

```bash
ss -tlnp                          # Linux listening TCP + process
ss -tunap                         # all TCP/UDP sockets
lsof -i :8080                     # who holds a port (both OSes)
lsof -nP -iTCP -sTCP:LISTEN        # macOS listeners
netstat -anv -p tcp               # macOS fallback
```

A service that is "running" but not reachable is often bound to `127.0.0.1` instead of `0.0.0.0`/`::`:

```bash
ss -tlnp | grep :8080             # shows the bind address
```

## HTTP and TLS

```bash
curl -vI https://example.com                      # headers + TLS handshake
curl -o /dev/null -s -w '%{http_code} %{time_total}\n' https://example.com
curl --resolve example.com:443:203.0.113.10 https://example.com   # test a host without DNS
curl -x http://proxy:3128 https://example.com     # through a proxy
curl --noproxy '*' https://example.com            # bypass proxy env
```

```bash
openssl s_client -connect example.com:443 -servername example.com </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates
```

Check proxy settings first when only one tool fails: `env | grep -i proxy`.

## Packet capture (scoped)

Always scope by host or port, and stop the capture when done.

```bash
sudo tcpdump -ni any port 443 and host 203.0.113.10
sudo tcpdump -ni en0 -w /tmp/cap.pcap 'tcp port 8080'
tcpdump -nr /tmp/cap.pcap | head
```

Wireshark opens the `.pcap` for deeper analysis. Do not capture other people's traffic or run broad captures on networks you do not own.

## Firewall and resolver state

```bash
sudo firewall-cmd --list-all      # firewalld (Fedora)
sudo ufw status verbose           # ufw (Debian/Ubuntu)
sudo nft list ruleset             # nftables
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate   # macOS
```

## Common failure map

| Symptom | Likely layer | First check |
|---|---|---|
| `ping IP` fails | link/route | `ip route`, Wi-Fi, cable |
| IP pings, name fails | DNS | `dig @1.1.1.1`, resolver config |
| Name resolves, connect hangs | firewall/port | `ss -tlnp`, `nc -vz host port` |
| Connection refused | nothing listening | `lsof -i :PORT` |
| TLS error | cert/SNI/time | `openssl s_client`, system clock |
| Only one app fails | proxy/app config | `env`, app proxy settings |
| Intermittent loss | upstream/wireless | `mtr -rwzbc 50 host` |
