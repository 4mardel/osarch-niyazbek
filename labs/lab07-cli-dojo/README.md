# Lab 7 — CLI dojo

Pair: Damir Niyazbek + TODO-partner · Machine: lab02-windows (Windows 11 Enterprise evaluation guest, Command Prompt) · Date: 6 December 2026
Started: 15:44 · Finished: 15:57

Done at home (missed-class rule): Command Prompt only, normal window for everything except 18 and 20, which ran in
a second Command Prompt opened with "Run as administrator". Times are what `time /t` printed right after each
command worked (the guest clock shows 12-hour time; converted to 24-hour here).

| # | Challenge | Command | Time |
|---|-----------|---------|------|
| 1 | Print the current folder | `cd` | 15:44 |
| 2 | Create `C:\dojo\a\b\c` with one command | `mkdir C:\dojo\a\b\c` | 15:44 |
| 3 | Today's date into `info.txt` | `date /t > C:\dojo\info.txt` | 15:44 |
| 4 | Append computer name, print the file | `hostname >> C:\dojo\info.txt` then `type C:\dojo\info.txt` | 15:44 |
| 5 | Home folder and computer name from variables | `echo %USERPROFILE% %COMPUTERNAME%` | 15:44 |
| 6 | `net*.exe` in System32 | `dir /b C:\Windows\System32\net*.exe` | 15:45 |
| 7 | Count `.dll` files in System32 | `dir /b C:\Windows\System32\*.dll \| find /c /v ""` → 3441 | 15:45 |
| 8 | Only IPv4 and default gateway lines | `ipconfig \| findstr "IPv4 Gateway"` → 10.0.2.50, gateway 10.0.2.1 | 15:45 |
| 9 | MAC address | `getmac /v` → 08-00-27-B3-FC-59 | 15:45 |
| 10 | Ping the gateway exactly twice | `ping -n 2 10.0.2.1` → Sent = 2, Received = 2 | 15:45 |
| 11 | IP of ubuntu.com and the DNS server that answered | `nslookup ubuntu.com` → 185.125.190.20/.21/.29, server dns.google 8.8.8.8 | 15:45 |
| 12 | Route to 8.8.8.8 without name lookups | `tracert -d 8.8.8.8` | 15:46 |
| 13 | PID listening on port 135 | `netstat -ano \| findstr :135` → PID 1080 | 15:46 |
| 14 | PID → program name | `tasklist /fi "PID eq 1080"` → svchost.exe | 15:47 |
| 15 | Start Notepad, end it from the CLI | `start notepad` then `taskkill /im notepad.exe` | 15:47 |
| 16 | Every svchost.exe with its services | `tasklist /svc /fi "imagename eq svchost.exe"` | 15:47 |
| 17 | Files in `C:\Windows\Logs` changed in the last 7 days | `forfiles /p C:\Windows\Logs /s /d +11/29/2026 /c "cmd /c echo @fdate @path"` | 15:47 |
| 18 | Last boot time, one line (Admin) | `systeminfo \| find "System Boot Time"` → 12/6/2026, 3:43:05 PM | 15:54 |
| 19 | Mirror `C:\dojo` → `C:\dojo-copy`, skip `*.txt`, log | `robocopy C:\dojo C:\dojo-copy /mir /xf *.txt /log:%USERPROFILE%\dojo-robocopy.log` | 15:48 |
| 20 | Check protected system files, no repair (Admin) | `sfc /verifyonly` → "did not find any integrity violations" | 15:57 |

**20 — what the result means:** `sfc /verifyonly` ran to "Verification 100% complete." and printed "Windows Resource Protection did not find any integrity violations." Every protected system file matches the copy Windows keeps of it, so nothing has been damaged or replaced. `/verifyonly` only checks; if it had found violations, `sfc /scannow` would be the repair, with details in `C:\Windows\Logs\CBS\CBS.log`.

## Read the help

- **17: `forfiles /?`** — the switch that selects by date is `/D`: "Selects files with a last modified date greater
  than or equal to (+), or less than or equal to (-), the specified date using the "MM/dd/yyyy" format". So
  `/D -7` would list files *older* than 7 days, and `/D +7` means today *plus* 7 days. "Changed in the last 7 days"
  is `+` with the date 7 days ago, in the format the help page shows on this guest (en-US, `MM/dd/yyyy`):
  `/d +11/29/2026`. The same page gave `/P` (start folder), `/S` (go into subfolders) and `/C` with `@fdate @path`.
- **19: `robocopy /?`** — three switches: `/MIR` "MIRror a directory tree (equivalent to /E plus /PURGE)",
  `/XF file [file]...` "eXclude Files matching given names/paths/wildcards" (here `*.txt`), and `/LOG:file`
  "output status to LOG file (overwrite existing log)".

## Five hardest

[evidence/output-for-five-hardest.txt](evidence/output-for-five-hardest.txt) — output of challenges 7, 13, 16, 17
and 19, made with `>>` in the Command Prompt on the guest, one `echo === N: … ===` header line before each
(for 19 the robocopy log was appended with `type … >> …`). 149 lines, 9,882 bytes, the same size on the guest
and in the repo.

## What did not work the first time

- **19: "Access is denied" / "ERROR : Invalid Parameter #6 : "/log:C:\dojo-robocopy.log"".** I first put the log in
  `C:\` (outside `C:\dojo`, so robocopy would not copy its own log). A normal user cannot create files in the root of
  `C:`, so robocopy rejected the `/log:` parameter and copied nothing. Fix: log into my home folder,
  `/log:%USERPROFILE%\dojo-robocopy.log`. `dir /s /b C:\dojo-copy` then showed `a\b\c` and `evidence`, no `.txt`.
- **15: `taskkill /im notepad.exe` only half worked.** `tasklist` showed two `Notepad.exe` processes (PID 6212 and
  10016). taskkill sent the close signal to 10016 and refused 6212: "This process can only be terminated forcefully
  (with /F option)". The new Notepad runs a second helper process; it ended by itself when the window closed —
  `tasklist /fi "imagename eq notepad.exe"` then said "No tasks are running", and `taskkill /f /im notepad.exe`
  had nothing left to kill.
- **17: the date format is the machine's.** In a dry run on my en-GB host the help page said `dd/MM/yyyy`; on the
  en-US guest it says `MM/dd/yyyy`, so the same command needs `+11/29/2026` there. `/d -7` (the first guess) lists
  old files, not new ones.
- **12: only one hop.** `tracert -d 8.8.8.8` showed a single line, `1  93 ms  92 ms  92 ms  8.8.8.8`. The guest is
  on a VirtualBox NAT network, and the NAT engine answers for the whole path, so the routers in between are hidden.
  On the host the same trace showed 8+ hops.
- **20 in the normal window:** `sfc` refuses with "You must be an administrator running a console session in order
  to use the sfc utility", so it has to run in the Administrator window.

## Evidence

- [evidence/output-for-five-hardest.txt](evidence/output-for-five-hardest.txt) — challenges 7, 13, 16, 17 and 19 run
  again with their output appended by `>>`, as text

## AI use

Claude Code (Opus 5.5) typed the commands into the guest's Command Prompt for me (through VirtualBox keyboard input),
read the output, explained each command, and drafted this README; I watched, accepted the Administrator (UAC) prompt
myself, and checked the results. The times are from that run.
