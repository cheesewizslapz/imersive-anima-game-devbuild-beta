# R6 Evidence Map: Windows desktop integration, standard library only

Researcher R6 · checked 2026-10-11 · 12 of 12 fetches used, plus 2 searches (titles only) · report only, nothing run or installed.

## Question
With only Python 3.12's standard library (ctypes, subprocess) and built-in Windows tools, as a normal user, what is the most reliable way to build: a scheduled task created disabled with a time limit and low priority, a notice that does not steal focus, a single-instance lock, a tray icon and a safe kill switch? Where does each one need an outside package or admin rights?

## Bottom line + what I'd do
All five work with the standard library and no admin. Two are weaker than they look.
- **Task:** create it from an XML file, because `schtasks /create` has no "disabled" switch [1]. Priority 7 already gives below-normal CPU, low disk and low memory priority [2]. Correction to the brief: 9 is idle, not below normal [2].
- **Notice:** keep the Tk popup and add the Win32 "no-activate" style through ctypes [6]. Microsoft's documented route to real toasts registers an app identity (AUMID) under HKLM [4]. That is an install step and probably needs admin, so skip toasts for now.
- **Single instance:** a locked file via `msvcrt.locking` [9]. Microsoft suggests a file over a named mutex, because another program can claim the mutex name first [8].
- **Tray:** ctypes can do it, but it needs a hidden window and a message loop [7], which means a lot of fragile code. Later. A small no-activate Tk window is the cheap stand-in.
- **Kill switch:** keep the STOP file, and have STOP-SENTINEL.cmd also end and disable the task.
- **Open wall:** Microsoft's own pages disagree on whether a normal user can create tasks [1 vs 3]. One owner-approved test settles it.

## Evidence for (strongest first)
- (2) Task Priority 7 = BELOW_NORMAL class, IoPriorityLow, MEMORY_PRIORITY_LOW. 9-10 = IDLE, IoPriorityVeryLow. "The default value is 7." [2]
- (2) Non-admins "do not need to specify a password ... if you register the task to run under the security context of your account and you use the S4U or interactive logon type". Low-privilege processes can register LUA tasks (run without elevation) but not HIGHEST ones [3].
- (2) `/it` runs a task "only when the run as user ... is logged on". `/rl` defaults to LIMITED [1].
- (2) WS_EX_NOACTIVATE (0x08000000): the window "does not become the foreground window when the user clicks it" and is off the taskbar. WS_EX_TOOLWINDOW keeps it out of Alt+Tab [6]. Tk itself offers -topmost, -alpha and -toolwindow [5].
- (2) CreateMutexW reports ERROR_ALREADY_EXISTS for an existing name and releases its handle when the process ends. The "Local" prefix keeps the name inside this login session [8].
- (2) `msvcrt.locking` with LK_NBLCK raises OSError at once if the bytes are already locked [9].
- (2) PROCESS_MODE_BACKGROUND_BEGIN (0x00100000) lowers "resource scheduling priorities". Its Remarks warn that even an idle-CPU process "can easily interfere ... when it uses the disk and memory" [10]. Today `sentinel.py` sets only BELOW_NORMAL CPU.
- (2) Later: public ntfy.sh is usable "without signup and free of charge". The server is open source and can be self-hosted [12].

## Evidence against
- (2) Contradicts: the schtasks page says "Only Administrators can schedule tasks, regardless of the value of the /ru parameter" and "Schtasks always prompts for a password unless you provide one" [1]. This clashes with [3]. My read (4): [1] is an old leftover note. Not proven.
- (2) The toast route writes `HKEY_LOCAL_MACHINE\Software\Classes\AppUserModelId` plus a COM activator [4]. HKLM writes normally need admin, though the page does not say so.
- (2) S4U tasks need the "Logon as Batch" privilege [3]. `/np` runs "non-interactively", so it can't show popups [1].
- (2) On Windows "a deiconified window will also be raised and be given the focus" [5]. Today's `notify.py` has no guard against that.
- (2) On Windows 11 a tray banner is transient and "will not be displayed in the Notification Center" [7]. Easy to miss.
- (2) Named mutex: "a malicious user can create this mutex before you do" [8].
- (2) pystray's latest release is 0.19.5 from 2023-09-17, so about three years stale. It is LGPLv3 [11].
- (2) Public ntfy: "the topic name is your password". Messages are cached 12 h. Android delivery goes through Firebase [12].

## Fine print
- `/du` + `/k` stop the task only at the end of a repetition window, not on each run [1]. The per-run cap is the XML ExecutionTimeLimit plus Sentinel's own `max_seconds` 300.
- Run the full path to `pythonw.exe`, not `python.exe`. A console flashing up every 6 hours is itself focus stealing (4). Errors must go to the log.
- Background mode is for the current process only, fails if it is already on, and is inherited by new threads [10]. Call it in a try, like `lower_priority()`.
- Use `WinDLL("kernel32", use_last_error=True)` or the error-code check can read a stale value (4).
- A crash leaves the lock file on disk. Only the lock goes away.
- The PC is a laptop: the battery settings decide whether sweeps skip when it is unplugged. The defaults are believed to skip (not checked).

## Unknowns + how to find out
- **Normal user creating the task from XML with no password prompt:** one owner-approved run below, then `schtasks /query /v`.
- **XML element names, defaults and UTF-16 need:** read the Task Scheduler schema pages, then import and read back with `/query /xml`.
- **Toasts through PowerShell 5.1's WinRT bridge with PowerShell's AUMID:** community knowledge only (6). A hidden PowerShell started by Python can also look like malware to antivirus (4).
- **Windows 11 Do Not Disturb turning on in games and holding toasts [U2]:** not checked. Same for new tray icons being hidden in the overflow.
- **SW_SHOWNOACTIVATE and `GetParent(winfo_id())` to reach Tk's outer window:** not checked. Test on the PC.
- **A topmost Tk window over an exclusive-fullscreen game:** I don't know.
- **Tailscale needing an account [U1]:** not checked.
- **A normal user doing `/end` and `/change /disable` on their own task:** likely yes (4). Test it.

## How sure
Fairly sure on priorities, window styles and locks (official pages). Medium on creating the task without admin, because the official pages disagree. Low on any toast that needs no install.

## Recommendation for Mother Sentinel

| Item | Standard-library way now | Outside way later | Admin? |
|---|---|---|---|
| 6-hour sweep | Task XML: Enabled false, Priority 7, ExecutionTimeLimit PT10M, InteractiveToken, LeastPrivilege, IgnoreNew, pythonw | none | No per [3], test |
| Notice | Tk popup: withdrawn first, NOACTIVATE + TOOLWINDOW via ctypes, then show | Registered-AUMID toast | Toast: probably yes [4] |
| Single instance | `msvcrt` lock on `Sentinel-Data\sentinel.lock`, optional `Local\` mutex | none | No |
| Disk priority | Priority 7 + PROCESS_MODE_BACKGROUND_BEGIN | none | No |
| Tray/presence | No-activate Tk window; ctypes tray later (~200 lines, my estimate) | pystray | No |
| Kill switch | STOP file + `schtasks /End` + `/Change /DISABLE`; time limit as dead-man | none | No (test) |
| Phone | none | Self-hosted ntfy over LAN or Tailscale, text "N findings, check PC", never paths | Security review |

**Command shape: needs owner's yes to run** (PC window, normal user):
```
schtasks /Create /TN "MotherSentinel\Sweep" /XML "C:\LocalStudio\Sentinel-Data\sweep-task.xml"
schtasks /Query /TN "MotherSentinel\Sweep" /V /FO LIST
```
The query should show "Disabled" and "Interactive only". The owner turns it on with `schtasks /Change /TN "MotherSentinel\Sweep" /ENABLE`. To turn it off: `/DISABLE` + `schtasks /End` (the /change flags are from memory).
XML core (element names not checked): `<Settings><Enabled>false</Enabled><Priority>7</Priority><ExecutionTimeLimit>PT10M</ExecutionTimeLimit><MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy></Settings>`, `<Principal><LogonType>InteractiveToken</LogonType><RunLevel>LeastPrivilege</RunLevel></Principal>`, a TimeTrigger with StartBoundary and `<Repetition><Interval>PT6H</Interval></Repetition>`, and an Exec that runs the full pythonw.exe path with `sentinel.py sweep`.

**Cheap vs Expensive:** Cheap is the "now" column: $0, no installs, no admin, about a day of code. Expensive is a ctypes tray (fragile), registered toasts (a registry install), pystray (stale outside code), public ntfy (findings on someone else's server) or Tailscale (an account). Money is $0 both ways. The cost is risk and upkeep.

**Lock-in:** Low. The XML is plain text, the notifier interface keeps the popup swappable and ntfy is one HTTP POST. Tailscale is the only account-bound piece.

## Sources (all checked 2026-10-11)
1. learn.microsoft.com/en-us/windows-server/administration/windows-commands/schtasks-create: parameters, Remarks. Updated 2023-10-10.
2. learn.microsoft.com/en-us/windows/win32/taskschd/taskschedulerschema-priority-settingstype-element: table. Updated 2021-11-20.
3. learn.microsoft.com/en-us/windows/win32/taskschd/security-contexts-for-running-tasks. Updated 2020-02-20.
4. learn.microsoft.com/en-us/windows/apps/design/shell/tiles-and-notifications/send-local-toast-other-apps: Step 1. No date shown.
5. tcl-lang.org/man/tcl8.6/TkCmd/wm.htm: attributes, focusmodel, deiconify. Tk 8.6.18.
6. learn.microsoft.com/en-us/windows/win32/winmsg/extended-window-styles. Updated 2025-07-14.
7. learn.microsoft.com/en-us/windows/win32/api/shellapi/nf-shellapi-shell_notifyiconw: Remarks. Updated 2024-05-29.
8. learn.microsoft.com/en-us/windows/win32/api/synchapi/nf-synchapi-createmutexw: Return value, Remarks. Updated 2023-02-09.
9. docs.python.org/3/library/msvcrt.html: locking. 3.15 docs.
10. learn.microsoft.com/en-us/windows/win32/api/processthreadsapi/nf-processthreadsapi-setpriorityclass: table, Remarks. Updated 2022-11-01.
11. pypi.org/project/pystray/: release history. 0.19.5, 2023-09-17.
12. docs.ntfy.sh/faq/. No date shown.
- U1. tailscale.com/plans/: search title only, not fetched.
- U2. support.microsoft.com/windows/feeca47f-0baf-5680-16f0-8801db1a8466: search title only, not fetched.
