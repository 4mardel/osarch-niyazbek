# Lab 7 — CLI dojo

Pair: Damir Niyazbek + TODO-partner · Machine: win-test (Windows 11 guest, Command Prompt) · Date: TODO
Started: TODO · Finished: TODO

> **TODO before submitting** (delete this box when done): run every command below in the Command Prompt on
> `win-test` (normal window, Administrator window for 18 and 20), write the `time /t` result into the Time column
> straight after each one works, fix the command in the table if you had to change it, fill in the pair line,
> and copy `C:\dojo\evidence\output-for-five-hardest.txt` into `evidence/`.
> The commands were checked in a dry run in `cmd.exe` on the host (Windows 11, en-GB) on 6 December 2026.

| # | Challenge | Command | Time |
|---|-----------|---------|------|
| 1 | Print the current folder | `cd` | TODO |
| 2 | Create `C:\dojo\a\b\c` with one command | `mkdir C:\dojo\a\b\c` | TODO |
| 3 | Today's date into `info.txt` | `date /t > C:\dojo\info.txt` | TODO |
| 4 | Append computer name, print the file | `hostname >> C:\dojo\info.txt` then `type C:\dojo\info.txt` | TODO |
| 5 | Home folder and computer name from variables | `echo %USERPROFILE% %COMPUTERNAME%` | TODO |
| 6 | `net*.exe` in System32 | `dir /b C:\Windows\System32\net*.exe` | TODO |
| 7 | Count `.dll` files in System32 | `dir /b C:\Windows\System32\*.dll \| find /c /v ""` | TODO |
| 8 | Only IPv4 and default gateway lines | `ipconfig \| findstr "IPv4 Gateway"` | TODO |
| 9 | MAC address | `getmac /v` | TODO |
| 10 | Ping the gateway exactly twice | `ping -n 2 <gateway from 8>` | TODO |
| 11 | IP of ubuntu.com and the DNS server that answered | `nslookup ubuntu.com` | TODO |
| 12 | Route to 8.8.8.8 without name lookups | `tracert -d 8.8.8.8` | TODO |
| 13 | PID listening on port 135 | `netstat -ano \| findstr :135` | TODO |
| 14 | PID → program name | `tasklist /fi "PID eq <PID from 13>"` | TODO |
| 15 | Start Notepad, end it from the CLI | `start notepad` then `taskkill /im notepad.exe` | TODO |
| 16 | Every svchost.exe with its services | `tasklist /svc /fi "imagename eq svchost.exe"` | TODO |
| 17 | Files in `C:\Windows\Logs` changed in the last 7 days | `forfiles /p C:\Windows\Logs /s /d +<date 7 days ago> /c "cmd /c echo @fdate @path"` | TODO |
| 18 | Last boot time, one line (Admin) | `systeminfo \| find "System Boot Time"` | TODO |
| 19 | Mirror `C:\dojo` → `C:\dojo-copy`, skip `*.txt`, log | `robocopy C:\dojo C:\dojo-copy /mir /xf *.txt /log:C:\dojo-robocopy.log` | TODO |
| 20 | Check protected system files, no repair (Admin) | `sfc /verifyonly` | TODO |

Result of 20 and what it means: TODO — copy the last line `sfc` printed. "Windows Resource Protection did not
find any integrity violations" = every protected system file matches its stored copy, nothing was changed.
"…found integrity violations" = at least one protected file is damaged or replaced; `/verifyonly` only reports it,
the repair would be `sfc /scannow` (details in `C:\Windows\Logs\CBS\CBS.log`).

## Read the help

- **17: `forfiles /?`** — the switch that selects by date is `/D`. `/D -7` looked right but is wrong:
  the help says `-` means "less than or equal to the current date minus dd days", so `/D -7` lists files *older*
  than 7 days. "Changed in the last 7 days" needs `+` with a date: `/D +dd/MM/yyyy` ("greater than or equal to the
  specified date"), and the date is today minus 7. `/D +7` does not work either — that is today *plus* 7 days.
  The help also gave `/P` (where to start), `/S` (go into subfolders, like `dir /s`) and `/C` with `@fdate @path`
  (what to print for each file). The date format is the one the help page shows on that machine
  (`dd/MM/yyyy` on an en-GB system, `MM/dd/yyyy` on en-US).
- **19: `robocopy /?`** — three switches: `/MIR` "MIRror a directory tree (equivalent to /E plus /PURGE)",
  `/XF file [file]...` "eXclude Files matching given names/paths/wildcards" (here `*.txt`), and `/LOG:file`
  "output status to LOG file (overwrite existing log)".

## Five hardest

[evidence/output-for-five-hardest.txt](evidence/output-for-five-hardest.txt) — output of challenges TODO
(made with `>>` in the Command Prompt on win-test, one `echo === N: … ===` header line before each).

## What did not work the first time

- **17: `forfiles /d -7` gave old files.** In the dry run it printed files dated 28/03/2026 and 29/11/2026, not
  this week. Reading `/D` in `forfiles /?` showed `-` means "older than", so I switched to `/d +<date>`.
- **19: the log file was copied too.** With `/log:C:\dojo\robocopy.log` the log sits inside the source folder,
  and robocopy copied the half-written log into `dojo-copy` (it is `.log`, so `/xf *.txt` did not skip it). Fix:
  write the log outside the folder being mirrored (`/log:C:\dojo-robocopy.log`).
- **20 without Administrator:** `sfc` refused: "You must be an administrator running a console session in order to
  use the sfc utility." It has to run in the "Run as administrator" window.
- TODO — add what went wrong for you on win-test (at least one thing: what you saw, what it was, what you did).

## Evidence

- [evidence/output-for-five-hardest.txt](evidence/output-for-five-hardest.txt) — the five hardest challenges run
  again with output appended by `>>`, as text

## AI use

Claude Code (Opus 5.5): read the step-by-step guide with me, dry-ran the commands in `cmd.exe` on the host,
explained each command and how to read its output, and drafted this README. Done by me on win-test: TODO
(the timed run, the Time column, the evidence file, the pair work).
