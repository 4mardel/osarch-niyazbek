# Ticket 3 — The intern cannot see the shared folder

**Pair:** Damir Niyazbek (CYB6-26) and **TODO: partner's name**
**Machines:** `lab01-ubuntu` (Ubuntu 26.04 LTS) and `lab02-windows` (Windows 11), both on Damir's laptop (ASUS TUF Gaming F15, VirtualBox NAT network 10.0.2.0/24)
**Who did which machine:** TODO (for example: Damir at the keyboard on both VMs, partner writing the rows; fill in what actually happened)

## 1. What was asked

> From: Madina S. (Accounts) · Subject: internet not working on the new machines
>
> The intern cannot open the shared folder and says the internet is broken. I checked on my
> machine and everything is fine. Both new computers have the problem. It was working on
> Friday. Please fix today, we have reporting.

## 2. What was actually needed

**What the message tells me before I touch anything**

- "It was working on Friday": something changed since a known good state. I have that state on record in [linux-before-fault.txt](evidence/linux-before-fault.txt) and [windows-before-fault.txt](evidence/windows-before-fault.txt), and as the `before-ticket3` snapshot on both VMs.
- "I checked on my machine and everything is fine": the office network, the router and the internet connection work. The problem is inside the two new machines, so I start on the machines, not the network.
- "Both new computers have the problem": it's tempting to look for one shared cause, but the two machines run different operating systems, so I checked each one separately. They turned out to be two different faults with the same symptom.

**What the message gets wrong**

- "The internet is broken": it isn't. Neither machine could reach even the gateway, the first hop inside the office. "Internet" and "shared folder" are the same symptom: the machine can't send anything onto the network at all. A fix aimed at the internet (DNS, proxy, the router) would have wasted the day.
- "Cannot open the shared folder" sounds like a permissions or file-server problem. It was the bottom layer, the network card.

**What was missing, and what I assumed**

| Missing | What I assumed |
|---|---|
| Which shared folder, on which server | There's no file server in the lab, so I read the "shared folder" as any network resource, as the brief says. My target: each VM reaches the gateway, the internet by IP, and a name (google.com), and still does after a restart. |
| What exactly the error looks like | Nothing quoted, so I didn't trust the word "internet" and worked from the bottom layer up. |
| Whether anything was changed on purpose (an update, an admin) | Assumed nothing on the machines was meant to be different, so any change since Friday counts as the fault. |
| Whether a quick fix today is enough | No: "fix today" still has to survive the next restart, or Madina calls again tomorrow morning. |

## 3. What I did

**Windows** ([transcript-windows.md](transcript-windows.md)). `netsh interface show interface` showed the `Ethernet` adapter **Admin State: Disabled**. `ipconfig /all` listed no adapter at all, and `ping 10.0.2.1` failed with *General failure*: Windows had no interface to send on. **Root cause:** the adapter was administratively disabled. **Fix:** `netsh interface set interface Ethernet admin=enabled`. Windows stores this setting, so the same command is the temporary fix and the permanent one. The gateway, 8.8.8.8 and google.com answered at once. `ipconfig /all` showed my static Lab 2 settings untouched (10.0.2.50/24, gateway 10.0.2.1, DNS 8.8.8.8 and 1.1.1.1).

**Ubuntu** ([transcript-linux.md](transcript-linux.md)). SSH from the host timed out, so I worked on the VM console. `ip link` showed `enp0s3` **DOWN** with no `UP` flag. `ip addr` showed no address and `ip route` was empty, and the gateway ping said *Network is unreachable*. `ls -l /etc/netplan/` showed the config file had been modified **today at 06:52 UTC**, the time the script ran, and it contained a new line, **`activation-mode: off`**. The temporary fix `sudo ip link set enp0s3 up` **did not work**: networkd kept the link down, which proved the setting came from the config, not a one-off command. **Root cause:** `activation-mode: off` in `/etc/netplan/00-installer-config.yaml`. **Fix:** backed up the file, deleted that line with `sed`, then ran `sudo netplan apply`. The link came up, DHCP gave 10.0.2.5 again, and 8.8.8.8 and google.com answered.

**After-reboot check.** I restarted both VMs (`sudo reboot`, `shutdown /r /t 0`) and ran the tests again without changing anything. Ubuntu's SSH server answered the host before anyone logged in. On both machines the adapter is up, the gateway answers, 8.8.8.8 answers, and google.com resolves and answers (Windows rows 11–14, Linux rows 20–26). I didn't change any VirtualBox network settings, turn off any firewall, or restore the snapshot.

**Which shell made the fault easier to find: bash.** Bash showed both the *state* and the *reason*. `ip link` prints the missing `UP` flag on one line, `ls -l` dated the change to the minute of the fault script, and `cat` showed the exact line that caused it: on Linux the network configuration is a plain text file. CMD's `netsh interface show interface` found the disabled adapter just as fast, but it only shows the *current state*. Nothing in CMD shows *when* or *why* it was disabled (that would need the event log). And `ipconfig /all` actively misleads: it hides a disabled adapter instead of saying it's down, so it looks like there's no network card at all.

## 4. Evidence

All files in [evidence/](evidence/) are raw command output saved with `>` / `tee` inside the VMs and copied to the host with `curl -T`. `host-ssh-probe.txt` was run on the host.

| File | What it proves |
|---|---|
| `linux-before-fault.txt`, `windows-before-fault.txt` | both VMs reached 8.8.8.8 and google.com before the fault ("it was working on Friday") |
| `host-ssh-probe.txt` | during the fault the Ubuntu guest didn't answer at all (banner timeout); after the fix and after the reboot its SSH server answered |
| `windows-01-interface-fault.txt` | Ethernet adapter **Disabled / Disconnected**: the Windows fault |
| `windows-02-ipconfig-fault.txt` | no adapter, address, gateway or DNS was visible during the fault |
| `windows-03-ping-gateway-fault.txt` | `General failure`: nothing could leave the Windows machine |
| `windows-05/06/07-*-after-enable.txt` | after `admin=enabled`: gateway, 8.8.8.8 and google.com answer (proves the cause) |
| `windows-08-ipconfig-after-enable.txt` | address, gateway and DNS are the Lab 2 settings; only the adapter state had been changed |
| `windows-r1…r4-*-after-reboot.txt` | after restart: adapter Enabled/Connected; gateway, 8.8.8.8 and google.com answer |
| `linux-01-ip-link-fault.txt` | `enp0s3 … state DOWN`, no `UP` flag: the Linux fault |
| `linux-02-ip-addr-fault.txt`, `linux-03-ip-route-fault-EMPTY.txt` | no address and an empty routing table (the route file is empty on purpose: that *is* the output) |
| `linux-05-netplan-fault.txt` | the netplan file containing `activation-mode: off`: the root cause |
| `linux-06-ip-addr-after-manual-up.txt` | `ip link set up` didn't help, the link is still DOWN (the dead end) |
| `linux-07-netplan-fixed.txt` | the netplan file after removing the line |
| `linux-08…11-*-after-apply.txt` | after `netplan apply`: UP, 10.0.2.5/24, default route, 8.8.8.8 and google.com answer |
| `linux-r1…r5-*-after-reboot.txt` | after restart: same address and route; gateway, 8.8.8.8 and google.com answer |

Gaps: the `ping` errors in Linux rows 5 and 10 went to stderr and weren't captured by `tee`, so they're only in the transcript, copied from the screen.

## 5. What I would do differently

- **On Linux, the temporary fix cost time.** I tried `sudo ip link set enp0s3 up` because that's the textbook fix for a link that's down. But I had already read `activation-mode: off` one command earlier, and that setting means "networkd keeps this link down". Next time, once the config file explains the state, I'd fix the config first and treat the manual command only as a check.
- **I worked over SSH out of habit.** I only switched to the console after SSH timed out. When the complaint is "no network", SSH into the machine is the one thing that can't work. Next time I'd go straight to the console.
- **Check what changed, not only what's broken.** `ls -l /etc/netplan/` with its timestamp pointed straight at the cause. On both machines I'd now look early for anything modified since the known good time: `find /etc -newer <file>` on Linux, and on Windows the System event log for the adapter being disabled (`wevtutil qe System /q:"*[System[Provider[@Name='Microsoft-Windows-NDIS']]]" /c:5 /f:text /rd:true`). That answers "who or what did this" as well as "what is wrong".
- **Save stderr too.** I used `| tee file`, which drops error messages like *Network is unreachable*. Next time: `cmd 2>&1 | tee file`, so the evidence has the failure lines as well.
- **Check the layers above even after the first hit.** Here the cause was the bottom layer on both machines, but I only confirmed DNS and the hosts file indirectly (google.com resolved to a Google address). On a real ticket I'd also print `C:\Windows\System32\drivers\etc\hosts`, `/etc/hosts` and the firewall status after the fix, to show nothing else was changed.
