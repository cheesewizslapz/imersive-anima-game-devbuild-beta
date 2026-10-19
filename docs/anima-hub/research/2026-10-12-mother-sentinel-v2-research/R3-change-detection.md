# R3 · Fast change detection and indexing on Windows (Mother Sentinel)

Researcher R3 · Oct 11, 2026 · Evidence Map, not proof · 12 web fetches, 3 searches, 0 helpers. Tags: [2] official source, [4] stated reasoning, [6] just a claim, [code] read in our v1 code (not run).

## Question
What is the cheapest reliable way for Mother Sentinel (stdlib Python 3.12, one thread, below-normal priority) to know which of 5k–100k text files changed since her last sweep, and to index and hash them without slowing a busy laptop? Which options are stdlib (ctypes allowed) and which need an outside package?

## Bottom line + what I'd do
Keep polling, but poll properly: an `os.scandir` walk (size and mtime come free from the directory listing on Windows), an SQLite index, a walk that can resume after the 5-minute cap, and checks that only re-read changed files. All stdlib. Live watching (ReadDirectoryChangesW) and the NTFS change journal (USN) both work through ctypes, but each needs something Sentinel doesn't have yet: an always-on process, or (probably) admin. watchdog, xxhash and Everything add outside dependencies with no clear win at this size.

The biggest wins are in v1's own code:
- `sentinel.py:114–124`: `os.walk`, then `os.stat` on every file. That is the extra call per file that scandir removes [code].
- `sentinel.py:166, 196, 216`: three checks re-read every file's text every sweep, changed or not. The hash cache saves only the hashing [code].
- `sentinel.py:118–119, 262, 307–308`: when the cap hits, `index.json` is overwritten with only the files reached, and the checks run on that partial list. Open findings in files the sweep never reached drop off findings.md (`293–294`). At 100k files she would restart from the top on every run and never reach the end [code].

## Evidence for (strongest first)
- **Supports:** scandir makes `os.walk` "about 8-9 times as fast on Windows". `DirEntry.stat()` "does not require a system call on Windows (except for symlinks)" and is cached [2, #1].
- **Supports:** SQLite handles inserts fast but pays a cost per transaction, so wrap batches in BEGIN…COMMIT, which "can improve performance dramatically" (2024-11-19 note). One writer at a time suits one process [2, #10].
- **Supports:** `blake2b` and `sha256` are always present in hashlib. `hashlib.file_digest` was "Added in version 3.11" and "may bypass Python's I/O" [2, #9].
- **Supports (later):** the change journal is "much more efficient than checking time stamps or registering for file notifications" [2, #6].
- **Supports:** `PROCESS_MODE_BACKGROUND_BEGIN` lowers "resource scheduling priorities" for background work. Microsoft notes "even an idle CPU priority process can easily interfere with system responsiveness when it uses the disk and memory" [2, #7].
- **Qualifies:** watchdog 6.0.0 (2024-11-01, Apache-2.0) uses ReadDirectoryChangesW "using I/O completion ports and worker threads". Its polling fallback is "slow and not recommended" [2, #8]. That breaks both the one-thread rule and the stdlib rule.

## Evidence against / pitfalls
- **ReadDirectoryChangesW overflow:** "the entire contents of the buffer are discarded", and you must "compute the changes by enumerating the directory or subtree". It can also fail with ERROR_NOTIFY_ENUM_DIR. Changes are seen only once written to disk, after cache flushes. Buffers over 64 KB fail on network folders [2, #3]. A watcher still needs the full sweep as a backup.
- **mtime:** FAT write time has "a resolution of 2 seconds". "The last write time is not fully updated until all handles that are used for writing are closed" [2, #2]. Size+mtime also misses edits that keep both, such as restores or mtime-preserving tools [4].
- **USN journal:** trimmed once it "exceeds the value of maxsize plus the value of allocationdelta" [2, #6], so after a long gap the records may be gone and a full sweep is needed. It is read through a whole-volume handle `\\.\X:` and "The volume must be NTFS" [2, #5], so results must be filtered down to two folders.
- **Background mode:** a background thread "may not be scheduled promptly" while high-priority threads run [2, #7]. Sweeps get slower under load, which is fine once the walk can resume.
- **Everything SDK:** talks to the app over IPC, and "Everything is required to run in the background" [2, #11].

## Fine print
- **v1 throttle:** a 0.05 s pause every 50 files means about 100 s of sleep at 100k files, a third of the 300 s cap [4, arithmetic from config.json]. Pace by elapsed time instead.
- **JSON index:** the whole file is loaded and rewritten in place every sweep (`sentinel.py:307`). A kill mid-write breaks it, `load_json` returns `{}`, and the next sweep re-hashes everything [code]. SQLite commits are all-or-nothing [4, not pinned].
- **Partial hash (first 4 KB + size):** pays off for big files. Sentinel skips files over 2 MB, so it is not worth the code now. For duplicates, group by size first [4].
- **xxhash:** an outside package, not in hashlib [2, #9]. Speed against sha256 not checked.

## Unknowns + how to find out
- **Does reading USN need admin?** I don't know; no page I read says. Search shows an `FSCTL_READ_UNPRIVILEGED_USN_JOURNAL` page I didn't open. To find out: read it, or Tyler runs the read-only `fsutil usn queryjournal C:` in a non-admin window.
- **Does background mode lower disk I/O priority?** I don't know; the page says only "resource scheduling priorities". To find out: compare how Blender and ComfyUI feel during a sweep with it on and off.
- **Real listing time on his trees:** not measured. A list-only dry run that prints file count and seconds answers it.
- **OneDrive online-only files in the home folder:** reading one may trigger a download [6]. Skip recall-on-access attributes, after verifying the flag values on Microsoft's File Attribute Constants page.
- **Not checked:** parent-folder mtime as a skip shortcut (don't rely on it), NTFS timestamp resolution, sha256 vs blake2b speed on his CPU (time it there), watchdog's overflow handling, Everything's licence. The Python os docs page was cut off when fetched, so the scandir claims rest on PEP 471.

## How sure
Fairly sure of the direction: stdlib polling done right handles 5k–100k text files, and the v1 problems are real (read, not run). Not sure about any timings, because nothing was timed on his laptop. Unsure whether USN needs admin and whether background mode lowers I/O priority.

## Recommendation for Mother Sentinel

**v2 now (stdlib only):**
1. Walk with `os.scandir` (own directory stack, prune with the deny list). Take `st_size` and `st_mtime_ns` (an integer) from `entry.stat()`. No `os.stat` per file.
2. Keep the index in `sqlite3`: `files(root, path, size, mtime_ns, hash, algo, seen_generation, check results)`. Commit every few hundred rows.
3. Make the walk resumable: at the cap, save the stack of folders still to visit and continue from there next run. Mark deletions and close findings only when a full walk (one generation) completes. Never overwrite the cache with a partial list.
4. Make the checks incremental: read only new or changed files and store each file's facts, links and secret line numbers by hash. Cross-file checks (duplicates, conflicts, broken references) run from the database.
5. Hash changed files with `hashlib.file_digest(f, "sha256")` and store the algorithm name. Re-hash a small rolling slice of unchanged files each sweep to catch edits that kept the mtime.
6. Add `PROCESS_MODE_BACKGROUND_BEGIN` through ctypes after below-normal, and log whether it succeeded. Pace by time.
7. Skip online-only cloud files (flags verified first).

**Later upgrade path:** (a) a USN reader through ctypes if listing still runs long, after checking the admin question (admin is ask-first). (b) An always-on ReadDirectoryChangesW watcher that marks folders as dirty, with a full sweep after any overflow (always-on is ask-first). (c) watchdog only through security-review.

**Cheap vs Expensive:**

| Route | Stdlib? | Cost | Freshness |
|---|---|---|---|
| scandir + SQLite + resume + incremental checks | Yes | $0, small rewrite | One sweep late |
| ReadDirectoryChangesW via ctypes | Yes | Always-on process, overflow fallback | Seconds |
| USN journal via ctypes | Yes | Probably admin, volume filtering, most code | Fastest sweep |
| watchdog / Everything SDK | No | Outside package or always-running app, security-review | Seconds |

**Lock-in line:** low. SQLite exports to JSON, and storing the hash algorithm name lets it change later. Keep change detection behind one function, `changed_since(checkpoint)`, so polling can be swapped for USN or a live watcher without touching the checks.

## Sources (all checked 2026-10-11)
1. PEP 471, Final, 2014-05-30 · https://peps.python.org/pep-0471/
2. Microsoft, File Times, 2021-01-07 · https://learn.microsoft.com/en-us/windows/win32/sysinfo/file-times
3. Microsoft, ReadDirectoryChangesW, Remarks, 2022-09-15 · https://learn.microsoft.com/en-us/windows/win32/api/winbase/nf-winbase-readdirectorychangesw
4. Microsoft, Change Journals, 2021-01-07 · https://learn.microsoft.com/en-us/windows/win32/fileio/change-journals
5. Microsoft, FSCTL_READ_USN_JOURNAL, undated · https://github.com/MicrosoftDocs/sdk-api/blob/docs/sdk-api-src/content/winioctl/ni-winioctl-fsctl_read_usn_journal.md
6. Microsoft, fsutil usn, 2024-11-01 · https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/fsutil-usn
7. Microsoft, SetPriorityClass, 2022-11-01 · https://learn.microsoft.com/en-us/windows/win32/api/processthreadsapi/nf-processthreadsapi-setpriorityclass
8. PyPI, watchdog 6.0.0, 2024-11-01 · https://pypi.org/project/watchdog/
9. Python 3.12, hashlib · https://docs.python.org/3.12/library/hashlib.html
10. SQLite FAQ #5, #19, 2024-11-26 · https://www.sqlite.org/faq.html
11. voidtools, Everything SDK, undated · https://www.voidtools.com/support/everything/sdk/
12. Python 3.12, os (cut off, not used) · https://docs.python.org/3.12/library/os.html
13. /home/claude/ms/v1-snapshot/sentinel.py and config.json, read 2026-10-11
