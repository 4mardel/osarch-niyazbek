# Lab 9 — The help-system scavenger hunt

Machine: lab02-windows (Windows 11 Enterprise evaluation guest, build 26300), PowerShell 7.7.1 and cmd.exe
Date: 27–28 December 2026

Q3–Q15, the CMD part and the write-up were done with Claude Code, see "Use of AI assistants" in the [main README](../../README.md).

## The fifteen questions

### Q1 — stop a service

**Answer:** 'Stop-Service' Stops one or more running services. '-Force' Forces the cmdlet to stop a service even if that service has dependent services.

**Path:** `Get-Command *service*` → `Get-Help Stop-Service -Parameter Force` → `Get-Help Stop-Service -Full`

**Note (optional):**

### Q2 — list a folder and every subfolder

**Answer:** Get-ChildItem -Recurse

**Path:** `Get-Command *service*` → `Get-Command -Verb Stop` → `Get-Command -Verb List` → `Get-Command -Verb Show` → `Get-Command -Noun Process` → `Get-Help` → `Get-Help List -Full` → `Get-Help Get-ChildItem -Full`

**Note (optional):** A step is missing before the last one. `Get-Help List -Full` does not show `Get-ChildItem`, and I don't remember how I found the name.

### Q3 — show hidden files

**Answer:** `Get-ChildItem -Force`. There is more than one way: `-Force` shows hidden items together with the normal ones, `-Hidden` shows only the hidden ones, and `-Attributes Hidden` (or `-Attributes H`) does the same as `-Hidden`.

**Path:** `Get-Help Get-ChildItem -Parameter *hidden*` → `Get-Help Get-ChildItem -Examples | Select-String hidden` (no output) → `Get-Help Get-ChildItem -Parameter Force` → `Get-Help Get-ChildItem -Parameter Attributes`

**Note (optional):** Checked on `C:\` of the guest: plain `Get-ChildItem C:\` lists 10 items, `-Force` lists 19, and `-Hidden` and `-Attributes Hidden` list the 9 hidden ones, such as `ProgramData` and `pagefile.sys`.

### Q4 — the 20 newest System log events

**Answer:** `Get-WinEvent -LogName System -MaxEvents 20`. No sorting is needed, because events come back newest first by default.

**Path:** `Get-Help Get-WinEvent -Examples | Select-String newest` (no output) → `Get-Help Get-WinEvent -Parameter Newest` (error) → `Get-Help Get-WinEvent` → `Get-Help Get-WinEvent -Parameter MaxEvents` → `Get-Help Get-WinEvent -Parameter LogName` → `Get-Help Get-WinEvent -Parameter Oldest`

**Note (optional):** `-Newest` was a guess and does not exist: "No parameter matches criteria Newest." The syntax block showed `-MaxEvents`. The order is stated under `-Oldest`: "By default, events are returned in newest-first order."

### Q5 — wildcards in `Get-Process -Name`

**Answer:** Yes. The line that says so is `Accept wildcard characters?  true`. The description above it also says you can "use wildcard characters". So `Get-Process svc*` works.

**Path:** `Get-Help Get-Process -Parameter Name`

**Note (optional):** One step, because the question already names the cmdlet and the parameter.

### Q6 — what `gci` is, and its other aliases

**Answer:** `gci` is an alias of `Get-ChildItem`. The other aliases on this machine are `dir` and `ls`.

**Path:** `Get-Alias gci` → `Get-Help Get-Alias -Examples` → `Get-Alias -Definition Get-ChildItem`

**Note (optional):** `Get-Alias gci` only goes from the short name to the command. Example 3 in the help showed `-Definition`, which goes the other way.

### Q7 — every cmdlet with the noun `Item`

**Answer:** 9: `Clear-Item`, `Copy-Item`, `Get-Item`, `Invoke-Item`, `Move-Item`, `New-Item`, `Remove-Item`, `Rename-Item`, `Set-Item`.

**Path:** `Get-Command -Noun Item` → `(Get-Command -Noun Item).Count`

**Note (optional):** `-Noun Item` matches the exact noun, so `Get-ChildItem` (noun `ChildItem`) is not in the list.

### Q8 — `Create` or `New`, and the approved verbs

**Answer:** `New`, so the command would be `New-…User`. `Get-Verb` shows the list of approved verbs. `New` is in it, described as "Creates a resource"; `Create` is not.

**Path:** `Get-Command *verb*` → `Get-Help Get-Verb -Examples` → `Get-Verb -Verb Create` (no output) → `Get-Verb -Verb New`

**Note (optional):** An unapproved verb gives no error, just an empty result.

### Q9 — memory properties of a process object

**Answer:** `WorkingSet64` (alias `WS`: the pages of memory the process used recently), `PagedMemorySize64` (alias `PM`: pageable memory) and `NonpagedSystemMemorySize64` (alias `NPM`: non-paged memory). There are also `PrivateMemorySize64`, `VirtualMemorySize64` (alias `VM`) and the `Peak…` versions, such as `PeakWorkingSet64`.

**Path:** `Get-Process | Get-Member *memory*` → `Get-Process | Get-Member -MemberType Properties` → `Get-Help Get-Process -Full`

**Note (optional):** Searching for `*memory*` found 14 properties but missed the working set, because its name does not contain "memory". The full property list showed it, along with the aliases. The meaning of WS, PM and NPM is in the NOTES of `Get-Help Get-Process -Full`.

### Q10 — the type `Get-Service` returns

**Answer:** `System.ServiceProcess.ServiceController`

**Path:** `Get-Service | Get-Member` → `Get-Help Get-Service -Full` (OUTPUTS section) → `(Get-Service)[0].GetType().FullName`

**Note (optional):** `Get-Member` prints a different name at the top, `System.Service.ServiceController#StartupType`. That is a label PowerShell adds to the object, not a real type: `[System.Service.ServiceController]` gives "Unable to find type". The OUTPUTS section and `GetType()` agree on the real one.

### Q11 — comparison operators and case-sensitive equality

**Answer:** `about_Comparison_Operators`. The operator is `-ceq`.

**Path:** `Get-Help about_*comparison*`

**Note (optional):** Only one topic matches the wildcard, so Get-Help opens it directly. The rule is under "Common features": string comparisons ignore case unless you put a `c` after the dash. Checked: `'Admin' -ceq 'admin'` is `False`, `'Admin' -eq 'admin'` is `True`.

### Q12 — test TCP port 443

**Answer:** `Test-Connection -TargetName example.com -TcpPort 443`. It returned `True`.

**Path:** `Get-Command *port*` (dead end) → `Get-Command -Verb Test` → `Get-Help Test-NetConnection -Examples` (no help installed) → `Get-Help Test-NetConnection -Parameter Port` → `Get-Help Test-Connection -Parameter *port*` → `Get-Help Test-Connection`

**Note (optional):** `*port*` mostly finds `Export-…`, `Import-…` and `…Support…`. `Test-NetConnection` also has a `-Port` parameter, but this machine has only partial help for it, with no description, so the answer uses the cmdlet whose help explains the parameter.

### Q13 — what `-WhatIf` does

**Answer:** It shows a message saying what the command would do, and the command is not run. The topic is `about_CommonParameters`.

**Path:** `Get-Help about_*whatif*` (no output) → `Get-Help Stop-Service -Parameter WhatIf` → `Get-Help WhatIf` → `Get-Help about_*param*` → `Get-Help about_CommonParameters`

**Note (optional):** A wildcard only searches topic names, and no topic has "whatif" in its name. `Get-Help WhatIf` without a wildcard searches the text too, and its results include `about_CommonParameters`. In that topic `-WhatIf` is not in the first list of common parameters; it is further down, under "Risk management parameters", together with `-Confirm`.

### Q14 — write a CSV file without overwriting

**Answer:** `Export-Csv`, with `-NoClobber`.

**Path:** `Get-Command *csv*` → `Get-Help Export-Csv` → `Get-Help Export-Csv -Parameter NoClobber` → `Get-Help Export-Csv -Parameter Force`

**Note (optional):** Without it, `Export-Csv` overwrites the file "without warning". `-Force` is a different thing: it lets the cmdlet overwrite read-only files.

### Q15 — the execution policy

**Answer:** `RemoteSigned` on the guest. `Get-ExecutionPolicy -List` shows it is set at `LocalMachine` and every other scope is `Undefined`. `Set-ExecutionPolicy` changes it, and `-Scope CurrentUser` changes it only for my user.

**Path:** `Get-Command *policy*` → `Get-ExecutionPolicy` → `Get-ExecutionPolicy -List` → `Get-Help Set-ExecutionPolicy -Parameter Scope` → `Get-Help Set-ExecutionPolicy -Examples`

**Note (optional):** The default scope is `LocalMachine`, so without `-Scope` the change is for every user of the computer.

## Three of them in CMD

### CMD 1 — Q1, stop a service

**Command that answers it:** `sc stop <service>` or `net stop <service>`

**Help I read to find it:** `help` → `help sc` → `sc stop /?` (error, not help) → `sc stop` → `help net` (refused, it says to try `net /?`) → `net /?` → `net help stop`

**What I could not find:** An equivalent of `-Force`. The `sc stop` usage only offers a reason code and a comment. `net help stop` says "Stopping one service can stop others", but shows no switch for it. `help` also never mentions `net`: it lists `SC` and not `NET`.

### CMD 2 — Q2, list a folder and every subfolder

**Command that answers it:** `dir /s`

**Help I read to find it:** `help` → `dir /?`

**What I could not find:** Nothing missing here. `/S` is described on the same page: "Displays files in specified directory and all subdirectories."

### CMD 3 — Q3, show hidden files

**Command that answers it:** `dir /a` shows everything including hidden files, `dir /ah` shows only the hidden ones.

**Help I read to find it:** `help dir` (the same text as `dir /?`), then `dir /b C:\`, `dir /b /a C:\` and `dir /b /ah C:\` to see the difference

**What I could not find:** The help never says that `dir` leaves hidden files out by default, or what `/a` does with no letter after it. It only says "Displays files with specified attributes". Running it showed that: `ProgramData` and `pagefile.sys` are missing from `dir /b C:\`, present in `dir /b /a C:\`, and `dir /b /ah C:\` lists only the 9 hidden items.

## Which help system was harder, and why

CMD was harder, because each tool has its own way of asking for help and the wrong one is not always harmless. `dir /?` prints help, but `sc stop /?` does not: `sc` took `/?` as the name of a service and answered "[SC] OpenService FAILED 123". The usage text only appeared after typing `sc stop` with nothing after it. For the same question `net` needed a third form, `net help stop`, and `help` does not list `net` at all, so you have to know it exists already. In PowerShell `Get-Help <name> -Parameter <name>` had the same form for every cmdlet, and for Q1 it says in one sentence what `-Force` does with dependent services, which I could not find anywhere in the CMD help. PowerShell was harder in one place: finding the right name. `Get-Command *port*` for Q12 returned mostly `Export-` and `Import-` commands, and `about_*whatif*` for Q13 returned nothing, with no hint that the text is in `about_CommonParameters`. The difference is that PowerShell has commands for searching by name, verb and noun, while in CMD the only search is reading the `help` list from top to bottom.

## What did not work the first time

- **`Get-Help … -Examples | Select-String newest` printed nothing (Q3 and Q4).** It looked as if the examples never mention the word. They do. `Get-Help` returns an object (`System.Management.Automation.PSCustomObject`), not lines of text, so `Select-String` had no lines to search. Turning it into text first works: `Get-Help Get-WinEvent -Examples | Out-String -Stream | Select-String newest` finds five lines, one of them "displays the 100 newest events".
- **`sc stop /?` failed with error 123 (CMD 1).** "The filename, directory name, or volume label syntax is incorrect" sounds like a wrong path, but `sc` was trying to open a service called `/?`. `sc stop` with no service name prints the usage.

## Evidence

- [evidence/help-session.txt](evidence/help-session.txt) — the start of the PowerShell 7.7.1 transcript on the Windows guest (LAB02-WINDOWS), 27 December. It holds only the header and one `dir`, not the help commands.
- [evidence/help-session-q3-q15.txt](evidence/help-session-q3-q15.txt) — every command in the paths of Q3–Q15 with its full output, dead ends included. It is a replay made with a script on the same guest, 28 December, put in question order. It is not a live transcript.
- [evidence/cmd-equivalents.txt](evidence/cmd-equivalents.txt) — the CMD help for Q1, Q2 and Q3 on the guest, written by `cmd.exe` with `>>`, including the `sc stop /?` error and the three `dir /b` runs.
