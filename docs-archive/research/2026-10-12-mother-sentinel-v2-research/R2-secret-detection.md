# R2: Secret detection that stays accurate (Evidence Map, v1)

R2, Oct 11, 2026. Ladder: (1) we measured, (2) official, (3) sources agree, (4) reasoning, (5) proxy, (6) claim.

## Question
How do top scanners catch real keys but skip library code, and what can Mother Sentinel copy in plain Python with no network?

## Bottom line + what I'd do
Everything except live verification can be copied. Accuracy comes from four layers, not from entropy alone:
1. **Provider prefix rules.** Precise, but they miss most secrets.
2. **One generic "keyword = value" rule, with filters.** The filters drop identifiers, function calls, placeholders and stopwords.
3. **Folder exclusions** for library and cache code.
4. **A dismiss list keyed on a hash of the secret**, not on the line number.

Our test: the v1 generic rule hit 45 lines across 11,044 library files. A filtered v2 rule hit 6, and all 6 sat in a package folder the skip list already covers. v2 still caught 95–100% of fake keys of 20 characters or more.

**Do:** adopt the rules below, and change the fingerprint before Tyler dismisses anything.

## Evidence for (strongest first)
1. **Prefixes make rules precise.**
   - (2) GitHub's gh-letter prefix + underscore: projected 0.5% false positives; its CRC32 checksum "virtually eliminates false positives for secret scanning offline" [11].
   - (3) A 2023 study found GitHub's provider-pattern scanner most precise: 75% [12].
2. **A generic rule is keyword + assignment + value shape + filters.**
   - (2) gitleaks `generic-api-key` uses 10 keywords: access, api, auth, key, credential, creds, passwd, password, secret, token. It needs entropy of 3.5 or more. It drops values made only of letters and `_ . -`, and it carries hundreds of stopwords (example, sample, demo, fake…) [2].
   - (2) detect-secrets filters drop function calls, `$VAR`, templates, UUIDs, runs, lock and non-text files [4].
   - (2) detect-secrets needs quotes in code files, optional in YAML/INI/TOML [6]. That kills `token = some_function(...)`, tonight's 7 false alarms.
3. **Our measurement (1).** We ran v1 `key-assignment` and a v2 candidate (items 2 and 4 combined) over 11,044 library Python, JSON, config and text files in this workspace.
   - v1 hit 45 lines. v2 hit 6, all quoted RFC-style sample values in an OAuth library under `dist-packages`.
   - Recall test: fake random keys placed in a .env line, a URL query in .txt, quoted .py, YAML, JSON and Markdown. v2 caught 95–98% at 20 characters and 99–100% at 24–40 characters.
4. **Exclusions do the heavy lifting on library code.**
   - (2) The gitleaks global allowlist skips: node_modules, bower_components, vendor folders, lock files, minified JS, venv and `dist-info`, `.git`, and image/font/document/binary files [2].
   - (2) GitHub `paths-ignore` closes alerts as "ignored by configuration" [10].
5. **Baselines key on a hash of the secret.**
   - (2) detect-secrets stores only `hashed_secret` (SHA-1). A finding's identity is file + hash + type, with no line number, because "line numbers are subject to change" [5].
   - (2) gitleaks: `--baseline-path`, `.gitleaksignore`; `--redact` defaults to 100% [1].
6. **Verification is the biggest lever, and it needs the network.**
   - (2) trufflehog "can also log in to confirm if that secret is live" [7]. GitHub validity checks "may contact the secret's issuing service" [8].
   - (2) Verified-only output took trufflehog's precision from 6% to 90% [12].

## Evidence against
- **Rules alone stay noisy.** (2) Best overall, gitleaks, had 46% precision; GitHub's scanner 6% recall. "no current tool has the coveted high precision and high recall" [12]. 2023 study; may be stale.
- **Entropy is a weak separator.**
  - (2) "ThisIsAReallyLongString" outscored a random-looking dummy value [12].
  - (1) Hex keys can never pass 4.0 (hex maxes at 4.0); 32-char base64 passes 4.5 only 72% of the time; nothing under 23 chars reaches 4.5.
- **Inline allow comments** (`gitleaks:allow` [1], `pragma: allowlist secret` [3], `trufflehog:ignore` [7]) need file edits; she is read-only (4).
- **Exclusions can hide a real key** in a skipped folder; GitHub says keep them minimal and reviewed [10].
- **A plain hash of a short password is guessable** offline (4); hence a keyed hash.

## Fine print
- Letters-only filter drops about 3% of random 20-char letter+digit keys (no digit by chance); 0.4% at 32 chars (1).
- `auth` matches inside "oauth"; all 6 leftovers came from that, so path skips stay needed (1).
- v1's fingerprint includes the line number, so a dismissal returns if a line is added above (`sentinel.py`).
- `.env`: the gitleaks allowlist does not list it [2], so gitleaks scans it. detect-secrets treats config files as quotes-optional [6], but I couldn't confirm that `.env` maps to that group. v1 skips `.env` files entirely.

## Unknowns + how to find out
- gitleaks OpenAI/Slack rule shapes: config read was cut off. Read the rest.
- GitHub checksum details: I don't know. Tyler tests offline on his own token first.
- File types GitHub scans; scanners' `.env` handling: not stated.
- Real false-alarm rate on his PC: run v2 once, hand-check by shape.
- 6 OAuth hits RFC samples? Likely; not opened.

## How sure
- **Scanner design:** sure (official sources agree).
- **v2 cutting library noise:** fairly sure. We measured it on Linux library folders, not his uv-cache.
- **Precision on his own notes:** unsure.

## Recommendation for Mother Sentinel
**Rule list:**
1. **Provider rules, ping tier:**
   - `sk-` plus 20 or more characters.
   - `gh` + p/o/u/s/r + underscore + exactly 36 letters or digits [2].
   - AKIA/ASIA/ABIA/ACCA + 16 uppercase letters or digits. Skip a match that ends in "EXAMPLE" [2].
   - `xox` + a/b/p/r + dash.
   - A "BEGIN … PRIVATE KEY" line.
   - postgres/mysql/mongodb web addresses that contain user:password.
   - (GitHub rates the last two high precision [9].)
2. **Generic rule:** a gitleaks keyword, up to 20 name characters, then `= : := =>`, then a value of 16–150 characters from `[A-Za-z0-9_.=+/-]`. Drop the match if the value:
   - is only letters and `_ . -` [2];
   - is followed by `(` or `[` [4];
   - starts with `$`, or is wrapped in `{{ }}`, `${ }`, `< >` or `% %` [2][4];
   - contains a stopword (example, sample, dummy, fake, placeholder, changeme, your, xxxx, 0000) [2];
   - has 3 or fewer distinct characters, or is a straight run like abcdef [4];
   - is UUID-shaped [4];
   - is unquoted in a code file (.py .js .ts .go .java .cs) [6].

   Start this rule at log tier. Promote it to ping after a week of hand checks with 1 or fewer false alarms per sweep.
3. **Test, example and fixture folders:** provider rules stay on there, the generic rule is off [10].

**Entropy rule:** Shannon entropy in bits per character, computed on the captured value only.
- Hex-only values: 3.0 or more [3].
- Other generic values: 3.5 or more [2].
- Provider rules: 3.0 or more [2].
- Never use 4.5 for values shorter than 24 characters (1).

**Baseline/dismiss:**
- Keep `decisions.json` in Sentinel-Data.
- Fingerprint = rule ID + relative path + HMAC-SHA256 of the value, keyed with a random 32-byte salt stored once in Sentinel-Data. Use the stdlib `hmac` and `secrets` modules and keep the first 16 hex characters. No line number [5].
- Statuses: `dismissed`, `known-fine`, `rotated`.
- A dismissal never re-raises for that file. The same value in a new file raises again, and so does a new value in the same file [5].

**Exclusions:** keep v1's list and add from the gitleaks defaults [2]: bower_components, vendor folders, lock files, `*.min.js`, `dist-info`, venv, images/fonts/PDFs/archives/binaries, and swagger files [4]. Add a comment explaining why for each entry, and review the list monthly [10]. For `.env`: still never read the contents. Instead, log a name-only finding when a `.env` or key file sits in a cloud-synced folder such as OneDrive (4).

**Redaction:**
- Never store, print, log or pop up the value, any part of it, or the line text.
- Store only: rule ID, path, line, value length, character class, rounded entropy and the keyed hash [1][5].
- No online verification [7][8]. Only offline format checks now, and the GitHub checksum later once it's confirmed.

**Cheap vs Expensive:** cheap = this stdlib plan ($0, hours, no network). Expensive = installing gitleaks/trufflehog (security review; verification needs network). Go cheap.

**Lock-in:** the fingerprint format; changing it later re-raises every dismissal. Switch now, before F-1612 to F-1618 are dismissed, and back up the salt file.

## Sources (all checked Oct 11, 2026)
1. gitleaks README (Configuration, baseline, `--redact`). https://github.com/gitleaks/gitleaks
2. gitleaks default config v8.25+ (allowlist, generic-api-key). https://raw.githubusercontent.com/gitleaks/gitleaks/master/config/gitleaks.toml
3. detect-secrets README (plugin options, Inline Allowlisting). https://github.com/Yelp/detect-secrets
4. detect-secrets Built-in Filters. https://raw.githubusercontent.com/Yelp/detect-secrets/master/docs/filters.md
5. detect-secrets `potential_secret.py`. https://raw.githubusercontent.com/Yelp/detect-secrets/master/detect_secrets/core/potential_secret.py
6. detect-secrets `keyword.py`. https://raw.githubusercontent.com/Yelp/detect-secrets/master/detect_secrets/plugins/keyword.py
7. trufflehog README (Validation, `--filter-entropy`). https://github.com/trufflesecurity/trufflehog
8. GitHub Docs, About secret scanning. https://docs.github.com/en/code-security/secret-scanning/introduction/about-secret-scanning
9. GitHub Docs, Supported patterns. https://docs.github.com/en/code-security/secret-scanning/introduction/supported-secret-scanning-patterns
10. GitHub Docs, Excluding folders and files. https://docs.github.com/en/code-security/secret-scanning/using-advanced-secret-scanning-and-push-protection-features/excluding-folders-and-files-from-secret-scanning
11. GitHub Blog, token formats (Apr 5, 2021; updated May 10, 2023). https://github.blog/engineering/platform-security/behind-githubs-new-authentication-token-formats/
12. Basak et al., ESEM 2023, §V-A, §VI. https://arxiv.org/html/2307.00714v1
13. Own measurement, Oct 11, 2026 (scratch scripts, not kept).
