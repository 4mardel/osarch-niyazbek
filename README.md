# Operating System Architecture — build log

**Student:** Damir Niyazbek
**Group:** CYB6-26
**Host machine:** ASUS TUF Gaming F15
**Hypervisor:**
**Guest operating systems:** Ubuntu and Windows

## Labs

| # | Topic | Folder | Status |
|---|-------|--------|--------|
| 0 | Inventory your own machine | [labs/lab00-inventory](labs/lab00-inventory) | |
| 1 | Your first virtual machine | [labs/lab01-first-vm](labs/lab01-first-vm) | |
| 2 | A Windows guest, and a network | [labs/lab02-windows-vm](labs/lab02-windows-vm) | |
| 3 | Teardown | [labs/lab03-teardown](labs/lab03-teardown) | |
| 4 | Partition, mirror, fail, recover | [labs/lab04-storage](labs/lab04-storage) | |
| 5 | Encoding forensics | [labs/lab05-encoding](labs/lab05-encoding) | |
| 6 | Live processes and memory pressure | [labs/lab06-processes](labs/lab06-processes) | |
| 7 | CLI dojo | [labs/lab07-cli-dojo](labs/lab07-cli-dojo) | |
| 8 | Bandit and your first bash script | [labs/lab08-bandit](labs/lab08-bandit) | |
| 9 | Help-system scavenger hunt | [labs/lab09-powershell-help](labs/lab09-powershell-help) | |
| 10 | The fleet report | [labs/lab10-pipeline](labs/lab10-pipeline) | |
| 11 | One tool, two shells | [labs/lab11-two-shells](labs/lab11-two-shells) | |
| 12 | Onboarding, twice | [labs/lab12-identity](labs/lab12-identity) | |

## Tickets

| # | Title | Folder | Submitted |
|---|-------|--------|-----------|
| 1 | VM build document | [tickets/ticket1-vm-build-doc](tickets/ticket1-vm-build-doc) | |
| 2 | Office hardware specification | [tickets/ticket2-office-spec](tickets/ticket2-office-spec) | |
| 3 | Network fault diagnosis | [tickets/ticket3-network-fault](tickets/ticket3-network-fault) | |
| 4 | HR staff report script | [tickets/ticket4-hr-csv](tickets/ticket4-hr-csv) | |
| 5 | Onboarding and offboarding | [tickets/ticket5-onboarding](tickets/ticket5-onboarding) | |

## Tool of the Week

Week 6 — `tldr` : [tools/tldr.md](tools/)

## Use of AI assistants

| Assignment | Tool | What for |
|------------|------|----------|
| Lab 5 | Claude Code (Opus 5.5) | Ran the file/xxd/iconv diagnosis with me, wrote scripts/fix.sh and the README draft, handled the git commit/push. I provided the file, did the first look in Excel/terminal/LibreOffice, took all screenshots, verified the fixed file in Excel, Calc and the terminal, and reviewed the write-up. |
| Ticket 3 | Claude Code (Opus 5.5) | Typed the diagnostic and fix commands into both VM consoles (Windows CMD and Ubuntu bash) through computer use, saved and copied the raw output into evidence/, and drafted both transcripts, the README and explanation.md. I typed every password and sudo prompt myself and approved each step. We (both partners) have to be able to explain every transcript row at the defence. |
| Lab 8 | Claude Code (Opus 5.5) | Played Bandit 0–12 over SSH, wrote scripts/bandit.sh, made the three evidence files on the WSL Ubuntu guest and drafted the README. Passwords kept in a private file outside the repo. I have to re-play the levels myself and be able to explain each command and the script at the defence. |

> Declaring this costs nothing. Not declaring it, when it comes up at the
> defence, costs the assignment.
