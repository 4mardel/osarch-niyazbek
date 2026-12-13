# Lab 8 — Bandit 0–12, and my first bash script

Pair: Damir Niyazbek · Date: 13 December 2026
Machine: Windows 11 host (SSH to the Bandit server) and the WSL Ubuntu guest on it (bash, `script`, the evidence runs).

Passwords were kept in a private file outside the repository (`~/bandit-private.txt` in my Windows home folder).
None of them appear in this README, the script, the evidence files or the commit messages.

## Levels

Every level started with `ssh banditN@bandit.labs.overthewire.org -p 2220` and `ls -la` in the home folder.

| Level | Command | Reasoning (one sentence) |
|-------|---------|--------------------------|
| 0 → 1 | `cat readme` | The goal says the password is in a file called `readme` in the home folder, and `ls -la` showed it there, readable by group bandit0. |
| 1 → 2 | `cat ./-` | The file is literally named `-`, which `cat` treats as "read standard input", so giving it as a path with `./` makes it an ordinary file name. |
| 2 → 3 | `cat -- "--spaces in this filename--"` | The name has spaces (so it needs quotes) and starts with `--` (so `cat` parses it as an option); `--` ends the option list so everything after it is a file name. |
| 3 → 4 | `ls -la inhere` then `cat inhere/...Hiding-From-You` | The goal says the file is hidden in `inhere`, and a name starting with `.` only shows with `ls -a`. |
| 4 → 5 | `file inhere/*` then `cat inhere/-file07` | The goal says the password is in the only human-readable file, and `file` showed `-file07` as the only one that is "ASCII text" (the rest are "data"); the `inhere/` path keeps the leading dash from looking like an option. |
| 5 → 6 | `find inhere -type f -size 1033c ! -executable` | The goal gave three properties (human-readable, exactly 1033 bytes, not executable), and `find` can test size in bytes (`c`) and the executable bit at once, which left one file, `maybehere07/.file2`. |
| 6 → 7 | `find / -user bandit7 -group bandit6 -size 33c 2>/dev/null` | The file is "somewhere on the server" with a known owner, group and size, so I searched from `/` and threw the many "Permission denied" lines away with `2>/dev/null`; it found `/var/lib/dpkg/info/bandit7.password`. |
| 7 → 8 | `grep millionth data.txt` | The password is "next to the word millionth" in a 98,567-line file, so `grep` for that word prints the one line with the password beside it. |
| 8 → 9 | `sort data.txt \| uniq -u` | The password is the only line that occurs once, and `uniq` only compares neighbouring lines, so the file must be sorted first; `-u` keeps the lines that are not repeated. |
| 9 → 10 | `strings data.txt \| grep -E '^={2,}'` | `file` said the file is binary data, and the goal says the password is human-readable and preceded by several `=` signs, so `strings` pulls out the readable runs and `grep` keeps those that start with `==`. |
| 10 → 11 | `base64 -d data.txt` | The goal says the file holds base64-encoded data, so decoding it gives back the plain sentence with the password. |
| 11 → 12 | `tr 'A-Za-z' 'N-ZA-Mn-za-m' < data.txt` | Every letter was rotated by 13 positions (ROT13), so `tr` maps each letter to the one 13 places on, which undoes it because 13 + 13 = 26. |
| 12 → 13 | `cd "$(mktemp -d)"`, `cp ~/data.txt .`, `xxd -r data.txt > f`, then `file f` and gzip/bzip2/tar by turn | The file is a hexdump of a file compressed many times, so `xxd -r` turns the dump back into bytes and `file` after every step told me which tool to use next: gzip → bzip2 → gzip → tar → tar → bzip2 → tar → gzip → ASCII text (8 layers). |

Level 12 detail: `gzip -d` and `bzip2 -d` refuse a file without the right extension, so each layer was renamed first
(`mv f f.gz; gzip -d f.gz`, `mv f f.bz2; bzip2 -d f.bz2`), and for tar `tar -tf f` showed the name inside before
`tar -xf f`. The home folder is not writable, which is why the work happened in a `mktemp -d` folder.

The password from 12 → 13 was checked by logging in as `bandit13` (`whoami` printed `bandit13`).

## The script

[scripts/bandit.sh](scripts/bandit.sh) connects to one Bandit level: `./scripts/bandit.sh 5` runs
`ssh bandit5@bandit.labs.overthewire.org -p 2220`, and SSH then asks for the password itself. It replaces the one
command I typed at every level, where only the number in the user name changed.

```bash
chmod +x scripts/bandit.sh
./scripts/bandit.sh 5        # connects as bandit5
./scripts/bandit.sh          # refuses, exit 1
./scripts/bandit.sh abc      # refuses, exit 2
./scripts/bandit.sh 13       # refuses, exit 3
```

The checks, in order:

1. **Exactly one argument** (`[[ $# -ne 1 ]]`). With none there is no level to build a user name from; with two
   (`5 6`) it is unclear which one was meant. Usage message to standard error, exit 1.
2. **The argument is a number** (`[[ ! "$level" =~ ^[0-9]+$ ]]` — only digits, at least one). Otherwise
   `bandit$level` would become a user like `banditabc` and SSH would just fail at the login. Message to standard
   error, exit 2.
3. **The number is in the range I played, 0–12** (`(( 10#$level > max_level ))`). `10#` makes bash read the number in
   base 10, so `08` means eight instead of failing as a bad octal number. Exit 3.

Each refusal goes to standard error with `>&2` and a non-zero exit code, because a refusal is an error and a calling
script should be able to see that it failed. Every variable is quoted (`"$user"`, `"$port"`), so ShellCheck has
nothing to report. The script ends with `exec ssh …`, so the SSH session replaces the script and its exit code becomes
the script's exit code. There is no password in the script.

## What did not work the first time

- **Level 2: `cat "--spaces in this filename--"`** — quoting fixed the spaces but not the dashes. The server's `cat`
  answered `error: unexpected argument '--spaces in this filename--' found` and suggested
  `use '-- --spaces in this filename--'`. The quotes only stop the shell from splitting the name into four words;
  `cat` still receives one argument that starts with `--` and reads it as a long option. `--` tells the program "no
  more options after this", and `cat -- "--spaces in this filename--"` worked. (`cat ./"--spaces in this filename--"`
  works for the same reason as level 1.)
- **Evidence: every refusal first showed `exit code: 0`.** I ran the Step 6 block from Windows as
  `wsl -- bash -c '… ./scripts/bandit.sh; echo "exit code: $?" …'`. The messages were right but every exit code was
  0, even though the script runs `exit 1`. `wsl` hands the command line to the guest's login shell first, which
  expanded `$?` (the exit code of its own last command, 0) before my `bash -c` ever ran. Putting the same block in a
  script file and running `wsl -- bash file.sh` gave the real codes 1, 2, 1 and 3. So `$?` is only meaningful in the
  shell that ran the command, and an evidence file is worth reading before it is committed.

## Evidence

- [evidence/script-run-level-5.txt](evidence/script-run-level-5.txt) — `script -q -c "./scripts/bandit.sh 5" …` on
  the Ubuntu guest: the script prints "Connecting as bandit5 …", the server banner, then `whoami` → `bandit5`, `exit`,
  and `COMMAND_EXIT_CODE="0"`. Raw `script` output, so it includes the terminal's colour and title escape codes. The
  password typed at the prompt is not echoed and is not in the file (checked with `grep -F -f` against my private
  password list: no match).
- [evidence/script-run-no-argument.txt](evidence/script-run-no-argument.txt) — the refusals with their exit codes:
  no argument (1), `abc` (2), two arguments `5 6` (1), `13` out of range (3).
- [evidence/shellcheck-clean.txt](evidence/shellcheck-clean.txt) — ShellCheck 0.11.0 on `scripts/bandit.sh`: no
  findings, exit code 0.
