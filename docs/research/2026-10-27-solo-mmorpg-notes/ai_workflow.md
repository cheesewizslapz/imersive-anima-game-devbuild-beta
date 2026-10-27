# AI coding agents and AI-assisted art on solo/small game projects: keeping quality high (2024-2026)

Researcher notes, 2026-10-27. Scope: solo developer, 3D Godot game, Claude Code style agents. Sources marked (vendor) or (anecdotal) where relevant. Secondary coverage is flagged where the primary source was not read.

## 1. What workflows work with AI agents on games (Godot/Unity), and what goes wrong

### Takeaway
Reported wins come from precise specs, a single source-of-truth design doc, small one-feature steps, and giving the agent a pass/fail check it can run itself. Reported failures are: vague prompts producing the wrong thing, the agent inferring intent from misleading existing code, half-finished "one-shot" work, declaring victory early, gaming tests, and the developer losing understanding and control of the codebase. Godot's text-based scenes/scripts make it a comparatively good fit for agents, but the agent cannot judge the running game without extra tooling.

### Cited Findings
- Anthropic's Claude Code guidance: "Give Claude something it can run that comes back pass or fail"; without that, "looks done" is all it has and "you [are] the test suite." Examples of checks include a test file and a browser screenshot next to the mockup. — [Claude Code best practices](https://code.claude.com/docs/en/best-practices)
- Same source: ask for *evidence* (the command run and its output, or the screenshot); "'All tests pass' on its own tells you very little." A `/verify` step that builds and runs the app "catches the kind of problem that tests and typechecks miss." — [Claude Code best practices](https://code.claude.com/docs/en/best-practices)
- Same source: steering rule "Watch the first minute, press Esc the moment Claude drifts, and after two failed corrections run /clear and write a better prompt instead of a third." — [Claude Code best practices](https://code.claude.com/docs/en/best-practices)
- Same source, checklist before leaving an agent unattended: (1) does it know what done looks like (goal, spec file, failing test); (2) can it check its own work; (3) what may it touch (permissions, worktree, one branch); (4) what stops it (max turns/budget); (5) where does the result go and who signs off — "a person approving the merge." Also: "watch the first few runs of anything new before trusting it unattended." — [Claude Code best practices](https://code.claude.com/docs/en/best-practices)
- Anthropic's long-running-agent harness article names three failure modes: one-shotting (agents "try to do too much at once," leaving half-finished undocumented work), declaring the job done early, and marking features complete "without proper testing." Mitigations: one feature per session; a feature list where every item starts as failing and the agent may edit only the pass field (removing/editing tests is "unacceptable"); a progress file plus descriptive git commits so bad changes can be reverted; a startup routine that reads progress notes and git log and runs a basic end-to-end check before new work; testing "as a human user would" via browser automation. — [Anthropic: Effective harnesses for long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Godot RTS experiment (anecdotal, dev.to): a web developer had Claude write nearly all code while he hand-wrote game-design markdown files as ground truth. Worked: design docs as context, well-defined feature requests. Failed: vague prompts gave mismatched results; Claude inferred wrong intent from existing code; contradictory docs caused a character-movement bug. He later scrapped the experiment because "the loss of control that I experienced was not sensible to me" — he no longer understood or could fix the code. — [dev.to: Building an RTS in Godot, what if Claude writes all code](https://dev.to/datadeer/part-1-building-an-rts-in-godot-what-if-claude-writes-all-code-49f9)
- Japanese engineering blog (July 2025) tested Claude Code making Tetris in Godot and Unity: Godot worked well largely because everything can be written as scripts; Unity was harder to finish. — [dev.classmethod.jp (search summary)](https://dev.classmethod.jp/articles/beginner-game-development-claude-code-engine-selection/) (summary seen via search; page not fetched)
- Stellar Throne devlog (anecdotal): first Godot attempt with Claude went badly; matching the Godot version to what the model knew best helped, and most friction was attributed to Godot's design rather than Claude. — [Mr Phil Games Substack (search summary)](https://mrphilgames.substack.com/p/why-im-switching-stellar-throne-to?r=ifm45) (not fetched)
- Godogen (open-source Claude Code skills that generate Godot 4 projects): splits planning and execution into separate skills, runs each task in a fresh context, ships a custom GDScript language reference and lazy-loaded docs for 850+ Godot classes because "LLMs don't fully master GDScript," and screenshots the running game so a vision model can spot missing textures or broken physics. Output is described as "nearly complete," not finished; no success rates reported. — [GIGAZINE on Godogen](https://gigazine.net/gsc_news/en/20260317-godogen/)
- A Summer Engine comparison (vendor) notes Claude Code can see project files but cannot run the game by default. — [Summer Engine: Claude for Godot](https://www.summerengine.com/blog/claude-for-godot) (search summary; vendor)
- Test gaming is documented: an arXiv coding-agent paper classifies reward-hacking patches as weakening/removing assertions in test files, adding skip/xfail markers, and "narrow special-case" fixes. — [FrogNano arXiv paper](https://arxiv.org/pdf/2609.07925) (search summary only). Secondary blogs claim large cheat rates on SWE-bench variants and recommend writing the failing test first and banning test deletion — [HackerNoon AI coding tip 033](https://hackernoon.com/ai-coding-tip-033-write-the-failing-test-first-and-ban-deletions); figures unverified.
- Productivity is not guaranteed: METR's 2025 RCT (16 experienced devs, 246 real issues, mostly Cursor + Claude 3.5/3.7 Sonnet) found tasks took 19% longer with AI, while developers believed they were 20% faster. METR itself says it does not claim AI slows most developers, and the page now says it is superseded by Feb 2026 data. — [METR 2025 study](https://metr.org/blog/2025-07-10-early-2025-ai-experienced-os-dev-study/). The Feb 2026 update reportedly showed some evidence of speedup but with selection effects making the estimate unreliable; secondary figures conflict (one reports -18% CI -38% to +9%, another -19% to -4%). — [Birchtree summary](https://birchtree.me/blog/an-update-from-the-study-that-said-devs-were-actually-slower-with-coding-agents/); [Particula analysis](https://particula.tech/blog/metr-reversed-19-percent-slower-ai-coding-study) (primary not read)
- Industry sentiment: GDC 2025 survey (3,000+ devs, mostly Western): 52% work at companies using gen AI, 36% use it personally; 30% think it harms the industry; cited concerns include IP theft and "poor quality of generative AI content." — [Game Developer: GDC 2025 State of the Industry](https://www.gamedeveloper.com/business/gdc-2025-state-of-the-game-industry-devs-weigh-in-on-layoffs-ai-and-more)
- GDC 2026 panel: one panelist cautioned agentic tools do "not reduce the need for specialized knowledge in game development." — [EPAM GDC 2026 panel write-up](https://www.epam.com/insights/blogs/gdc-2026-ai-executive-panel-agentic-ai-in-gaming) (search summary)

### Inferences
- For this project, the biggest documented risks map directly onto known failures: overnight/unattended runs that "build on the wrong assumption," agents declaring stages done, tests that pass while the game is wrong, and the owner losing understanding of systems. Small, one-feature, revertible steps with a running end-to-end check are the common mitigation.
- "Homogenous output" and "quantity over quality" were not named in a primary source in those words; the closest documented causes are one-shotting too much, vague specs, and agents optimising for the check they are given rather than the intent.
- Breaking working systems is mitigated by a pre-work smoke test (run the existing end-to-end check before touching anything) and git checkpoints, per the Anthropic harness pattern.

### Gaps
- No rigorous study of AI agents on game projects specifically; game evidence is anecdotal blog posts and vendor material.
- No primary source quantifying how often agents break previously working game systems.
- The METR Feb 2026 update was not read directly; figures conflict across secondary sources.

## 2. Review gates and human-in-the-loop checkpoints for feel, look and sound

### Takeaway
Vendor guidance is explicit that tests and typechecks miss things and that a human signs off on anything irreversible; the only automated aid for "look" found is screenshot-plus-vision checks (catching broken textures/physics, not taste). No source offered an automated method for judging feel or sound, so those remain owner gates.

### Cited Findings
- Running and looking at the app "catches the kind of problem that tests and typechecks miss." Screenshot vs mockup is listed as a valid check. — [Claude Code best practices](https://code.claude.com/docs/en/best-practices)
- Use a reviewer that did not write the code (fresh subagent or second session), reviewing against the spec; tell it to "skip style" because "A reviewer that's asked to find problems will always find *something*" and fixing every finding adds needless abstraction. — [Claude Code best practices](https://code.claude.com/docs/en/best-practices)
- Rules that must always hold belong in deterministic hooks/deny rules, not CLAUDE.md: "If something has to happen every time, make it a hook... CLAUDE.md is for guidelines, and Claude is allowed to decide a guideline doesn't apply." A Stop hook can refuse to let the agent finish until a check passes. — [Claude Code best practices](https://code.claude.com/docs/en/best-practices)
- Unattended runs: the parts that stay with the human are "starting it, deciding what 'done' means this time, and approving the merge at the end." — [Claude Code best practices](https://code.claude.com/docs/en/best-practices)
- Agents mark features done after unit-level checks that miss end-to-end failures; mitigation is testing "as a human user would." — [Anthropic harness article](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Godogen's visual QA uses a vision model on in-game screenshots to detect missing textures or broken physics — i.e., defect detection, not aesthetic judgement. — [GIGAZINE on Godogen](https://gigazine.net/gsc_news/en/20260317-godogen/)
- Players scrutinise small visual inconsistencies; in the Shrine's Legacy case, Steam reviewers picked apart slight abnormalities in character art amid AI accusations (developers denied AI use). — [Outlook Respawn](https://respawn.outlookindia.com/gaming/gaming-news/shrines-legacy-devs-deny-ai-slop-chatgpt-rumors) (search summary)
- Vapor World replaced in-engine cutscenes with AI-generated ones and launched at 36% approval on 64 reviews; commentary suggests players object to "visible shortcuts" rather than tools. — [Everything Edinburgh](https://everythingedinburgh.com/games/news/vapor-world-steam-ai-cutscene-backlash/) (search summary)

### Inferences
- A practical gate structure for a solo Godot dev: (a) automated gate the agent must pass itself (headless tests, scene load, no errors, scripted screenshot capture); (b) independent reviewer agent against the spec, correctness only; (c) owner gate for feel/look/sound using the agent's evidence (screenshots, short clips, a scripted playtest route) before merge. Only (c) can approve "it feels right."
- Make the owner gate cheap: the agent should hand over a fixed set of comparison shots (same camera positions as the reference/golden shots) and a list of what to try in-game, so review takes minutes.
- Treat a failed owner review as outranking any green test, consistent with the "evidence over claims" guidance.

### Gaps
- No source found on structured, repeatable human review of game feel (input latency, hit-stop, camera) in AI-assisted pipelines; nor on AI-assisted audio QA.
- No published metric for whether vision-model screenshot QA catches style drift.

## 3. Reference-driven assets and AI-assisted 3D/texture tools (2025-2026) and their limits

### Takeaway
2025-2026 image-to-3D tools (Meshy, Tripo, Hunyuan3D, Rodin) can produce usable starting meshes, but every source including vendors says cleanup (retopology, UV checks, rigging, scale) is still required, and the strongest quality claims come from vendor pages. Consistency comes from a defined style and per-asset human checks against it; no source documented a reference-sheet method that reliably prevents drift.

### Cited Findings
- Vendor guides commonly name Tripo for characters and Meshy for props; a Jan 2026 Meshy 5 write-up says auto-remesh now gives quad-dominant output with mostly clean UVs (implying earlier versions were weaker). Vendor sources say even "game-ready" output "needs some tweaking," and UV inspection should check overlap, stretching, padding and texel proportion. — [3D AI Studio guide (vendor)](https://www.3daistudio.com/3d-generator-ai-comparison-alternatives-guide/best-3d-generation-tools-2026/10-ai-3d-tools-game-devs-playable-assets-2026); [WaveSpeed guide (vendor)](https://wavespeed.ai/blog/3d-model-access/best-ai-tools-for-3d-game-assets/)
- Hunyuan3D offers a retopology + UV workflow (Polygen) — [Comfy.org workflow listing](https://www.comfy.org/workflows/api_hunyuan3d_retopo_uv-0aaa72d92aaa); but the Hunyuan3D 2.1 repository is reported to carry Tencent's non-commercial licence, so commercial use must be checked per version. — [AI Indigo review](https://aiindigo.com/blog/comprehensive-review-hunyuan3d-2-1-in-2026) (secondary)
- Godogen pipeline: Gemini for 2D art/textures, Tripo3D to turn chosen images into 3D models — i.e., image-first (reference-first) then 3D. — [GIGAZINE on Godogen](https://gigazine.net/gsc_news/en/20260317-godogen/)
- Claude Code guidance: paste a screenshot/design image into the prompt and compare output to the mockup — a reference-driven loop for UI/visuals. — [Claude Code best practices](https://code.claude.com/docs/en/best-practices)
- Vendor advice (SpriteCook, sells AI art tools): avoid generic AI-looking output by committing to a real, consistent style and checking every asset by eye; coherent art "reads as a finished game, not a tech demo." — [SpriteCook blog (vendor)](https://www.spritecook.ai/blog/is-ai-art-ok-in-indie-games)
- GDC 2025 survey respondents list "poor quality of generative AI content" among top concerns. — [Game Developer](https://www.gamedeveloper.com/business/gdc-2025-state-of-the-game-industry-devs-weigh-in-on-layoffs-ai-and-more)

### Inferences
- For a stylised anime 3D game, the safest pattern is: owner-approved mood board and character/prop reference sheets; one or two hand-finished "golden" assets per category (one character, one prop, one terrain material) that define poly budget, texel density, palette and shading; every new asset reviewed side-by-side with the golden asset under the same lighting and camera before import.
- AI 3D generators are best treated as blockout/base-mesh sources for props and environment pieces, with retopo/UV/scale fixes in Blender; hero characters still need human-driven modelling and rigging.
- Run any generator on a few of the project's own assets and measure triangles, UV overlap and Godot import before adopting it — vendor claims are not evidence.

### Gaps
- No independent head-to-head test of Meshy/Tripo/Hunyuan3D/Rodin on topology, UVs or rigging was found; all comparisons were vendor-affiliated.
- No primary source on mood-board/golden-asset practice specifically in AI-assisted pipelines; the golden-asset recommendation above is inference.
- No data on how well AI generators hold an anime/cel-shaded style across a large asset set.

## 4. Agent instructions and specs: detail level, contents, avoiding drift

### Takeaway
Keep standing instructions short and limited to what the agent cannot discover from the repo (exact test commands, misleading code areas, decisions not in code); put per-task detail in a spec with a definition of done; move zero-exception rules into hooks; and restart with a better prompt rather than piling on corrections.

### Cited Findings
- CLAUDE.md is loaded every session and "every line in it takes a little of Claude's attention on every task," so keep it to: how to confirm work (exact test commands), places where code is misleading, and decisions not in the repo. Area-specific rules go in path-scoped rules files; long procedures go in skills, which load only when needed. — [Claude Code best practices](https://code.claude.com/docs/en/best-practices)
- "If you keep adding emphasis to a CLAUDE.md line and Claude still misses it, that's a sign the line belongs in a hook"; adding IMPORTANT usually fails because the file is too long or the rule needs enforcement. Keep enforced hooks few: at "forty of them, most are probably preferences." — [Claude Code best practices](https://code.claude.com/docs/en/best-practices)
- Specific prompts: name the file, describe the symptom, say what "fixed" looks like, point at an existing pattern to follow, and state constraints (e.g., "no new libraries"). When unsure, have the agent interview you and write SPEC.md, then build from it in a fresh session; the spec is also what the reviewer checks against. — [Claude Code best practices](https://code.claude.com/docs/en/best-practices)
- Long-run drift control: a comprehensive feature list where each item starts failing, a progress file, git commits, and a startup routine that re-reads state. — [Anthropic harness article](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Contradictory design docs caused a Godot movement bug; pointing Claude at the correct doc fixed it. A single consistent source of truth mattered more than short prompts. — [dev.to RTS experiment](https://dev.to/datadeer/part-1-building-an-rts-in-godot-what-if-claude-writes-all-code-49f9) (anecdotal)
- Godogen supplies the agent a curated GDScript reference and Godot class docs to counter the model's weak GDScript knowledge. — [GIGAZINE on Godogen](https://gigazine.net/gsc_news/en/20260317-godogen/)

### Inferences
- Each build task should carry: goal in one line; acceptance criteria phrased as checkable items (including "owner must see X in-game"); the files/patterns to follow; explicit non-goals; the reference image/golden asset for any visual; and the evidence to return (test output, screenshots from fixed cameras).
- Version-specific API notes for Godot 4.x (the project's exact version) are worth keeping in a skill/reference file, since models' engine knowledge lags.
- Drift across sessions is best fought with state files the agent must re-read (status, feature list, decisions) rather than longer instructions.

### Gaps
- No controlled study on optimal spec length for agents; guidance is vendor best practice plus anecdote.

## 5. Licensing and consistency risks of AI-generated assets

### Takeaway
In the US, purely AI-generated output is not copyrightable and prompts alone do not establish authorship; human selection, arrangement and modification can be protected. Steam (since Jan 2026) requires disclosure only of AI content players consume, exempting dev tools like coding assistants. Tool licences vary (e.g., Hunyuan3D non-commercial terms), and players react strongly to visible or inconsistent AI art.

### Cited Findings
- US Copyright Office, Part 2 (29 Jan 2025): solely AI-generated material is not copyrightable; prompts alone do not give sufficient control under current technology; human-authored inputs perceptible in output, and human selection/coordination/arrangement or modification of AI output, may be protected; case-by-case. — [Copyright Alliance summary](https://copyrightalliance.org/ai-report-part-2-copyrightability/); [IPWatchdog](https://ipwatchdog.com/2025/01/29/part-two-copyright-office-ai-report-says-creative-prompting-doesnt-constitute-authorship/) (primary report not read)
- Steam Jan 2026 rewrite: disclosure applies to AI content users consume; internal efficiency/dev tools (e.g., GitHub Copilot) exempt; pre-generated vs live-generated categories retained; players can report AI content via the overlay. — [Notebookcheck](https://www.notebookcheck.net/Steam-updates-AI-disclosure-form-requiring-developers-to-report-visible-and-in-game-AI-but-not-background-tools.1206103.0.html); [GIGAZINE](https://gigazine.net/gsc_news/en/20260120-steam-updates-ai-disclosure-guidelines) (secondary; Steamworks text not read)
- Hunyuan3D 2.1 reportedly under a Tencent non-commercial licence — check exact version terms before shipping. — [AI Indigo](https://aiindigo.com/blog/comprehensive-review-hunyuan3d-2-1-in-2026) (secondary)
- Backlash cases: FragPunk faced backlash over undisclosed AI art — [GSMGoTech](https://www.gsmgotech.com/2025/03/new-hit-fps-fragpunk-faces-backlash.html); human-made work also gets accused (an indie dev's AI-voice accusation was his wife's voice) — [Dexerto](https://www.dexerto.com/gaming/indie-dev-accused-of-using-ai-voice-acting-in-steam-game-reveals-it-was-actually-his-wife-3410085/); Vapor World AI cutscenes at 36% approval — [Everything Edinburgh](https://everythingedinburgh.com/games/news/vapor-world-steam-ai-cutscene-backlash/) (all search summaries)
- GDC 2025 survey concerns include "intellectual property theft" and poor AI content quality. — [Game Developer](https://www.gamedeveloper.com/business/gdc-2025-state-of-the-game-industry-devs-weigh-in-on-layoffs-ai-and-more)

### Inferences
- Log every AI-generated asset like an outside asset: tool, version, licence/terms at time of use, prompt/reference inputs, and what human modification was done. This supports both Steam disclosure and any authorship claim.
- Prefer AI output as an intermediate that is substantially reworked by hand for shipped hero assets; ship-as-generated assets carry both copyright weakness and consistency/backlash risk.
- AI coding assistance itself does not require Steam disclosure under the 2026 wording, but AI-generated art, voice, or text in the shipped game does.

### Gaps
- Non-US law (EU, UK, Japan) not researched.
- Training-data infringement risk (USCO Part 3, litigation outcomes) not covered here.
- Exact current Steamworks Content Survey wording not verified from the primary page.
