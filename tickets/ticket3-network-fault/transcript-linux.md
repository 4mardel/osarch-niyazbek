# Transcript: Linux (bash)

Machine: `lab01-ubuntu` (Ubuntu 26.04 LTS, VirtualBox NAT network 10.0.2.0/24, DHCP, address 10.0.2.5 before the fault).
Shell: bash on the VM console (tty1), user `damir`. Date: 18.12.2026, about 12:00–12:25 (Almaty).
Outputs were saved with `| tee lNN.txt` in `~/t3`. Error messages go to stderr, which `tee` doesn't capture, so I copied those from the screen into the Got column.

Before the fault: [evidence/linux-before-fault.txt](evidence/linux-before-fault.txt) (8.8.8.8 and google.com answered).

## Diagnosis

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 1 | (on the host) `ssh -p 2222 damir@127.0.0.1` → [host-ssh-probe](evidence/host-ssh-probe.txt) | a login prompt, as in earlier labs | `Connection timed out during banner exchange` | **dead end for working, useful as a symptom:** VirtualBox accepts the connection on port 2222 but the guest at 10.0.2.5 never answers. So I can't work over SSH and have to use the VM console. The guest isn't on the network at all. |
| 2 | `ip link` → [l01](evidence/linux-01-ip-link-fault.txt) | `enp0s3: <BROADCAST,MULTICAST,UP,LOWER_UP> … state UP` | `enp0s3: <BROADCAST,MULTICAST> … state DOWN` | **Layer 1 is down: the interface isn't up** (no `UP` flag). The cable is fine (it's a virtual NIC and VirtualBox shows it attached), so something in the guest keeps it down |
| 3 | `ip addr` → [l02](evidence/linux-02-ip-addr-fault.txt) | `inet 10.0.2.5/24` on enp0s3 | only `lo` has addresses, **enp0s3 has no `inet`** | no DHCP address, because DHCP never runs on a link that's down |
| 4 | `ip route` → [l03](evidence/linux-03-ip-route-fault-EMPTY.txt) | `default via 10.0.2.1 dev enp0s3` | **empty output** (saved file is 0 bytes) | no routes at all, not even the local subnet |
| 5 | `ping -c2 10.0.2.1` | 2 replies | `ping: connect: Network is unreachable` | The kernel has no route, so it doesn't even try to send. That's different from 100% packet loss. DNS can't be the problem yet. |
| 6 | `ls -l /etc/netplan/` | the installer file from the install date | `-rw------- 1 root root 92 Dec 18 06:52 00-installer-config.yaml` | **modified today at 06:52 UTC = 11:52 Almaty**, which is when the other pair ran the script. This is the file to read. |
| 7 | `sudo cat /etc/netplan/* \| tee l05.txt` → [l05](evidence/linux-05-netplan-fault.txt) | `enp0s3: dhcp4: true` | `dhcp4: true` **plus `activation-mode: off`** | **Root cause found.** `activation-mode: off` tells systemd-networkd to keep the interface down and never configure it. DHCP is still "on" but never runs. |

## Fix and proof

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 8 | `sudo ip link set enp0s3 up` | the link comes up (temporary fix) | no error | the command was accepted |
| 9 | `ip addr show enp0s3` → [l06](evidence/linux-06-ip-addr-after-manual-up.txt) | `UP`, then a DHCP address | still `<BROADCAST,MULTICAST> state DOWN`, no `inet` | **dead end:** the temporary fix doesn't work against this fault. networkd enforces `activation-mode: off` and puts the link straight back down, and even if it stayed up, nothing would run DHCP. Confirms the setting comes from the netplan config and not a one-off `ip link set down` |
| 10 | `ping -c2 8.8.8.8` | — | `ping: connect: Network is unreachable` | unchanged, as row 9 predicted |
| 11 | `sudo cp /etc/netplan/00-installer-config.yaml /root/np.bak` | silent copy | silent | backup of the broken file before editing it |
| 12 | `sudo sed -i '/activation-mode/d' /etc/netplan/00-installer-config.yaml` | silent | silent | removes the one bad line |
| 13 | `sudo cat /etc/netplan/* \| tee l07.txt` → [l07](evidence/linux-07-netplan-fixed.txt) | only `dhcp4: true` under enp0s3 | `enp0s3:` / `dhcp4: true` | the file is back to the installer's version |
| 14 | `sudo netplan apply` | no output, networkd reconfigures enp0s3 | no output (about 8 s) | config applied |
| 15 | `ip addr show enp0s3` → [l08](evidence/linux-08-ip-addr-after-apply.txt) | `UP`, `inet 10.0.2.5/24` | `<BROADCAST,MULTICAST,UP,LOWER_UP> … state UP`, `inet 10.0.2.5/24 … dynamic` | link up and DHCP answered (same address as before the fault) |
| 16 | `ip route` → [l09](evidence/linux-09-ip-route-after-apply.txt) | `default via 10.0.2.1` | `default via 10.0.2.1 dev enp0s3 proto dhcp src 10.0.2.5 metric 100` (+ subnet routes) | route out restored |
| 17 | `ping -c2 8.8.8.8` → [l10](evidence/linux-10-ping-8888-after-apply.txt) | 2 replies | 2/2, avg 87.6 ms | internet by IP works |
| 18 | `ping -c2 google.com` → [l11](evidence/linux-11-ping-google-after-apply.txt) | name resolves and replies | `google.com (173.194.220.138)`, 2/2, avg 100.9 ms | DNS works. Nothing else was broken |
| 19 | (on the host) `scp -P 2222 damir@127.0.0.1:t3/*.txt …` → [host-ssh-probe](evidence/host-ssh-probe.txt) | a password prompt | `Permission denied (publickey,password)` | **dead end for copying files** (no SSH key on the host), **but proves the guest answers on the network now**. I copied the files later with `curl -T` to the host instead |

## After reboot (`sudo reboot`)

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 20 | (on the host, 12:19:06) `ssh -p 2222 damir@127.0.0.1 true` → [host-ssh-probe](evidence/host-ssh-probe.txt) | sshd answers | `Permission denied (publickey,password)` | sshd answered without anyone logging in, so the network came up by itself at boot |
| 21 | login banner on tty1 | `IPv4 address for enp0s3` | `IPv4 address for enp0s3: 10.0.2.5` | address present right after boot |
| 22 | `ip addr show enp0s3` → [r1](evidence/linux-r1-ip-addr-after-reboot.txt) | `UP`, `inet 10.0.2.5/24` | `UP,LOWER_UP … state UP`, `inet 10.0.2.5/24 … dynamic` | the netplan fix survives a restart |
| 23 | `ip route` → [r2](evidence/linux-r2-ip-route-after-reboot.txt) | `default via 10.0.2.1` | `default via 10.0.2.1 dev enp0s3 proto dhcp …` | route out OK |
| 24 | `ping -c2 10.0.2.1` → [r3](evidence/linux-r3-ping-gateway-after-reboot.txt) | 2 replies | 2/2, 0.177–0.233 ms | gateway OK |
| 25 | `ping -c2 8.8.8.8` → [r4](evidence/linux-r4-ping-8888-after-reboot.txt) | 2 replies | 2/2, avg 80.0 ms | internet by IP OK |
| 26 | `ping -c2 google.com` → [r5](evidence/linux-r5-ping-google-after-reboot.txt) | resolves and replies | `google.com (173.194.220.139)`, 2/2, avg 97.8 ms | names resolve after restart. **Ticket closed for this machine.** |

**Root cause:** `activation-mode: off` was added under `enp0s3` in `/etc/netplan/00-installer-config.yaml`
(file modified 18.12 06:52 UTC). **Fix:** removed that line, `sudo netplan apply`, reboot-tested.
A plain `ip link set up` was not enough (row 9).
