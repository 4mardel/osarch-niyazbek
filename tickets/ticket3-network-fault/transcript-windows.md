# Transcript: Windows (CMD)

Machine: `lab02-windows` (Windows 11, VirtualBox NAT network 10.0.2.0/24, static address 10.0.2.50 from Lab 2).
Shell: Command Prompt as Administrator. Date: 18.12.2026, about 12:05–12:25 (Almaty).

To save each output I first defined a small macro:
`doskey s=$2 $3 $4 $5 $6 $7 $g $1.txt $t type $1.txt`, so `s w01 netsh interface show interface` means
`netsh interface show interface > w01.txt & type w01.txt`. The commands below are written in full.

Before the fault: [evidence/windows-before-fault.txt](evidence/windows-before-fault.txt) (8.8.8.8 and google.com answered).

## Diagnosis

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 1 | `mkd C:\t3 & cd /d C:\t3` | a working folder for the output files | `'mkd' is not recognized as an internal or external command` | **dead end:** my typo (`mkd` instead of `md`). Nothing to do with the fault. |
| 2 | `md C:\t3 & cd /d C:\t3` | prompt changes to `C:\t3>` | `C:\t3>` | working folder ready |
| 3 | `netsh interface show interface` → [w01](evidence/windows-01-interface-fault.txt) | `Ethernet` Enabled / Connected | `Disabled   Disconnected   Dedicated   Ethernet` | **Layer 1 is down: the adapter is switched off in Windows (Admin State = Disabled).** A disabled adapter means no address, gateway or DNS, so every check above it fails too. I didn't fix it yet. I wanted to see how the other layers looked first. |
| 4 | `ipconfig /all` → [w02](evidence/windows-02-ipconfig-fault.txt) | an `Ethernet adapter Ethernet` section with 10.0.2.50 | only the `Windows IP Configuration` header (host `lab02-windows`), **no adapter section at all** | Windows hides disabled adapters from ipconfig. There's no address, no gateway and no DNS server, which matches row 3. |
| 5 | `ping 10.0.2.1` → [w03](evidence/windows-03-ping-gateway-fault.txt) | replies from the gateway | `PING: transmit failed. General failure.` ×4, 100% loss | Not "Request timed out" (a packet sent but unanswered). "General failure" means Windows had no interface to send it on. Nothing leaves the machine. Checking DNS or the hosts file wouldn't tell me anything while the bottom layer is down. |

## Fix and proof

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 6 | `netsh interface set interface Ethernet admin=enabled` | no output, adapter comes up | no output | Same command the fault used, with `enabled` instead of `disabled`. Admin State is stored in Windows, so this is also the permanent fix (checked after reboot below). |
| 7 | `ping 10.0.2.1` → [w05](evidence/windows-05-ping-gateway-after-enable.txt) | replies | 4/4 replies, `time<1ms TTL=128` | gateway reachable: layers 1–2 back |
| 8 | `ping 8.8.8.8` → [w06](evidence/windows-06-ping-8888-after-enable.txt) | replies | 4/4, 78–96 ms, avg 87 ms | route to the internet works |
| 9 | `ping google.com` → [w07](evidence/windows-07-ping-google-after-enable.txt) | name resolves and replies | `google.com [173.194.221.101]`, 4/4, avg 119 ms | DNS works, so the hosts file and DNS servers weren't touched (if google.com resolved to an odd address, the hosts file would be the next thing to check) |
| 10 | `ipconfig /all` → [w08](evidence/windows-08-ipconfig-after-enable.txt) | Lab 2 settings | `Ethernet adapter Ethernet`, DHCP No, IPv4 10.0.2.50, mask 255.255.255.0, gateway 10.0.2.1, DNS 8.8.8.8 / 1.1.1.1 | exactly the static settings I set in Lab 2. The fault didn't change the address, only the adapter state |

## After reboot (`shutdown /r /t 0`)

The restart took about two minutes ("Restarting" spinner, then the VirtualBox logo). The VM wasn't frozen, just slow.

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 11 | `netsh interface show interface` → [wr1](evidence/windows-r1-interface-after-reboot.txt) | Enabled / Connected | `Enabled   Connected   Dedicated   Ethernet` | the fix survived the restart, and nothing switches the adapter off again at boot |
| 12 | `ping 10.0.2.1` → [wr2](evidence/windows-r2-ping-gateway-after-reboot.txt) | replies | 4/4, `time<1ms` | gateway OK |
| 13 | `ping 8.8.8.8` → [wr3](evidence/windows-r3-ping-8888-after-reboot.txt) | replies | 4/4, 101–265 ms, avg 172 ms | internet by IP OK (slower right after boot, but no loss) |
| 14 | `ping google.com` → [wr4](evidence/windows-r4-ping-google-after-reboot.txt) | name resolves and replies | `google.com [142.251.143.142]`, 4/4, avg 109 ms | names resolve after restart. **Ticket closed for this machine.** |

**Root cause:** the Ethernet adapter's administrative state was set to *Disabled* (the equivalent of
`netsh interface set interface Ethernet admin=disabled`). **Fix:** set it back to `admin=enabled`.
That setting is stored in Windows, so it survives a reboot (rows 11–14).
