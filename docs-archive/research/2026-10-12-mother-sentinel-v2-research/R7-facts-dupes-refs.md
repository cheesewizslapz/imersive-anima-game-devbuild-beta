# R7: Conflicting facts, duplicates and broken references without an AI (v1)

R7, Oct 11, 2026. Evidence Map. 12 web fetches plus one self-written timing script on local docs.

## Question
Which lightweight, no-model techniques accurately catch (a) conflicting or stale facts, (b) exact and near-duplicate files and (c) broken Markdown/text references? Which tools' designs are worth copying (not installing)?

## Bottom line + what I'd do
Most of the noise comes from **what counts as one finding**, not from weak detection. Four fixes:
1. **Facts**: compare only lines that *assert* a value, keyed by **scope** (PC, server, workspace). The newest-dated assertion wins. Older ones become "stale" findings, not "conflicts".
2. **Duplicates**: one finding per **folder pair** (rmlint-style). Copies under generated folders (out/, orig/, build/) collapse into one info line.
3. **References**: skip code fences, add `[[wiki-links]]`, images and `#anchors`, and raise one finding per **missing target**.
4. **Fingerprints** built from stable identity. Today they hash the summary text and evidence list, so a new copy or a new "newest file" creates a fresh finding, and dismissals stop sticking (sentinel.py lines 153-155, 209, 234-236) [1].

## Evidence for
- **Ranked "original", where tagged folders win**: rmlint ranks by path, mtime, depth, name and regex (default `-S pOma`). "Tagging always takes precedence." [2] (2)
- **Folder roll-up by hashing**: `--merge-directories` compares folder hashes "using a Merkle Tree" (a folder's hash is built from its files' hashes), moves up to the parent, and lists duplicate directories under their own heading [2]. (2)
- **One block per group, plus a summary**: jdupes (`-m`) [3] and rmlint's fdupes format [2]. (3)
- **Safe defaults**: jdupes treats empty files and hardlinks as non-duplicates "for safety" [3]. (2)
- **Severity levels**: MkDocs sets a missing target to `warn` and anchors to `info`. `--strict` turns warnings into errors [4]. (2)
- **Code blocks are examples**: lychee reads links in `pre`/`code` only with `--include-verbatim`. It also has `--offline`, `--fallback-extensions` (try another extension, e.g. `.md`) and `--index-files` [6]. (2)
- **Anchor rule**: markdownlint MD051 builds anchors the GitHub way (lowercase, no punctuation, dashes, numbered duplicates). It also accepts HTML `id`/`name`, with an `ignore_case` option [7]. (2)
- **Wiki-link forms**: `[[Note]]`, `[[Note#Heading]]`, `[[Note#^block]]`, `[[Note|alias]]`, `!` embeds. Notes need no extension, other files do [9]. (2)
- **"Pick one form" rule**: Vale `consistency`: "The first spelling to appear sets the expectation, and each later use of the other one is flagged" [8]. (2)
- **Own timing** [11], 1.15 MB of Markdown, Python 3.13: 5-word shingles (overlapping runs of 5 words) 0.15 s, 64-value MinHash (a small fingerprint that estimates overlap) 0.87 s, 64-bit SimHash 1.27 s. MinHash stayed within 0.04 of exact overlap (0.97-0.99) on four decision-log versions. (4)
- **Own test on real lines** [11]: "Godot 4.1 to 4.7" only *talks about* the noise problem. "Python 3.12.10 is on the PC" and "Python 3.10 in the workspace" are different machines. Assertion plus scope would have avoided all three false conflicts. (4, only 5 lines)

## Evidence against
- **SimHash misses revised drafts**: results-pc.md vs results.md had 0.55 overlap and a 17-bit SimHash distance (the usual near-duplicate cutoff is about 3). **Containment** (the share of the smaller file found inside the bigger one) was 0.94: it is an older draft [11]. (4)
- **Assertion filters lose recall**: my first cue list missed "is on the PC" [11]. Acceptable when precision comes first, but the list needs testing. (4)
- **No cross-file fact precedent found**: Vale's page only talks about "its scope", and its example is a single file [8]. The fact design is mostly my own reasoning. (4)
- **Folder-name heuristics can hide a backup that matters**: rmlint guesses nothing and only uses regex the user writes [2]. Roll up, never drop. (4)
- **mtime is weak date evidence**: a git checkout or an unzip resets it. (4, no source)
- **Unresolved wiki-links may be on purpose**: Obsidian creates a missing note when its link is followed [9]. (2)

## Fine print
- rmlint `-D` is experimental and uses more memory [2]. A sorted list of file hashes per folder is enough for us.
- MkDocs anchor checks arrived in 1.6 [4]. MD051 checks within one document [7]. Cross-file anchors are our own extension.
- lychee uses best-effort "plain text" extraction for unknown formats [5]. Timings come from a Linux workspace, not Tyler's PC.

## Unknowns + how to find out
- How Obsidian resolves two notes with the same name: the page doesn't say [9]. Treat more than one basename match as "ambiguous".
- Whether lychee or markdown-link-check check anchors across Markdown files: I don't know [5][6][10].
- The Wikipedia `{{As of}}` dated-statement pattern: the fetch failed, so it comes from memory (5). Manku 2007 SimHash parameters: found, not read [12]. Dendron doctor, czkawka, fdupes: not read (fetch cap).
- Total text size on the PC, and so the near-duplicate runtime: log bytes per sweep.
- Real precision: no labelled set. Hand-label 50 findings under v1 vs v2 rules (experiment-judge).

## How sure
Fairly sure on the duplicate and reference rules (several tools agree). Moderately sure on the fact rules (own reasoning, 5 real lines). Unsure on the near-duplicate thresholds.

## Recommendation for Mother Sentinel

**(a) Facts**
- Read only .md/.txt, outside code fences. Exclude append-only history (decision logs, changelogs, `archive/`) from conflicts, but use it as date evidence.
- Keep a line only with an assertion cue (`is installed|is on|using|running|current(ly)|now on|upgraded to|switched to|=|:`) and no history cue (`was|used to|previously|old|from X to Y|vs`).
- Key = (fact, scope). Scope comes from words on the same line: `PC|desktop` / `server|VPS` / `workspace|Claude's` / `unknown`. `unknown` matches the others at low confidence.
- Normalise: `8GB` = `8 GB` = `8 gigabytes`, `8192 MB` → 8, strip a leading `v`. Compare versions at the shorter precision (4.7 = 4.7.2).
- Claim date: "as of DATE" on the line, then a date at the start of the line, then frontmatter `updated`/`date`, then a `YYYY-MM-DD` filename prefix, then mtime (low confidence).
- Newest assertion = current. Each older, different assertion in a live doc = **one stale finding at that line**. Add an optional Vale-style `either:` canonical map in config [8].

**(b) Duplicates**
- Exact: size first, then the indexed SHA-256. Skip 0-byte files and hardlinks [3].
- If every file in folder A has a twin in folder B: **one** finding, "A is a copy of B" [2].
- A config list of generated folders (`out, orig, build, dist, backup, bak, copy, export, cache, .history`). Groups whose extra copies all sit in these become one info roll-up per folder pair.
- Original = not in a generated folder, then oldest date, then shallowest path [2].
- Near-duplicates (opt-in, .md/.txt over 1 KB): MinHash 64, LSH 16 bands × 4 rows (only files matching in at least one band get compared), then exact containment. ≥0.90 = "older draft of X", ≥0.80 overlap = "near duplicate". Starting values, not yet tested. Cache signatures by hash.

**(c) References**
- Skip fenced code [6]. Parse `[t](p)`, `![i](p)`, `[x]: p`, `[[wiki]]` forms [9], plus backticked and backslash paths (low confidence).
- Resolve relative to the file first, then root-relative, then try `.md`, then `index.md` [6]. Wiki-links match by basename across the roots, case-insensitive. More than one match = ambiguous.
- Anchors: slugs built the MD051 way, case-insensitive. A miss = `info` [4][7].
- A config `known_elsewhere` prefix list (Project-only `design/`, `decisions/`, `claude/`) becomes one roll-up line. 19 of 22 first-run findings were this case [1].
- One finding per missing target, with up to 6 source lines.

**Ranking and grouping**: severity (ping > warn > info), then confidence, then newest. More than 5 findings from one check in one folder become one folder line with a count.

**Per-sweep cap**: at most 10 new findings per check in findings.md, plus a line like "+615 more duplicates in 12 folders". Everything still goes to the log. Secrets are never capped.

**Cheap vs Expensive**:
- Cheap: everything except near-duplicates. Stdlib only, a few hours of build, almost no added runtime.
- Middle: MinHash, about 1 s per MB in pure Python [11], batched and cached.
- Expensive: a local model in `judge()` for ambiguous fact pairs only, or installing lychee/rmlint/Vale (ruled out by the limits).

**Lock-in line**: The **fingerprint scheme** is the hard-to-undo choice. Use `check+key+scope` (facts), `content hash` or folder pair (duplicates), and `source+target` (references). Changing it later re-raises every dismissed finding. Keep folder lists and fact keys in config.json.

## Sources (checked Oct 11, 2026)
1. Local: /home/claude/ms/mother-sentinel/sentinel.py v0.1; /home/claude/ms/results.md
2. rmlint guide (original selection, tagging, -D, output): https://rmlint.readthedocs.io/en/latest/tutorial.html
3. jdupes README (Usage options): https://github.com/jbruchon/jdupes
4. MkDocs configuration (validation, strict): https://www.mkdocs.org/user-guide/configuration/
5. lychee README (Supported file formats): https://github.com/lycheeverse/lychee
6. lychee v0.24.2 man page: https://man.archlinux.org/man/lychee.1.en.txt
7. markdownlint MD051: https://github.com/DavidAnson/markdownlint/blob/main/doc/md051.md
8. Vale consistency: https://docs.vale.sh/checks/consistency
9. Obsidian Internal links: https://obsidian.md/help/links
10. markdown-link-check README: https://github.com/tcort/markdown-link-check
11. Own script (scratchpad bench.py) on the local docs in /home/claude/ms/, run Oct 11, 2026
12. Manku et al., WWW 2007 (not read): https://archives.iw3c2.org/www2007/paper215.php.html
