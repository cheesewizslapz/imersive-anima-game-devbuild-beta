# Raw research notes for report 6: Talking weapons and game roadmap

Unedited notes from the research helpers, saved so the sources and extra findings are kept. The polished report is `research/2026-10-11-game-design-6-roadmap-talking-weapons.md`. Treat everything here as notes, not conclusions.


---

## NOTES FILE: banter_dialogue_systems_voice.md

# Dynamic banter, bark systems, comedy delivery, voice/audio options, ratings and AI ethics for a solo dev

Scope notes: about 27 tool calls. Search results were mostly link lists, so facts come from pages fetched. Several fetched pages were thin (the Emily Short blog on Ruskin's talk, the ScreenHub Hades piece), so internal mechanics of Valve's and Supergiant's systems are only partly sourced. Anything marked "my estimate" or "my recall" is NOT sourced and should be treated as unconfirmed. No game scripts or jokes are reproduced. Pricing and policy items are time-sensitive; flagged "may change". The two background files (npc_life_and_team_building.md, Always something to do activity ideas.md) were only grepped for overlap, not redone; the NPC file already covers Dragon Age Inquisition banter silently failing and AI-NPC candidates (Convai, Inworld, NVIDIA ACE) and cost/latency framing, so those are not repeated here.

Plain-English glossary used below: "bark" = a short spoken reaction line; "fact/blackboard" = a named value the game remembers (e.g. "times_fell_in_lava = 3"); "criteria" = conditions a line needs; "cooldown" = a wait time before something can happen again; "ducking" = automatically turning other sounds down while a voice plays.

## Q1. What is the smallest dynamic-banter system that avoids repeats and feels reactive, and how is it implemented in Godot?

### Takeaway
The proven core is: (1) the game keeps a table of remembered facts, (2) each line has a list of conditions, (3) the system picks the most specific line whose conditions all pass, and (4) a played-history plus cooldowns stop repeats. Valve's Left 4 Dead system and Supergiant's Hades both work this way in spirit; a minimal version is a few hundred lines of GDScript plus a spreadsheet, and no heavy plugin is required.

### Cited Findings
- Valve (Elan Ruskin, GDC 2012, "AI-driven Dynamic Dialog through Fuzzy Pattern Matching"): hundreds of facts about the game world are matched against a database of thousands of possible lines to find the best fit; one uniform mechanism stores facts so characters can remember past events; special cases take priority and the system falls back to more general lines; the same approach can pick scripts, behaviours or animations; writers can add special cases, running gags and new tracked facts without programmer changes. — [GDC Vault listing](https://www.gdcvault.com/play/1015528/AI-driven-Dynamic-Dialog-through)
- Same talk, secondary summary: rules are prioritized, the most specific applicable rule wins and broader rules act as fallback; conversations can be interrupted (e.g. a speaker comes under attack); the post gives no detail on anti-repetition or scale numbers. — [Emily Short blog](https://emshort.blog/2012/03/16/gdc-2012-talk-on-dynamic-dialogue/)
- Hades: script of more than 300,000 words; when the hero starts a conversation the game picks randomly from available topics and removes the chosen one from the pool, so it will not repeat until all others have played. — [DTF summary of the Hades narrative system](https://dtf.ru/gamedev/280662) (Russian-language third-party write-up of the GDC talk; secondary source)
- Hades: two kinds of lines, "any time" lines and context lines (conditioned on e.g. weapon carried, how the hero died last time, relationship with a character); every line has a priority so that when something important happens the relevant character reacts first; long conversations are split into parts and resume in order, continuing only if nothing more important is pending. — [DTF](https://dtf.ru/gamedev/280662)
- Hades writing approach: characters comment on small details of what the player is doing (weapon choice, supplies); because players see the same bosses repeatedly, characters acknowledge the repeat cycle. Writer worked with audio director from the start. — [ScreenHub interview](https://www.screenhub.com.au/news-article/features/digital/jini-maxwell/hades-greg-kasavin-breaks-down-supergiants-unique-approach-to-narrative-262459)
- Hades scale: over 21,000 voiced lines; Zagreus about 8,500 (almost half); Hades about 1,600 unique; Tisiphone 190; Charon 120; Hypnos 75 unique responses to cause of death. Supergiant says counts are approximate. — [Nintendo Wire](https://nintendowire.com/news/2020/12/30/hades-has-over-300000-words-of-voiced-dialogue-heres-a-handy-breakdown-of-who-speaks-most-and-least/)
- Practical bark rules from a developer-tooling article (single source; example numbers, not a standard): per-category cooldowns of roughly 1-2 s for damage confirms, 5-10 s for "enemy spotted", 12-20 s for ambient remarks, 25-40 s for lore/flavour; urgency scores (e.g. grenade 100, flanking 80, contact 60, banter 10) with highest first; low-priority lines may backfill after about 600-900 ms only if still relevant; reserve a slot that ambient chatter cannot take; remember the last 3-5 bark IDs per speaker; stagger group speakers by roughly 700-1000 ms; extend non-critical cooldowns during exposition. The article defines no global rate cap, so add one yourself. — [PulseGeek](https://pulsegeek.com/articles/dialogue-barks-timing-and-cooldown-best-practices/)
- Bark writing guidance: write several variants per trigger (5-10 alternatives with the same information and tone, drafting a few dozen then cutting); frame barks as fragments of longer thoughts or overheard banter so repeats feel natural; keep repeated barks subtle. — [How To Write A Game (Substack)](https://howtowriteagame.substack.com/p/how-to-write-video-game-barks); [Game Developer](https://gamedeveloper.com/design/adding-life-to-worlds-with-dialogue-barks)
- Godot has audio buses with volume control, effects (including compressor sidechain) and ducking described in its stable docs (page text was only partially retrievable). — [Godot docs: Audio buses](https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html)

### Inferences
- Minimal system design (my design, assembled from the sourced pattern above):
  - Data row per line: `id, speaker, trigger_event, conditions (tags/facts), priority, weight, once_only, cooldown_s, group_cooldown, text, audio_file`.
  - Runtime: an event (e.g. "player_died", "entered_cave") arrives with a snapshot of facts; filter rows by trigger and conditions; keep only the highest-priority tier; among those prefer the one with the most conditions (most specific); remove lines in cooldown or recently played; pick by weight; record played-time and bump counters.
  - State: one Dictionary of facts (counters, flags, "last_seen" timestamps) saved with the game; one Dictionary of per-line play history.
  - Godot implementation: a single autoload (global) script, line table loaded from CSV/JSON/Resource; a speaker queue so only one voice plays at once; a signal-based event bus so gameplay code just emits "event, facts" and never knows about dialogue.
- Memory flags give "callbacks" (a character remembers the player did something) for almost no extra code: set a fact when the event happens, add it as a condition to a later line.
- Specific-beats-general matching means writers can add a rare, funnier special-case line without touching the generic ones, which is the main reason Valve's approach scales.
- The Hades "remove from pool until all heard" behaviour is a shuffle-bag (shuffled deck) and is the cheapest anti-repeat tool.

### Gaps
- The actual rule format, scoring formula, and tuning numbers from Valve's talk were not retrievable (only the abstract); the slides/video were not fetched.
- Hades' exact data structures (field names, how priority ties break) were not found in a primary source; GDC Vault "Breathing Life into Greek Myth" exists but its content was not fetched.
- No primary sources fetched for Mass Effect/Dragon Age banter internals, Firewatch, Borderlands, or Portal. From my recall only (unverified): Firewatch uses a dialogue-choice system with timed responses; Portal's GLaDOS lines are largely scripted and triggered by progress. Treat as unconfirmed.
- No Godot-specific community write-up of a rule-matching bark system was found within budget.

## Q2. How many lines/recordings does a constantly-talking companion cost, and what are the cheapest voice routes?

### Takeaway
Hades shows scale at the top end (about 8,500 lines for its lead alone), but a solo dev can get a constant-talking feel with far less by making most lines short, tag-driven and reusable across situations. Cheapest routes are text with sound blips, then amateur/remote talent or one performer playing several roles; synthetic voice is cheapest per line but carries disclosure, licensing and ethics overhead.

### Cited Findings
- Hades line counts: lead about 8,500; major boss/god characters in the low thousands down to roughly 75-190 for minor characters. — [Nintendo Wire](https://nintendowire.com/news/2020/12/30/hades-has-over-300000-words-of-voiced-dialogue-heres-a-handy-breakdown-of-who-speaks-most-and-least/)
- Voice-actor rates (one vendor blog; secondary and promotional; figures not verifiable from the page, may change): non-broadcast voiceover averages $350-750 per finished hour in 2026; SAG-AFTRA interactive scale quoted at $957.50 per up-to-4-hour session; non-union indie game rates quoted at $300-600 per session; most work is recorded at home studios; agent commissions typically 10-20%. The page gives no per-line or per-word game rate. — [VoxBooster](https://voxbooster.com/blog/voiceover-rates-statistics-2026/)
- ElevenLabs plan table (third-party competitor blog dated 2026-09-28; may change; check the vendor's page): Free $0 / 10,000 credits, no commercial license; Starter $6 / 30,000; Creator $22 / 121,000; Pro $99 / 600,000; Scale $299 / 1,800,000; Business $990 / 6,000,000; paid plans include commercial use; about one credit per character on the basic model, varying by model. Same article notes nuances around cloned voices, redistribution and disclosure. — [Smallest.ai blog](https://smallest.ai/blog/elevenlabs-pricing-plans-cost-what-you-get-in-2026)
- Other AI voice vendors mentioned in the background file: Inworld TTS cited at about $5-25 per million characters depending on tier; Convai Indie plan cited at $29/month for 3,000 interactions. — [Cinevva guide, via existing notes](https://app.cinevva.com/guides/ai-npcs-dialogue)

### Inferences
- Line-count planning (my estimate, not sourced): for a "never silent" feel, count lines by trigger type rather than by minutes. Rough solo-dev target per companion: 15-25 trigger types x 6-10 variants = about 100-250 short barks, plus 20-40 special-case/callback lines and a few dozen pair-banter lines per designated partner. That is about 150-400 lines per companion; at 3-6 seconds each, that is roughly 10-30 minutes of finished audio, which at the quoted $350-750 per finished hour is on the order of $100-$400 in talent cost plus editing, but real quotes differ widely (per-session pricing, minimums, revisions).
- Cost-saving levers: one performer voicing several characters with pitch/effect treatment; short reusable interjections (grunts, laughs, "ha", sighs) used across many situations; a fixed small catalogue of recordable "reaction shells" with text-only detail (voice says a short reaction, a subtitle supplies the specific joke); recording in batches to avoid per-session minimums.
- Cheapest first test: ship text + blips for everything, record voice only for the highest-frequency 20-30 lines, and measure which barks players actually hear most (log play counts) before paying for more.
- AI voice costs mere cents per line but see Q6/Q7 for disclosure and ethics.

### Gaps
- No primary-source per-line or per-word game voice rates found; the quoted rates are from a promotional blog.
- No pricing page fetched for any AI voice vendor besides the third-party ElevenLabs summary; no confirmed pricing for PlayHT, Azure/Google/Amazon TTS, Coqui-style open-source voices, or local TTS (Piper etc.). Licence terms for open-weight TTS models not checked.
- Union terms for indie/non-union use were not confirmed beyond the rate quote above.

## Q3. How do you keep chatter fun rather than annoying (cooldowns, volume, player control)?

### Takeaway
Use a global speaking budget, per-category cooldowns, a priority queue that lets important lines interrupt chatter, ducking of music/effects under voice, and a player-facing "chatter level" setting. Subtitles and options for hearing- and sound-sensitive players are part of the same design.

### Cited Findings
- Per-category cooldown scale, priority/urgency scores, reserved slots, group staggering, repeat memory of 3-5 recent IDs, and quiet-mode cooldown extension are listed in the PulseGeek article (example numbers from one source). — [PulseGeek](https://pulsegeek.com/articles/dialogue-barks-timing-and-cooldown-best-practices/)
- Valve's design goal that dialog can be interrupted when a character comes under attack supports interruptible chatter. — [Emily Short blog](https://emshort.blog/2012/03/16/gdc-2012-talk-on-dynamic-dialogue/)
- Hades lets conversations be skipped past and resume later in order only when nothing more important is pending, so chatter yields to events. — [DTF](https://dtf.ru/gamedev/280662)
- Godot audio buses support separate volumes per bus, effects such as compressor sidechain and "ducking", and setting bus volume from script, which covers a voice bus plus music/effects buses and a player slider. — [Godot docs](https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html)
- Barks that repeat should stay subtle; framing them as overheard fragments helps. — [Game Developer](https://gamedeveloper.com/design/adding-life-to-worlds-with-dialogue-barks)

### Inferences
- Suggested control set (my design): a "Chatter" setting with levels such as Off / Rare / Normal / Chatty that multiplies cooldowns (e.g. x3 / x1.5 / x1 / x0.6); a separate "Banter between companions" toggle; a "no talking while I'm in a fight/boss/menu" rule enforced by priority; a global minimum gap between any two non-critical lines (e.g. 4-8 seconds, tune by play).
- Pacing: a "silence is a feature" rule (some trigger types fire at most once per scene) keeps the best jokes from wearing out; a once-only flag on callbacks keeps them special.
- Comedy lines tend to wear out faster than informational ones; give jokes lower repeat tolerance and longer cooldowns than functional barks (my design assumption).
- Duck music about 3-6 dB while a voice line plays, with a short attack/release, so voice stays intelligible without pumping (my estimate, tune by ear).
- Measure: log which barks were heard, how often the player muted/lowered chatter, and whether they happened during fights; adjust.

### Gaps
- No fetched source on player studies of bark annoyance or on recommended global rates; numbers above are design heuristics.
- The Godot ducking page text came back only as a summary; exact node names/steps (e.g. AudioEffectCompressor sidechain setup) should be checked in the live docs.
- Accessibility sources (Game Accessibility Guidelines, Xbox Accessibility Guidelines) were not fetched; subtitle sizing/contrast/speaker-label recommendations are unsourced here. From my recall (unverified): speaker names in subtitles, adjustable size and background opacity, and separate volume sliders for voice/music/effects are widely recommended.

## Q4. How do you write comedy and personality consistently, and author content cheaply into Godot-friendly data?

### Takeaway
Treat each companion as a small data sheet (voice rules, running gags, what they never say) and a set of tagged line pools; keep content in spreadsheets exported to CSV/JSON and load it in Godot. Existing Godot dialogue add-ons are MIT-licensed and exist for Godot 4, but a bark system needs only tables, not a full branching-dialogue tool.

### Cited Findings
- Valve's design lets writers add running gags and new tracked facts themselves without programmers. — [GDC Vault listing](https://www.gdcvault.com/play/1015528/AI-driven-Dynamic-Dialog-through)
- For each speaking character, think about speaking style, background in the situation and feelings about it; even minor characters benefit, and a greeting can reveal personality or lore. Organise barks by trigger, the information given, the speaker and the tone. — [How To Write A Game](https://howtowriteagame.substack.com/p/how-to-write-video-game-barks)
- Layer different personalities onto the same job so a group does not sound uniform; keep speech quirks light. — [Game Developer](https://gamedeveloper.com/design/adding-life-to-worlds-with-dialogue-barks)
- Hades: Kasavin focused on giving each character a clear personality and interests that shape what they comment on; characters acknowledge the repeat nature of runs. — [ScreenHub](https://www.screenhub.com.au/news-article/features/digital/jini-maxwell/hades-greg-kasavin-breaks-down-supergiants-unique-approach-to-narrative-262459)
- Dialogue Manager (Godot add-on by Nathan Hoad): README says Godot 4.6 or later, MIT licence, described as a stateless branching dialogue editor/runtime with docs for conditions and mutations and translations. Randomization/once-only support was not confirmed from the README page. — [GitHub: nathanhoad/godot_dialogue_manager](https://github.com/nathanhoad/godot_dialogue_manager)
- Dialogic (Godot add-on): README says at least Godot 4.5, MIT licence, aimed at dialogues, visual novels and RPGs with a character manager; a separate 1.x branch for Godot 3. Latest release not shown. — [GitHub: dialogic-godot/dialogic](https://github.com/dialogic-godot/dialogic)

### Inferences
- Character voice sheet (one page each, my suggested template): core attitude in one sentence; 3 things they always notice; 3 things they never say; vocabulary/rhythm rules (sentence length, favourite words, punctuation style); how they insult vs how they praise; their running gags (max 2-3, each with an escalation ladder of 4-6 stages tied to a counter fact); who they like/dislike among companions.
- Running gags as systems: a counter fact plus tiered lines (first occurrence, repeat, milestone, subversion after N times) gives escalation and callback with no extra engine features; use once-only on the payoff line.
- Comedy consistency: keep the same joke structure per character (e.g. deadpan understatement vs eager overstatement) and vary topics; test by reading lines with names removed and checking whether the speaker is still identifiable.
- Cheap authoring pipeline (my design): Google Sheets or CSV, one row per line with the fields from Q1; export CSV; Godot loads via FileAccess/CSV parsing or a one-time script converting to Resource files; localisation via Godot's built-in translation CSV is possible later (my recall; verify). Writers (or you) never touch code to add lines.
- Plugin shortlist (candidates only; not endorsed or installed): Dialogue Manager (MIT, Godot 4.6+), Dialogic (MIT, Godot 4.5+). Others to check if wanted: Yarn Spinner for Godot, Ink-based Godot integrations, Godot's own CSV translation system — none verified here for licence or Godot version.
- For a bark system specifically, a plain table plus about 200-400 lines of GDScript is likely simpler than adapting a branching-dialogue add-on; plugins become useful for full cutscene-style conversations.

### Gaps
- Licence and Godot-version for Yarn Spinner for Godot, Ink integrations, and other candidates were not verified (search results did not return usable pages).
- No sourced information on Mass Effect/Dragon Age banter authoring methods, or Borderlands-style quip data design.
- No sourced character-voice-guide examples from games beyond the general tips above.

## Q5. What do ratings and stores require for mature or vulgar humor?

### Takeaway
Vulgar humor is allowed and normal; the work is accurate self-disclosure. Steam asks you to complete a content survey that generates regional ratings and a separate mature-content disclosure; ESRB has dedicated descriptors for crude humor, language and sexual content. General information only, not legal advice.

### Cited Findings
- ESRB categories: Everyone 10+ may include mild language and minimal suggestive themes; Teen may include crude humor, suggestive themes and infrequent strong language; Mature 17+ may include sexual content and/or strong language; Adults Only 18+ for adult content. Descriptors include Language, Strong Language, Crude Humor ("bathroom" humor and vulgar antics), Mature Humor (adult humour including sexual references), Comic Mischief, Suggestive Themes, Sexual Themes, Sexual Content. Descriptors are applied relative to the rating category. — [ESRB ratings guide](https://www.esrb.org/ratings/ratings-guide/)
- Steam content survey has three parts: General Content (completing it generates ratings for several regional boards shown on the store page; existing official ratings can also be entered), Mature Content (disclose mature material; answers drive matching to customer preferences), and Generative AI Content. You must disclose all adult content in your builds, even if not accessible or presented in the product; products must follow Steam content rules whether or not disclosed; some answers cannot be edited after approval without contacting support. Page gives no specific coverage of strong-language or humour categories. — [Steamworks: Content Survey](https://partner.steamgames.com/doc/gettingstarted/contentsurvey)
- IARC is the shared rating-questionnaire system behind several storefronts; Xbox developer docs and press materials reference IARC, and the Japanese PlayStation Store accepts IARC ratings (2022). — [Xbox docs XR-017](https://devdocs.xbox.com/publishing/certification/xr/xr-017); [Automaton](https://automaton-media.com/en/news/20220310-10418/)
- A legal-summary blog states that AI content is not exempt from the ratings process and should be disclosed in the ratings questionnaire (secondary source). — [Promise Legal](https://blog.promise.legal/ai-game-assets-copyright-steam-disclosure-2026/)

### Inferences
- Constant profanity from companions is the factor most likely to push a rating up (frequency matters; "mild" signals low frequency/intensity per ESRB wording). A setting that lets the player lower profanity does not obviously change the rating of the shipped content: the survey requires disclosing content that exists in the build, so rate based on the maximum content shipped.
- A "clean mode" switch with alternate lines is optional extra writing, but adds line count; designing profanity as swappable words in a tag layer (my design) keeps cost low.
- Practical step: draft a content list (strongest language, sexual references, drug/alcohol references, slurs policy) before locking scripts, since re-rating after changes costs time.

### Gaps
- PEGI descriptor definitions, PEGI/USK/CERO specifics, and PEGI's treatment of bad language were not fetched. Console platforms' (Nintendo, PlayStation, Xbox) mature-content or humour policies not verified.
- Steam's broader content rules (what is prohibited, adult-only handling) were not retrieved; a Steam rules page and forum results appeared in search but were not read.
- Whether an age-gate / "adult only" store tag applies to crude humour alone was not confirmed; it likely does not by itself (my inference).

## Q6. Voice options, platform disclosure rules, and union/AI policy (AI voice specifically)

### Takeaway
Steam requires disclosing AI-generated content that ships in or is generated during the game, and for live-generated content requires guardrails; Google Play and Apple impose further rules for mobile; SAG-AFTRA's 2025 video game agreement requires specific consent and minimum rates for digital replicas of identifiable performers. A synthetic voice that does not imitate a real person sits outside the replica rules but not outside disclosure rules.

### Cited Findings
- Steam: developers must disclose generative AI used to make content that appears in the game, store page or marketing, and AI content generated during gameplay; disclosures appear in an "AI Generated Content Disclosure" store section; AI-powered development tools such as code helpers do not require disclosure. — [VGC](https://videogameschronicle.com/news/valve-has-significantly-rewritten-steams-rules-for-how-developers-much-disclose-ai-use)
- January 2026 revision was the first since the 2024 rules; development-tool use is no longer disclosed; a single checkbox now specifies which assets are AI-generated and whether players interact with them; reported as not enforced by Valve moderation (voluntary). — [Gigazine](https://gigazine.net/gsc_news/en/20260120-steam-updates-ai-disclosure-guidelines)
- A legal blog (secondary) says pre-generated content includes voice acting; live-generated content such as AI NPC dialogue requires guardrails against illegal/offensive output and missing guardrails can lead to removal; players can flag suspected AI content via the Steam Overlay. — [Promise Legal](https://blog.promise.legal/ai-game-assets-copyright-steam-disclosure-2026/)
- Steamworks survey page: live-generated content requires describing guardrails against illegal content; Valve does not currently ship live-generated AI adult-only sexual content. — [Steamworks: Content Survey](https://partner.steamgames.com/doc/gettingstarted/contentsurvey)
- Google Play (per legal blog, secondary): since April 15, 2026 user-facing AI text/image/audio/video needs a visible label next to the output; a July 15, 2026 update extended this to third-party AI APIs. Apple (same source): AI content must be clearly identified; sending personal data to third-party AI requires explicit consent naming provider and purpose. — [Promise Legal](https://blog.promise.legal/ai-game-assets-copyright-steam-disclosure-2026/)
- SAG-AFTRA 2025 Interactive Media Agreement: written, specific consent required for Digital Replicas, Independently Created Digital Replicas (ICDRs) and Real-Time Generation; specific minimum rates for Digital Replicas and for Real-Time Generation (amounts not stated in the source); recognizability ("objectively identifiable" as a performer) appears to be the trigger. The source covers only union productions. — [Davis Goldberg (DGLaw)](https://www.dglaw.com/sag-aftras-new-video-game-agreement/)
- Another source quotes a $1,500 minimum for AI voice capture contracts (promotional blog; unverified). — [VoxBooster](https://voxbooster.com/blog/voiceover-rates-statistics-2026/)
- ElevenLabs: free tier excludes commercial use; paid tiers include it, with nuances for voice cloning, redistribution and disclosure of synthetic voice. — [Smallest.ai blog](https://smallest.ai/blog/elevenlabs-pricing-plans-cost-what-you-get-in-2026)

### Inferences
- Candidate voice routes with rough tradeoffs (my analysis; candidates only):
  - Text + blips (Animal Crossing/Undertale style): cheapest, no disclosure issues, zero casting; the character comes through writing and pitch/rhythm of the blip. Works well with high chatter volume because it is less tiring than speech (my view).
  - Short non-verbal/interjection recordings by a hired or amateur actor: low cost, fast to record, reusable.
  - Remote/amateur talent (itch.io/community casting, home studios): cheap, variable quality, needs a signed licence/work-for-hire agreement and a clear usage/credit clause.
  - Professional non-union or union actor: highest quality; union use triggers SAG-AFTRA terms if the signatory route is used.
  - Synthetic (TTS) voice: cheapest per line and quick to revise; requires paid commercial licence, a Steam AI disclosure (voice listed as pre-generated), possible mobile labelling, and sensitivity from players and voice actors. Clone only with documented consent from the actual person.
- Hybrid is likely safest: human voice for the lead lines, text-only for long-tail barks.

### Gaps
- Actual current terms of service of any AI voice vendor (rights to output, cloning consent, redistribution) were not read from primary pages.
- Steam's exact wording for audio/voice under "pre-generated" came via a secondary source; the VGC piece did not address voice specifically.
- PlayStation, Nintendo and Xbox AI-content policies were not checked.
- Epic's CEO publicly criticised Steam's disclosure policy (headline seen in search results) — not read; relevant only to show the policy is contested.

## Q7. Ethics, privacy and legal basics if using AI

### Takeaway
Three separate concerns: (1) copyright, since fully AI-generated output is likely uncopyrightable in the US, (2) consent and fair pay for voices, and (3) privacy/safety for live AI (sending player data to third parties, generating unsafe text). General information only.

### Cited Findings
- US position summarised by a legal blog: content generated entirely by AI is likely not copyrightable; prompts alone are not enough for authorship; substantial human modification and human selection/arrangement may be protectable; practical advice is to assume AI-only assets are unprotected unless you can show meaningful human control. — [Promise Legal](https://blog.promise.legal/ai-game-assets-copyright-steam-disclosure-2026/) (secondary; cites the Copyright Office and Thaler v. Perlmutter)
- SAG-AFTRA consent requirements for replicas, as in Q6. — [DGLaw](https://www.dglaw.com/sag-aftras-new-video-game-agreement/)
- Steam live-generated content: guardrails required; Apple: explicit consent before sending personal data to third-party AI; Google Play: visible AI labels. — [Promise Legal](https://blog.promise.legal/ai-game-assets-copyright-steam-disclosure-2026/); [Steamworks](https://partner.steamgames.com/doc/gettingstarted/contentsurvey)
- Cost and consistency risks of live generation (per-use cost, lore drift, spoilers) and the hybrid pattern of limiting generation to side characters with fixed flags: see background file citing [Cinevva](https://app.cinevva.com/guides/ai-npcs-dialogue).

### Inferences
- Pre-generating AI voice for authored lines (rather than generating text live) removes most safety and privacy exposure: no player data leaves the machine, no unsafe output, and cost is one-time.
- Mocking or imitating a real performer's voice is the highest legal and reputational risk; avoid "sound-alike" prompts.
- If any text or voice is generated live from player input, add a privacy notice, a profanity/safety filter, an off switch, and keep a log policy (my recommendation, not sourced).
- Authored scripts you write yourself remain copyrightable; AI-generated voice recordings of them may have a thinner copyright position (inference from the sources above, uncertain).

### Gaps
- EU AI Act transparency obligations, UK/Canadian rules (user is in Canada per profile context only; not researched) and GDPR/PIPEDA/COPPA specifics were not researched.
- Whether voice actors' union stances on non-union indie AI use have changed in 2026 was not checked.
- NO FAKES Act status (title appeared in a search result) was not verified.

## Source list (all URLs came from searches)
- https://www.gdcvault.com/play/1015528/AI-driven-Dynamic-Dialog-through
- https://emshort.blog/2012/03/16/gdc-2012-talk-on-dynamic-dialogue/
- https://dtf.ru/gamedev/280662
- https://www.screenhub.com.au/news-article/features/digital/jini-maxwell/hades-greg-kasavin-breaks-down-supergiants-unique-approach-to-narrative-262459
- https://nintendowire.com/news/2020/12/30/hades-has-over-300000-words-of-voiced-dialogue-heres-a-handy-breakdown-of-who-speaks-most-and-least/
- https://pulsegeek.com/articles/dialogue-barks-timing-and-cooldown-best-practices/
- https://howtowriteagame.substack.com/p/how-to-write-video-game-barks
- https://gamedeveloper.com/design/adding-life-to-worlds-with-dialogue-barks
- https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html
- https://github.com/nathanhoad/godot_dialogue_manager
- https://github.com/dialogic-godot/dialogic
- https://partner.steamgames.com/doc/gettingstarted/contentsurvey
- https://videogameschronicle.com/news/valve-has-significantly-rewritten-steams-rules-for-how-developers-much-disclose-ai-use
- https://gigazine.net/gsc_news/en/20260120-steam-updates-ai-disclosure-guidelines
- https://blog.promise.legal/ai-game-assets-copyright-steam-disclosure-2026/
- https://www.dglaw.com/sag-aftras-new-video-game-agreement/
- https://www.esrb.org/ratings/ratings-guide/
- https://devdocs.xbox.com/publishing/certification/xr/xr-017
- https://automaton-media.com/en/news/20220310-10418/
- https://smallest.ai/blog/elevenlabs-pricing-plans-cost-what-you-get-in-2026
- https://voxbooster.com/blog/voiceover-rates-statistics-2026/
- https://app.cinevva.com/guides/ai-npcs-dialogue (via existing background notes)


---

## NOTES FILE: combat_perspective_weapon_systems.md

# Combat perspective choices and weapon/companion-ability systems for a solo-dev anime medieval-magic action game (Godot 4.7 + Blender)

Scope note: about 27 tool calls. Search returned titles only (no snippets), so each claim below comes from a page I fetched. Items marked "estimate" are mine, not sourced. Background reports (anime timing, crafting bones) were skimmed for headings only, not redone. Godot 4.7 compatibility is stated per addon where the source says it.

## 1. How much does first-person vs third-person change animation, art and design workload for a solo dev, and which fits an anime-style game with companions best?

### Takeaway
Sourced evidence says first-person needs far less body animation (mostly arms and weapon, no foot planting) but demands precise "feel" tuning, while third-person needs full-body locomotion and attack sets and lets players see their character and outfits. The only dev-written switch story I found (a small indie going first-person to third-person) did it to cut animation work and show customization; the sourced evidence for a companion-driven anime game is thinner and partly inference.

### Cited Findings
- Third-person: the animator works on what the player sees (full-body silhouette read from many angles); first-person: the camera is the player's eyes, so work centers on what the player feels (arms, hands, weapon; body largely unseen) — [Anim.Works, "1st-Person vs 3rd-Person Animation"](https://anim.works/?p=23594)
- Locomotion is heavier in third-person (motion libraries for idle/walk/jog/sprint/strafe/crouch, foot planting, root motion, uneven ground). In first-person it is lighter: arms and weapon must match movement speed and weight, with no foot contacts to manage — [Anim.Works](https://anim.works/?p=23594)
- First-person response to input must feel near-instant (minimise lag); in third-person a few frames of committed motion can feel natural — [Anim.Works](https://anim.works/?p=23594)
- First-person has a fixed field of view, so composition and HUD clearance need extra in-engine iteration; third-person characters must read well from any camera angle — [Anim.Works](https://anim.works/?p=23594)
- Exaggeration: overshoot, big anticipation and follow-through help in third-person; in first-person keep camera bounce, roll and FOV warping restrained or players may feel unwell — [Anim.Works](https://anim.works/?p=23594)
- First-person shadow rigs: if shadows come from a separate simplified mesh, off-screen body parts can be contorted to hit camera-visible poses; one shared geometry set can cause problems later — [Anim.Works](https://anim.works/?p=23594)
- A forum opinion (single user, 2022) argues third-person animation skill is much higher than needed for first-person hands and weapons, so a skilled third-person animator could likely do first-person; the thread lists no detailed pros/cons — [GameDev.net thread 711747](https://gamedev.net/forums/topic/711747-1st-person-vs-3rd-person-animations/)
- Switch case study (Skulls Timber, indie): moved first-person to third-person because one set of animations and models "GREATLY reduces the workload", players can see their customized character (clothing, hair, tattoos) at any time rather than only on death, and they can see enemies approaching from behind. They also had to revise every model and changed art style; no cost figures given. This is a developer claim, not a measured result — [ModDB devlog](https://www.moddb.com/games/skulls-timber/news/switching-to-3rd-person-and-new-graphics-style)
- The reverse direction (third-person to "true" first-person camera) exists as an indie devlog, but the page gives no problems, animation or clipping details (the post lists a related "Cam collision glitch fixed!" entry only) — [itch.io devlog](https://itch.io/devlog/294519/third-to-true-first-person-cam-conversion.amp)
- High on Life (first-person): the talking guns are modeled on RPG party members and act as the player's crew; each gun was built around a gameplay archetype (e.g., fast-firing SMG that is aggressive) with a personality added; the design drew on the simple puppet-like look of the Muppets. The article does not describe gun animation — [Unreal Engine developer interview](https://www.unrealengine.com/en-US/developer-interviews/high-on-life-pushes-the-frontiers-of-comedy-in-video-games)
- High on Life writing cost: because any gun might be equipped, every gun line was written once per each of the four personalities; the narrative director called the dialogue volume "too much. Way too much."; studio grew from about 15 to about 50 developers over production — [Unreal Engine developer interview](https://www.unrealengine.com/en-US/developer-interviews/high-on-life-pushes-the-frontiers-of-comedy-in-video-games)
- High on Life early system: guns levelling their abilities and relationship over time felt too "gamey", so the team tied gun development to the story instead — [Unreal Engine developer interview](https://www.unrealengine.com/en-US/developer-interviews/high-on-life-pushes-the-frontiers-of-comedy-in-video-games)

### Options at a glance (plain English; costs are my estimates, not sourced)
| Option | What it is | Why players like it (source or inference) | Solo-dev cost (estimate) | Risks / lock-ins |
|---|---|---|---|---|
| First-person | Camera = eyes; you see arms and weapon only | Immediacy; talking-gun gimmick sits in your hands (High on Life). Inference | Cheap-to-medium animation (arms/weapon sets, reloads, casts); medium for tuning feel | No visible outfits/cosmetics or full-body anime poses; body-awareness and melee readability weaker; sickness settings needed; changing later means redoing every animation and the rig (Skulls Timber revised all models) |
| Third-person (free camera, lock-on optional) | Camera behind/around full character | Showcases outfits, silhouettes, team members; anime-style posing reads well. Inference | Medium-to-expensive (full-body locomotion + attacks + retargeting) | Camera collision/occlusion, lock-on work; larger animation set per weapon; can mitigate with retargeting libraries (see background report) |
| Over-the-shoulder hybrid | Third-person camera that zooms close for aiming | Shows the character while still allowing precise ranged aim. Inference | Medium; needs both full-body and aim-layer animations | Two camera modes to tune; ranged-only feel gains |
| Switchable first/third | Player toggles perspective | Player choice | Expensive (double animation/readability/hitbox verification). Estimate | Both must be fully playable; usually shipped as a toggle only where one mode is primary |

### Inferences
- For a recruitable team, outfits and anime-style readability, third-person (or over-the-shoulder) fits better than first-person; first-person's cheapest asset is arms-only, but the game would lose visible team/cosmetics unless companions are weapons held in hand (the High on Life model).
- A talking-weapon variant works in either perspective, but in third-person the weapon would need a visible form on the character, adding model work. First-person suits it with less art cost.
- The cheapest low-regret route may be building the combat and ability layer perspective-independent (see section 2) and prototyping with one weapon and one attack set per perspective before committing.

### Gaps
- No sourced postmortem quantifying hours/cost of changing perspective late; only the Skulls Timber developer claim (qualitative).
- No sourced analysis of how anime-style games (cel shading, outlines) are presented in first-person vs third-person; I did not find a fetchable source.
- No source on whether third-person animation is "harder" beyond one forum opinion and one animator blog.

## 2. What combat/ability framework lets one set of data-driven abilities power weapons, spells and companions?

### Takeaway
A Godot-native pattern is available and sourced: each ability is a Resource (name, cost, cooldown, cast time, precondition check, activation) plus one AbilityComponent node per entity that grants, gates and triggers them. A free MIT addon, GodotGAS, copies the Unreal Gameplay Ability System idea (tags, effects, attributes) if more depth is wanted.

### Cited Findings
- Native pattern: ability = `Resource` subclass with exported fields (name, cost, cooldown, cast time), a precondition check and an activate method; designers can balance in the editor without code changes — [Godot ability-system skill page (jame581/godotprompter)](https://www.skills.sh/jame581/godotprompter/ability-system)
- Same source: one `AbilityComponent` node on any entity holds granted abilities, enforces cost and cooldown, and emits signals for activation, failure, cooldown start/finish; abilities can be granted at runtime and triggered by name. The page is truncated and gives no concrete guidance on tags or modifiers — [same](https://www.skills.sh/jame581/godotprompter/ability-system)
- GodotGAS addon: free, MIT, GDScript; Ability System Component, data-driven gameplay effects as Resources, attribute aggregation, hierarchical gameplay tags with queries, pooled gameplay cues for VFX/SFX, event-driven async abilities, editor dashboard; networking with prediction planned, not in v1.1.1. Godot version is inconsistent on the page ("4.7+" in text, minimum 4.6 in metadata) — [Godot store page](https://store.godotengine.org/asset/indiegamedad/godotgas/)
- Another candidate surfaced by search (not fetched): "godot-gameplay-abilities" (asset-library edit page only) — [Godot asset library](https://www.godotengine.org/asset-library/asset/edit/16182); "Forge Gameplay System" also surfaced, unverified — [Godot asset library](https://godotengine.org/asset-library/asset/edit/23937)
- Weapons as Resources: "Simple FPS Weapon System" defines weapons as resources managed by a weapon manager, with hitscan and projectile shooting, reloading, switching, shared ammo, recoil and bobbing. MIT; listed Godot 4.4, text says 4.4 to 4.7 supported — [Godot asset library](https://godotengine.org/asset-library/asset/edit/19790)
- Melee phases: split attacks into windup, active, recovery; drive with timers; enable hitboxes only in the active phase; define cancel rules as data (arrays/resources); input buffer about 120-180 ms (start near 150), queue depth of one, consumed when fired — [Gamine AI Godot 4 action combat guide, 2026](https://gamineai.com/blog/godot-4-action-combat-vertical-slice-animationtree-input-discipline-small-teams-2026)
- Weapon-companion design at scale: High on Life gun archetype first, personality second; guns also have non-combat abilities; progression tied to story rather than a levelling grind (see section 1 citations) — [Unreal Engine developer interview](https://www.unrealengine.com/en-US/developer-interviews/high-on-life-pushes-the-frontiers-of-comedy-in-video-games)

### Inferences
- A single `AbilityDefinition` Resource (cost type, cooldown, tags like "ranged"/"fire", a list of effect Resources, and a "presentation" reference for animation/VFX) can power weapon alt-fires, spells and familiar skills; the companion is just the grantor of abilities to the player's component. This is design synthesis from the sources above, not a quoted pattern.
- Keep perspective-specific things (muzzle location, aim ray, animation names) out of the ability data; reference them by key. That avoids rebuilds if the camera changes.
- Upgrade/modification trees and crafting links can reuse the crafting-bones idea of tags and properties; modifiers (additive/multiplicative) belong on attributes, not baked into abilities (GodotGAS's attribute aggregation shows the idea). Inference.
- Weapon-wheel / switching UI: no source fetched. Treat as standard UI work, cheap-to-medium (estimate).
- Cooldown vs mana vs ammo: all three can be "cost types" on the same ability definition; no source compares them.

### Gaps
- No source found on spell/weapon switching wheel design specifics, upgrade tree best practice, or relationship-driven weapon progression beyond High on Life's single anecdote.
- Tags/modifier guidance for the native route is unsourced beyond GodotGAS's feature list; I did not read its documentation.
- Enemy design for small teams (archetypes, boss telegraphs, minion waves, arena/boss rooms) was not researched with sources in this pass; only general hit-feedback sources were reached. Flag for a follow-up search.

## 3. What would force a rebuild if perspective or the ability model changes later?

### Takeaway
Perspective is the costliest lock-in: it affects animation sets, rigs, models (first-person arms vs full body), camera, aim, lock-on and UI. The ability model is cheaper to change if abilities are Resources behind one component and presentation is referenced by key.

### Cited Findings
- Perspective switch forced a revision of all models and a style change in one indie game (qualitative, developer account) — [ModDB devlog](https://www.moddb.com/games/skulls-timber/news/switching-to-3rd-person-and-new-graphics-style)
- First-person shadow/mesh setup is a production decision that is hard to fix later if one geometry set is used for both view and shadow — [Anim.Works](https://anim.works/?p=23594)
- Hitbox layers/masks should be documented early in a one-page table; per-swing instance IDs prevent double damage; parent 3D hitboxes to the weapon bone — [Gamine AI](https://gamineai.com/blog/godot-4-action-combat-vertical-slice-animationtree-input-discipline-small-teams-2026)
- Hitbox/hurtbox pattern: hitbox on layer "hitboxes" with mask 0; hurtbox with layer 0 and mask "hitboxes"; receiver handles damage so each character applies its own resistances; enable hitbox collision shape only during the attack animation via AnimationPlayer track. Source shows Area2D; 3D analogue is Area3D (inference) — [GDQuest hitbox/hurtbox](https://gdquest.com/library/hitbox_hurtbox_godot4)

### Inferences
- Rebuild triggers (my list): perspective (rigs, animations, arms models, HUD, aim); hit detection style (hitscan vs projectile vs melee area); animation-driven vs timer-driven hitboxes; whether abilities live in one component or are scattered per weapon; whether companions are in-hand objects or separate characters.
- The cheapest hedge is a perspective-neutral ability/hitbox layer, plus prototyping one attack in the chosen camera.

### Gaps
- No postmortem with hours/costs for late perspective changes.

## 4. Camera, lock-on, aim assist and controller support

### Takeaway
Lock-on has three well-known flavours (hard, soft, camera lock) with trade-offs; aim assist is built from magnetism, centering and friction; and sickness options (FOV slider, bob and shake toggles) should be in the first menu build.

### Cited Findings
- Hard-lock: character and camera turn to the target (Devil May Cry, Bayonetta, Dark Souls, Zelda, Metroid Prime); shows the target, allows strafing, easy directional specials; downside is combat can shrink to distance, so games limit turn/move speed. Soft-lock: auto-faces enemies at close range (Metal Gear Rising, DmC); accurate but unclear which target, directional moves hard. Camera lock: camera fixed, actions unaffected (Metal Gear Rising), close camera lets enemies get behind. Dark Souls praised for combat without lock-on. Author prefers held hard-lock as an optional tool (opinion) — [Critpoints, "Lock-On Styles in Action Games"](https://critpoints.net/2015/05/24/what-is-your-ideal-form-of-lock-on-in-action-games/)
- Zelda's Z-targeting origin: Aonuma said it was inspired by Super Mario 64's problems (search results; not fetched) — [Nintendo Everything](https://nintendoeverything.com/aonuma-explains-the-origins-of-z-targeting/)
- GDC talk "Techniques for Building Aim Assist" (Nick Weihs, Insomniac, Resistance 3): three systems, magnetism, centering and friction, plus camera acceleration and deadzoning. Page is a description only; I did not read the talk — [GDC Vault](https://www.gdcvault.com/play/1017942/Techniques-for-Building-Aim-Assist)
- Accessibility guideline: avoid or provide an option to disable any difference between controller movement and camera movement; camera shake/tilt, bob, and changing where the character looks without input are named causes; combined head bob and weapon bob make some players sick; rated Intermediate — [Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/avoid-or-provide-option-to-disable-any-difference-between-controller-movement-and-camera-movement/)
- Player-side view: offer an FOV slider, head/movement bob toggle (author's most common barrier), frame-rate options, screen shake/distortion controls; offer settings on consoles without config files — [Madeline Miller, "Motion Sickness Accessibility in Video Games"](https://madelinemiller.dev/blog/motion-sickness-accessibility/)

### Inferences
- Third-person lock-on plus magnetism-style soft assist for controller is the standard stack; first-person ranged needs aim assist more than melee. Medium cost (estimate).
- Gameplay interaction with Weihs: the same person who gave the aim-assist talk is credited by Squanch as technical director who took over gun combat design — [Unreal Engine interview](https://www.unrealengine.com/en-US/developer-interviews/high-on-life-pushes-the-frontiers-of-comedy-in-video-games). This may be the same name; I did not verify they are the same person (flag as unconfirmed).

### Gaps
- No Godot-specific lock-on write-up beyond the Souls-Like-Controller listing below.
- No FOV default values or numeric ranges sourced.

## 5. Combat feel ("juice"), hitboxes and AnimationTree in Godot

### Takeaway
Hit-stop, screen shake, particles, impactful sound and enemy reaction are the named ingredients; the sources I reached give no numbers for frame counts or shake strength. AnimationTree should handle locomotion blending with discrete attack states, while a single owner script holds legal transitions.

### Cited Findings
- Juice ingredients: hit-stop (brief freeze), screen shake, particle burst, meaty sound, enemy reaction; the same attack with and without them "can feel like two different combat systems"; no numbers given — [Bugnet, "How to make combat feel good"](https://bugnet.io/blog/how-to-make-combat-feel-good)
- AnimationTree: locomotion blend space; each attack its own discrete state with hard transitions; separate hit-stun branch; legal transitions in one state owner such as a `CombatCoordinator` — [Gamine AI](https://gamineai.com/blog/godot-4-action-combat-vertical-slice-animationtree-input-discipline-small-teams-2026)
- Debug tip: one toggle drawing active hitboxes, state/phase, buffer timestamps — [Gamine AI](https://gamineai.com/blog/godot-4-action-combat-vertical-slice-animationtree-input-discipline-small-teams-2026)
- Other juice and knockback articles surfaced but were not read: [Wayline game feel lesson](https://www.wayline.io/learn/game-feel/1), [Bugnet knockback](https://bugnet.io/blog/how-to-implement-knockback-that-feels-good)

### Inferences
- Hit-stop is cheap (a brief time-scale drop or animation pause) and gives high feel return; stepped anime timing (background report) pairs naturally with it. Estimate, unsourced.
- Hitscan (instant ray), projectile (moving body), and melee (Area3D shape on a weapon bone) are the three hit types; the sources give a clear melee pattern and a weapon addon covering hitscan and projectile, but nothing comparing them.

### Gaps
- No tuned numbers (hit-stop frames, shake) from a credible primary source.

## 6. Godot 4.x templates and addons (LIST ONLY; none installed; verify before use)

| Name | Type | Licence | Godot version (as listed) | Notes / source |
|---|---|---|---|---|
| Godot Third Person Controller (Jeh3no) | Third-person movement, aim/shoulder camera, FSM | MIT | 4.4 to 4.7 fully supported; 4.0-4.3 may work (delete `.uid`) | GDScript; walk/run/jump/coyote time/jump buffer; aim and over-shoulder camera — [GitHub](https://github.com/Jeh3no/Godot-Third-Person-Controller/) |
| Snaiel Godot4ThirdPersonCombatPrototype | Third-person combat base (player, combat, enemies, UI, SFX) | MIT | 4.3 | Uses beehave for enemy AI; lock-on not mentioned; AnimationTree not confirmed — [GitHub](https://github.com/Snaiel/Godot4ThirdPersonCombatPrototype) |
| Souls-Like-Controller | Third-person melee: AnimationTree state machine, combos, hit reactions, lock-on, weapon swapping, enemy with AI | MIT | Metadata 4.5; description says built/tested on 4.7 | Enemy shares weapon/hitbox system — [Godot asset library](https://godotengine.org/asset-library/asset/edit/24408) |
| Advanced First Person Controller | First-person FSM controller, modular camera | MIT | 4.4 listed; 4.4-4.7 supported | Crouch/run/dash/slide/wall-run — [Godot asset library](https://godotengine.org/asset-library/asset/edit/23247) |
| Simple FPS Weapon System | Weapon resources, hitscan+projectile, reloading, recoil | MIT | 4.4 listed; 4.4-4.7 supported | — [Godot asset library](https://godotengine.org/asset-library/asset/edit/19790) |
| GodotGAS | Gameplay ability system (tags, effects, attributes, cues) | MIT | Inconsistent on page (4.7+ vs min 4.6) | v1.1.1; no networking — [Godot store](https://store.godotengine.org/asset/indiegamedad/godotgas/) |
| Surfaced, not verified | godot-gameplay-abilities; Forge Gameplay System; Real Controller; Third Person Controller; Thirdperson Controller (.NET) | unknown | unknown | Titles only from asset-library edit pages (e.g., [godot-gameplay-abilities](https://www.godotengine.org/asset-library/asset/edit/16182)) |

Note: the "supports 4.4-4.7" statements are the same boilerplate on several MIT listings from one author, so treat as author claims, not tested by me.

### Inferences
- Reading the Souls-Like-Controller and Snaiel repos is the cheapest way to see AnimationTree + hitbox wiring (study before building).

### Gaps
- No Godot 4.7-specific change check (release notes) performed; any 4.7 behaviour differences for CharacterBody3D/AnimationTree are unconfirmed.
- Licences of art/animation assets in those repos not checked.

## 7. Items not covered in this pass (for the report writer to flag)
- Anime-style presentation in each perspective (cel shading, outlines in first-person), with games that do it well: no sources fetched.
- Spell/weapon wheels, upgrade trees, relationship-linked progression (beyond High on Life), crafting links: only inference from the existing crafting report.
- Enemy archetypes, boss telegraphs, minion waves, arena/boss-room design for the hub-and-bounty loop: not researched; suggest a follow-up search (e.g., GDC talks on telegraphing and enemy roles).
- Games that do each perspective well (beyond the examples named in sources: High on Life; Zelda, Devil May Cry, Bayonetta, Dark Souls, Metroid Prime, Metal Gear Rising for lock-on).

## Sources
- [Anim.Works 1st vs 3rd person](https://anim.works/?p=23594)
- [GameDev.net thread](https://gamedev.net/forums/topic/711747-1st-person-vs-3rd-person-animations/)
- [Skulls Timber devlog](https://www.moddb.com/games/skulls-timber/news/switching-to-3rd-person-and-new-graphics-style)
- [itch.io third to first-person devlog](https://itch.io/devlog/294519/third-to-true-first-person-cam-conversion.amp)
- [Unreal Engine: High on Life interview](https://www.unrealengine.com/en-US/developer-interviews/high-on-life-pushes-the-frontiers-of-comedy-in-video-games)
- [Critpoints lock-on styles](https://critpoints.net/2015/05/24/what-is-your-ideal-form-of-lock-on-in-action-games/)
- [GDC Vault aim assist](https://www.gdcvault.com/play/1017942/Techniques-for-Building-Aim-Assist)
- [Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/avoid-or-provide-option-to-disable-any-difference-between-controller-movement-and-camera-movement/)
- [Madeline Miller motion sickness](https://madelinemiller.dev/blog/motion-sickness-accessibility/)
- [Bugnet combat feel](https://bugnet.io/blog/how-to-make-combat-feel-good)
- [Gamine AI Godot 4 combat slice](https://gamineai.com/blog/godot-4-action-combat-vertical-slice-animationtree-input-discipline-small-teams-2026)
- [GDQuest hitbox/hurtbox](https://gdquest.com/library/hitbox_hurtbox_godot4)
- [Godot ability system skill page](https://www.skills.sh/jame581/godotprompter/ability-system)
- [GodotGAS](https://store.godotengine.org/asset/indiegamedad/godotgas/)
- [Jeh3no third-person controller](https://github.com/Jeh3no/Godot-Third-Person-Controller/)
- [Snaiel combat prototype](https://github.com/Snaiel/Godot4ThirdPersonCombatPrototype)
- Godot asset library listings: [Advanced FPC](https://godotengine.org/asset-library/asset/edit/23247), [Simple FPS Weapon System](https://godotengine.org/asset-library/asset/edit/19790), [Souls-Like-Controller](https://godotengine.org/asset-library/asset/edit/24408)


---

## NOTES FILE: solo_dev_roadmap_method.md

# Solo-dev roadmap method: growing a big game from small integrated slices

Scope note: ~24 tool calls. Search results returned titles only, so every cited claim below comes from a page that was fetched. Pages are mostly blogs and encyclopedia entries, and several fetch summaries were thin. Where I found no source, the item is in Gaps. Stage-gate templates are labelled INFERENCE. Plain-English glossary: "slice" = a thin playable cut through the game; "greybox" = ugly placeholder shapes used to test play; "regression test" = a check that an old feature still works after a new change; "CI" = a robot that runs your checks automatically on every save to the code history.

## Q1. What is the best-evidenced way for a solo dev to grow a big game from tiny integrated slices without rebuilds?

### Takeaway
No source gives a proven formula. The evidence is a convergent pattern: (a) prototype each core system until it is fun and fits the others, (b) cap the prototyping with a timebox, (c) prove the whole loop thinly end to end, and (d) never leave save/UI/testing until the end. One cautionary postmortem says a single polished slice gave false confidence and recommends a broad, ugly "horizontal" pass first. Both views agree on "thin, everything-connected" and disagree on "polished, one level".

### Cited Findings
- A Game Developer article defines the vertical slice as "a playable cross-section of the game's core art, gameplay, and systems" and calls it "the gameplay validation", the proof the game is worth taking into full production. — [Game Developer: What you should take out of pre-production](https://www.gamedeveloper.com/game-platforms/what-you-should-take-out-of-pre-production)
- Same source: do NOT start by building the actual game; break it into core systems and prototype each (sometimes physically/on paper) until its fun is clear and it works with the other systems; stop at the timebox "since prototyping can continue indefinitely"; fixing pipelines in Production costs much more than in Pre-Production; put documentation updates inside the "Definition of Done" (a feature isn't done until its design-doc entry is updated). — [Game Developer](https://www.gamedeveloper.com/game-platforms/what-you-should-take-out-of-pre-production)
- Same source says a strong pre-production does not guarantee success, and says the producer sets the timebox because estimates usually run long. — [Game Developer](https://www.gamedeveloper.com/game-platforms/what-you-should-take-out-of-pre-production)
- Postmortem (Asteroid Base, "Space Janitors", shut down unshipped): a polished one-level vertical slice built over three months "lied" and gave false confidence; positive feedback triggered feature creep (grappling hook, alien pets) whose interdependencies were underestimated; one level was a poor basis to estimate full art/animation/sound/narrative volume; save/load, UI, options, difficulty scaling and testing were left to the end and were buggy; testing only covered the slice level. Their remedy: broad functional prototypes of the whole loop first, "horizontal slices" (all core mechanics in a simplified world) before visual polish, a task/dependency tracker, triple your estimates, keep a development journal. The article ends by promoting the publisher's own journal tool, so treat it as an interested source and a single case. — [Wayline: vertical slices kill indie games](https://www.wayline.io/blog/vertical-slices-kill-indie-games-2024)
- Counter-view from a solo-scoping blog: build one complete path end to end before adding menus/shops/surface area; "a finished thin slice is worth ten unfinished wide ones"; write a one-sentence "worth playing" definition of the smallest version worth releasing and hold every idea against it; "count the tail, not the feature" (each new system brings its own tutorial, edge cases, tests, art); only add a system if it gives existing systems a new output to consume. Done-enough test: the sentence is realised, a stranger can play the whole loop without hitting a wall, and polish isn't being used to delay release. — [SoloDevStack: scope a solo game](https://solodevstack.com/blog/how-to-scope-a-solo-game-so-you-finish-it)
- Valheim (Iron Gate, 5 people at Early Access launch, now 8): "planning ahead helped"; the team prepared the game early so later biomes would fit in. Post-launch content shipped as a sequence of named major updates over about five years of Early Access before 1.0. — [GamesBeat: Valheim hits 1.0](https://gamesbeat.com/valheim-finally-hits-1-0-after-five-years-in-early-access-interview/)
- Valheim, same studio: when delays occur, the team protects its major updates and moves the schedules of smaller updates. — [Automaton: Valheim 8 team members](https://automaton-media.com/en/interviews/valheim-developers-continue-to-work-with-only-8-team-members-we-ask-them-why-they-stick-to-small-scale-development-amid-growing-competition/)
- Vampire Survivors: started by one person in 2020; initial Early Access build took about a year; about GBP 1,100 spent on assets, art and music for that build; released on itch.io first, then Steam Early Access Dec 2021; 1.0 on Oct 20, 2022; content (weapons, characters, stages, endless mode) delivered through a published roadmap of free updates and paid DLC; freelancers hired only in March 2022 after success. — [Wikipedia: Vampire Survivors](https://en.wikipedia.org/wiki/Vampire_Survivors)
- Undertale: 32 months of development; Fox worked on everything except the art alone (Temmie Chang did art assets); Kickstarter goal $5,000, raised $51,124 from 2,398 backers. — [Wikipedia: Toby Fox](https://en.wikipedia.org/wiki/Toby_Fox)
- Stardew Valley: Barone made it alone (design, code, art, writing, music); he initially planned a small Xbox Live Indie Games release taking a couple of months, scope kept expanding because he "kept deciding" to go bigger, and it took about four years partly because he kept redoing content as his skills improved. — [PC Gamer interview](https://www.pcgamer.com/stardew-valley-interview/1). Another outlet gives "at least 4.5 years", at least 8 hours a day (its own intro says "over four years" and "ten hours a day", so figures conflict); tools were Visual Studio 2010, Reason, Paint.NET and the xTile tile-map library. — [Game Developer: Road to the IGF](https://gamedeveloper.com/design/road-to-the-igf-concernedape-s-i-stardew-valley-i-)
- Terraria (Re-Logic): the 1.3 patch (2015, 800+ new items) was meant to be "final"; later updates (Journey's End 2020, Labor of Love 2022, 1.4.5) kept following; about 12 years of free updates and 44.5 million copies sold as of May 2022 (cited in the article). It shows a small core can grow a game for years via free content updates, but the "final update" intent slipped repeatedly. — [Hitmarker](https://hitmarker.net/news/terrarias-developers-say-its-hard-to-move-on-due-to-the-games-success-521191)
- Project Gorgon scope warning from the earlier reports (about 8,000-10,000 hours from a two-person core): [MassivelyOP](https://massivelyop.com/2015/08/07/heimburg-project-gorgon-is-the-most-ambitious-thing-ive-ever-attempted/) (taken from the existing MMORPG report; not re-verified here).

### Inferences
- INFERENCE: The three terms are not rivals; they answer different questions. Greybox/testbed = "does this system work and fit with the others?" (cheap, ugly, constantly extended). Vertical slice = "is this game worth full production?" (polished, one-time proof). Horizontal slice = "do all the systems exist at least crudely?" (breadth check). For an unfinished wish list this size, the evidence best supports an always-growing ugly testbed that is thin in both directions, and treating polish as a later gate (Asteroid Base's warning).
- INFERENCE: The "testbed world" the user describes (one small level where each new system is plugged in and retested together) matches the Game Developer pre-production advice (prototype systems until they work with the other systems) and the Asteroid Base remedy. None of the sources describes this exact pattern by name; I found no GDC talk confirming it.
- INFERENCE: Indie hits above are mostly "one small core, then years of content in published updates" (Vampire Survivors, Valheim, Terraria). That implies the shared engines (data tables, collection log, board, timers) should be the finished part, and content (items, zones, companions) the part that keeps growing.
- INFERENCE (stage-gate template, sequence): G0 Paper/spreadsheet check -> G1 Single-system greybox -> G2 Plugged into the testbed -> G3 Save/reload and regression-safe -> G4 Content pipeline proof (add 3 pieces of content without touching code) -> G5 Fun check by a stranger -> G6 Breadth and polish. Details in the Q4 section.

### Gaps
- No GDC talk or Game Developer article was fetched that defines a "testbed/sandbox level" approach by name; the term is not evidenced here.
- Sources are blog-grade for the vertical-vs-horizontal debate (Wayline, SoloDevStack are small publishers with products). No academic or large-sample evidence on which approach produces fewer rebuilds was found.
- Undertale and Vampire Survivors scope decisions (what they cut) were not found; only durations/team facts. Search snippets for Toby Fox interviews were not fetched.
- Valheim "small team" interview gives reasons about team culture, not a scope method.

## Q2. What ordering of systems minimizes rework (data model / save / command layer first?), and what do postmortems say about scope?

### Takeaway
The only direct evidence is negative: the Asteroid Base postmortem left save/load, UI and testing to the end and paid for it, and the project's own earlier reports list "hooks to build now" (stable IDs, save versions, an event bus, timestamps). Beyond that, ordering is inference. Postmortem consensus on scope is that it grows quietly, that estimates run long (about 3x), and that finished-thin beats unfinished-wide.

### Cited Findings
- Asteroid Base: neglecting save/load, UI, options, difficulty scaling and testing until the end made them buggy; features were more interdependent than assumed and compounding changes weren't tracked. — [Wayline](https://www.wayline.io/blog/vertical-slices-kill-indie-games-2024)
- The project's own activity-map report lists hooks to build before content: stable string IDs for every entry (never array positions), a save version number with migration steps, a progress-event bus (activities announce "caught fish X"; the board and log listen), absolute timestamps and a game-clock abstraction, per-entry condition columns, a collection log with "seen" separate from "owned", base-plus-modifier stats, rewards as data, per-player vs global world flags. Also a cheapest-first build order: collection log, world-entity tables, board, timers, run framework, minigames, relationships. — /home/claude/reports/Always something to do activity ideas.md (internal; sources cited inside it)
- Same report, "where future-proofing would be overbuilding": a general scripting language for boards before one board works; server-ready leaderboards before a local score screen; a fully general breeding system before one species hatches; per-currency economies before two currencies exist; modding support before the schema survives two content updates. — same internal report (marked inference there)
- The MMORPG report notes lock-ins such as account vs character progress, stats stored as computed values forcing a rewrite, looks vs stats separation, and data partitioning being hard to undo. — /home/claude/reports/MMORPG systems and feature ideas.md (internal)
- "Count the tail, not the feature": every new system adds tutorial, edge cases, tests and art, lengthening remaining work. — [SoloDevStack](https://solodevstack.com/blog/how-to-scope-a-solo-game-so-you-finish-it)
- Stardew Valley's own scope grew from "a couple of months" to years; Project Gorgon's two-person core needed 8,000-10,000 hours; Terraria's "final" patch was not final. — see Q1 sources.
- Pipelines (how work is built and handed on, with conventions for code, folders and names, and acceptance criteria per stage) should be defined in pre-production because fixing them later costs much more. — [Game Developer](https://www.gamedeveloper.com/game-platforms/what-you-should-take-out-of-pre-production)

### Inferences
- INFERENCE (dependency order that minimises rework): 1) data tables with stable IDs + save format with a version number (the "spine"), 2) one controllable character in the testbed plus the cheapest version of the combat/movement feel (the riskiest "fun" element for an action game), 3) world-entity table + event bus (so every activity talks the same way), 4) collection log, board, timers (cheap shared engines), 5) content pipeline Blender -> GLB -> Godot proven with one character and one prop, 6) UI shell (inventory, log, board), 7) breadth: crafting, town, companions, talking weapons, multiverse worlds as data/content on the same engines, 8) polish and optional ambitious systems (live base AI, free-build grids, servers).
- INFERENCE (risk-first): prove, in order, whatever would force a rebuild if wrong: save/ID model; the combat/movement feel; the Blender->Godot character and animation pipeline; performance of a populated world (many entities, placed objects); any online/multiplayer assumption. Cheap-to-change items (item stats, drop rates, tax rates) can wait; the earlier reports already class currency model, tier scaling and character-vs-account progress as hard to reverse.
- INFERENCE: "Command layer" (all player actions go through one function that can be logged/replayed) is a software-engineering idea I did not source; its value for a non-coder is mainly that tests and the event bus both hang off it. Treat as optional.
- INFERENCE: Triple estimates (Asteroid Base rule of thumb) plus the Stardew and Gorgon numbers suggest budgeting in hours per feature and tracking actuals, which also builds a personal multiplier.

### Gaps
- No source found that evaluates "save/data first" vs "gameplay first" with evidence; this is a widely repeated engineering heuristic but I did not locate a citable GDC talk or postmortem.
- Postmortems for Undertale/Terraria/Valheim that detail ordering were not found.
- Godot-specific guidance (Resources vs JSON/SQLite for saves, autoload event bus) is covered in other notes (crafting data architecture), not re-researched here.

## Q3. What testing/automation is realistic for a non-coder-leaning solo dev in Godot?

### Takeaway
Two mature GDScript test frameworks exist (GUT and GdUnit4), both MIT-licensed, and both have versions that list Godot 4.7. Realistically a non-coder would lean on a few "smoke test" scenes and a save/reload checklist, with unit tests added only for pure data/formula logic. Candidates only; no installation recommended.

### Cited Findings
- GUT (Godot Unit Test), MIT licence (licence file inside addons/gut). Version table from its README: 9.7.1 (godot_4_7 branch) -> Godot 4.7.x; main branch and 9.6.1 -> 4.6.x; 9.5.0 -> 4.5.x; 9.4.0 -> 4.3-4.4; 9.3.0 -> 4.2; 9.1.1 -> 4.1; 9.0.1 -> 4.0; 7.4.3 -> Godot 3.5. Has a command-line interface. — [GUT on GitHub](https://github.com/bitwes/Gut)
- GUT docs list: parameterized tests, async/await support with simulated time and input, doubles/stubs/spies, mocking input events, JUnit XML export of results, editor panel and standalone GUI. (The docs page fetched was labelled 9.6.1/Godot 4.6.) — [GUT docs](https://gut.readthedocs.io/en/latest)
- GdUnit4, MIT licence. Compatibility table: master branch (v7.0.0) supports Godot 4.7, 4.7.1 and 4.8.dev7; v6.2.x supports 4.5 through 4.7.1. Features: tests in GDScript or C#, in-editor inspector, fluent assertions, mocking/spying, parameterised tests, a scene runner that simulates mouse/keyboard/touch input, fuzzing, retry of flaky tests, orphan-node detection, a command-line tool for running outside the editor, HTML and JUnit XML reports, and a GitHub Action (gdunit4-action) for CI. — [GdUnit4 on GitHub](https://github.com/godot-gdunit-labs/gdUnit4) (the first page I fetched, a fork at LinuxUserGD, listed older versions and did not state the licence; the godot-gdunit-labs page is the one used for the claims above; I did not confirm which repo is "official" beyond it being the labs organisation page).
- Godot's built-in version-control docs for 4.1 and later say to exclude the .godot/ cache folder and *.translation files from Git, and that Godot "aims to be VCS-friendly and generate mostly readable and mergeable files". — [Godot docs 4.5 source](https://docs.godotengine.org/fr/4.5/_sources/tutorials/best_practices/version_control_systems.rst.txt); [Godot docs 4.6](https://docs.godotengine.org/en/4.6/tutorials/best_practices/version_control_systems.html)
- Asteroid Base found that testing only the slice level hid bugs in the full game. — [Wayline](https://www.wayline.io/blog/vertical-slices-kill-indie-games-2024)
- The earlier activity-map report specifies save version numbers with migration steps and stable IDs (the preconditions for save-compatibility tests). — internal report

### Inferences
- INFERENCE (realistic test ladder for a non-coder, cheapest first): (1) a "smoke scene": one scene that loads the testbed, spawns every entity type, runs 60 seconds and fails if the editor's error log shows anything; (2) a "save round-trip" check: save, quit, load, compare a few values; (3) keep an old save file from each milestone in a folder and load all of them after every change (save-compatibility test, matches the save-version idea); (4) data validators: a script that checks every ID in every table is unique and every reference points to something that exists (this catches most content-pipeline bugs); (5) only then unit tests (GUT or GdUnit4) on formulas such as crafting quality and XP curves. Claude Code can write (4) and (5); the user's job is running one command and reading pass/fail.
- INFERENCE: Choose a framework by the Godot version actually installed; both list 4.7 support only on newer versions (GUT 9.7.1 branch, GdUnit4 master/v6.2.x), and I could not confirm stability or release status. Mark Godot 4.7 compatibility as "listed by the project README, not tested by me".
- INFERENCE: A one-click "run all checks" command labelled for the PC window (consistent with the user's preference for paste-ready commands) is more valuable than test coverage.

### Gaps
- Godot 4.7-specific behaviour of the testing plugins, exporters, or Git LFS was not independently verified.
- No source found on automated 3D-animation/feel testing; "game feel" remains manual playtest.
- GUT command-line usage details and CI setup were not retrieved (linked page not fetched).
- No evidence on how many solo devs actually write automated tests; claims of "realistic" are my inference.

## Q4. What kill criteria and guardrails keep the wish list from sprawling? (plus version control, trackers, playtesting, failure modes, shared-engine scope reduction, stage-gate template)

### Takeaway
Sources give a short list of workable guardrails: a one-sentence "worth playing" definition, a parking lot for new ideas, an impact-vs-effort matrix, cutting what playtesters ignore, an explicit cut list, and triple estimates. Version control: Git with the Godot ignore list, LFS only for large, frequently changing binaries. Shared engines cut scope because new content becomes rows of data rather than new systems (this comes from the project's earlier reports and my inference).

### Cited Findings
- Parking lot: keep a list for feature requests, review periodically, add nothing to the current build unless essential. Impact/effort matrix (High/Medium/Low each): cut "Low Impact, High Effort" first ("a trap"). Cut candidate if playtesters ignore it (the author cut a crafting system when players chose to scavenge instead). Story-map the core player journey; everything above a drawn line is MVP (minimum viable product: the least that is worth releasing), below it is cut candidate; build high-impact/low-effort first. The article gives no numeric timeboxes. — [Wayline: scope creep roadmap](https://www.wayline.io/blog/indie-dev-scope-creep-roadmap)
- Cut list: name cuts explicitly so they become decisions, not failures; cut standalone features that don't deepen the core loop even if fun; "eighty percent done forever" is the common failure mode. — [SoloDevStack](https://solodevstack.com/blog/how-to-scope-a-solo-game-so-you-finish-it)
- Timebox prototyping; define acceptance criteria per pipeline stage; keep docs in the Definition of Done. — [Game Developer](https://www.gamedeveloper.com/game-platforms/what-you-should-take-out-of-pre-production)
- Triple initial estimates; track tasks with dependencies; keep a development journal to spot scope creep (Asteroid Base). — [Wayline](https://www.wayline.io/blog/vertical-slices-kill-indie-games-2024)
- Stardew Valley: part of the four-year duration was redoing content as skill improved. — [PC Gamer](https://www.pcgamer.com/stardew-valley-interview/1)
- Valheim: team protects the major content updates and moves smaller ones when schedules slip. — [Automaton](https://automaton-media.com/en/interviews/valheim-developers-continue-to-work-with-only-8-team-members-we-ask-them-why-they-stick-to-small-scale-development-amid-growing-competition/)
- Content cadence examples: Vampire Survivors used a published roadmap of free updates and paid DLC ([Wikipedia](https://en.wikipedia.org/wiki/Vampire_Survivors)); Valheim shipped named major updates over five years ([GamesBeat](https://gamesbeat.com/valheim-finally-hits-1-0-after-five-years-in-early-access-interview/)).
- Git/Godot: exclude .godot/ and *.translation (Godot 4.1+). Git LFS (a Git extension that stores large files such as textures, audio, models outside normal history) must be set up before committing those files; run `git lfs install` then `git lfs track`; every machine cloning needs LFS installed; docs give a sample .gitattributes covering common 3D, image, audio, font and Godot resource types; Godot 3.x/4.0 export_presets.cfg may contain credentials, 4.1+ does not. `git lfs migrate` exists for files already committed. — [Godot docs 4.5 source](https://docs.godotengine.org/fr/4.5/_sources/tutorials/best_practices/version_control_systems.rst.txt)
- Community advice: skip LFS at first and add it for files that are both large and frequently changing; don't LFS-track text files such as .import or .svg; LFS can be added later (older versions stay in history); the main trigger is hosting providers' per-file size caps; LFS mainly reduces clone size. Blender files were not discussed in that thread. — [Godot forum thread](https://forum.godotengine.org/t/best-practices-for-setting-up-git-lfs/75357)
- The earlier reports describe shared frameworks: world-entity table, collection log, quest/contract board, timer/job system, run framework, minigame framework, relationship tables, with the claim that most "MMO" features are small rules-and-data systems on a handful of reusable frameworks. — /home/claude/reports/MMORPG systems and feature ideas.md and /home/claude/reports/Always something to do activity ideas.md (internal)

### Inferences
- INFERENCE (guardrail set for this project): (1) a one-sentence "worth playing" for each stage; (2) feature budget: no more than ~2 new systems in progress at once, and a new system must reuse an existing engine or earn a written exception; (3) "one in, one out" for anything bigger than a day, with the out item moved to the parking lot, not deleted; (4) timebox every prototype (e.g., 1-2 weeks, user-chosen; the sources give no number) and decide keep/cut/park at the end; (5) a visible cut list; (6) estimate x3 and record actual hours.
- INFERENCE (kill criteria, any one triggers cut or park): ignored by a playtester who had the chance; needs a new engine rather than a new row of data; fun not visible after the timebox; breaks two or more previously passing gate checks and the fix is bigger than the feature; cost in content-hours per feature is high relative to the feature's share of play time.
- INFERENCE (why shared engines reduce scope): every new activity becomes data rows plus one event type instead of a new codebase, so test effort, save format and UI are written once. The earlier reports call this "cheapest-first" but it is untested in a shipped game here.
- INFERENCE (failure modes, matched to evidence): engine tinkering and rewriting systems (Barone redid content as skills grew; Asteroid Base compounding changes); asset hoarding and feature creep (Asteroid Base; sources above); never finishing ("80% done forever"). No source quantifies how common they are.
- INFERENCE (tracking): a single board with columns Parking lot / Next / Doing (max 2) / Check / Done, plus a spreadsheet of features with fields: engine used, effort estimate, actual hours, gate passed, cut/keep. Sources recommend a task/dependency tracker and journal but name no tool.
- INFERENCE (version control practice): Git with the Godot ignore list from day one; LFS added when files get large (before a host rejects a push) and set up before the first big model commit; store Blender source files on a separate backup as well; follow a 3-2-1 backup habit (3 copies, 2 kinds of storage, 1 off-site) that I did not source. Test a restore once.
- INFERENCE (stage gates; "test slice" contents): every slice must contain (a) the new system, (b) at least two existing systems it talks to, (c) a save/reload, (d) placeholder content added from data not code, (e) a written pass/fail list.

  | Gate | Purpose | Must contain | Pass checks | Kill/park trigger |
  |---|---|---|---|---|
  | G0 Paper | idea is a table before it is code | rows/columns on a spreadsheet; 10 sample entries; what it reads/writes | you can play 10 turns by hand; no new engine needed | needs new engine |
  | G1 Greybox solo | feels OK alone | one scene, placeholder shapes | 5 min play without wanting to stop; timebox met | not fun after timebox |
  | G2 Plug-in | fits the others | added to the testbed; uses ID table and event bus | log/board register its events; no errors in smoke scene | two engines broken |
  | G3 Persist | survives save/load | saved fields have IDs and version | save, quit, load matches; old saves from earlier gates still load | migration needs rewrite |
  | G4 Pipeline | content adds without code | 3 new entries added by data only; validator passes | content added in under N minutes (choose N) | needs code per entry |
  | G5 Stranger | someone else gets it | a playtester completes the loop unaided | no wall hit; observed confusion list is short | ignored by tester |
  | G6 Polish/breadth | final art, UI, scale | real art and sound | performance check with populated world | cost > value |

  Roadmap cadence (inference): short fixed cycles (e.g., 2 weeks, user's choice) each ending with a gate decision, a devlog post, and a "what did we cut" line; larger "releases" bundle gates into themes (e.g., "Walk and fight", "Craft and save", "Town").

### Gaps
- Playtesting cadence and tools: I found no fetched source with a specific cadence or tool list for solo devs, so recommendations above are unsourced inference.
- Devlogs as accountability: the only sourced point is Asteroid Base's development journal advice; no evidence on whether devlogs improve completion.
- Kanban / roadmap-tracking tools: no source fetched; none recommended by name.
- Git LFS official docs (git-lfs.com) and Blender-specific guidance (e.g., .blend file size, merge behaviour) were not retrieved; Blender files are treated as ordinary large binaries by inference.
- Whether Godot 4.7's own docs differ from 4.5/4.6 on version control is unconfirmed; the 4.6 page was fetched only as an outline.
- Backup rule (3-2-1) unsourced.
- GDC talks (e.g., on vertical slices, scope, prototyping) were not located via search; only blog/article sources used. Wikipedia and Wayline/SoloDevStack are secondary and promotional-adjacent; verify before quoting numbers.
- Vampire Survivors scope details beyond Wikipedia (an 80.lv piece fetched had no design/scope content) and Undertale details beyond duration/team/Kickstarter were not found.


---

## NOTES FILE: talking_weapons_and_bounty_design.md

# Talking weapon companions and bounty-hunt structure: High on Life as a case study for a solo dev (mechanics only)

Scope note: about 21 tool calls used. Several searches returned only link lists, and some fetches returned thin pages. Per-gun and per-game detail is therefore uneven, and gaps are flagged. Everything labelled "Estimate" is my own inference, not sourced. No jokes, scripts or character designs are reproduced, and all review text is paraphrased. Gun names appear only where needed to identify mechanics. Recommend original characters.

## What is verified about High on Life 2, and what is the status of the sequel?

### Takeaway
The sequel is out. It was announced at the Xbox Games Showcase in June 2025 and released 13 February 2026 on PC, PS5, Xbox Series X/S and Switch 2. Reception is "decent but mixed": OpenCritic averages 73 from 91 critics, with 59% recommending. The recurring split is that critics like the writing, voices and new skateboard movement, but find gunplay, polish and performance weaker.

### Cited Findings
- The sequel was announced in June 2025 at the Xbox Games Showcase and released 13 February 2026. It is set two years after the first game, with a new Gatlian called Harper. — [Wikipedia, High on Life](https://en.wikipedia.org/wiki/High_on_Life_(video_game))
- Release is 13 February 2026 on PC, PS5, Xbox Series X/S and Switch 2. It is developed in-house and published by Squanch Games. — [GamesRadar review](https://gamesradar.com/games/fps/high-on-life-2-review)
- OpenCritic average is 73 ("Fair") from 91 critics, 59% recommend. Praise centres on the skateboard, humor and writing. Complaints are clunky gunplay, tedious firefights, slow puzzle-platforming and technical problems. Individual scores range from 9.5/10 (DualShockers) down to 4/10 (GameMAG); Game Informer gave 8.8. One caveat: the GameMAG link on that page pointed to an unrelated page, so that score is lightly verified. — [OpenCritic](https://opencritic.com/game/19191/-/reviews)
- GamesRadar says the guns are well written with distinct voice performances. Most guns have a flaw (fire rate, magazine size or base damage) that upgrades soften. Combat is described as serviceable but limp. The hubs are open areas with collectibles, a cinema and an arcade, but exploration is sparse and the map unhelpful. — [GamesRadar review](https://gamesradar.com/games/fps/high-on-life-2-review)
- The Outer Haven review says the game "returns to a structure like the first game's": you pick a bounty to pursue. Each gun has a trickshot (a time bubble, giant discs, a mind-control shot). Each gun "changes how it talks" in dialogue and cutscenes. The skateboard is taken from a bounty hunter you beat. Criticisms: short, comedy over gameplay, uneven level polish, subtitles off by default, and guns repeating lines (for example complaints while you skate or stand idle). — [The Outer Haven](https://www.theouterhaven.net/high-on-life-2-review/)
- Roiland resigned as Squanch CEO in 2023 and the sequel dropped his voice. Writer Alec Robbins returns for narrative design. A Feb 20 patch targeted technical issues. — [AV Club](https://www.avclub.com/high-on-life-2-voices-game-theory); [Outer Haven](https://www.theouterhaven.net/high-on-life-2-review/)
- Reports on the delay and release date were also found in search results (a KitGuru headline says "delayed to February 2026") but I did not open them. — [KitGuru snippet](https://www.kitguru.net/page/72/!https:/www.kitguru.net/gaming/matthew-wilson/high-on-life-2-delayed-to-february-2026/)

### Inferences
- The user's note that a sequel was "announced for 2026" is out of date. It has shipped, so it can be played and studied.
- Sequel feedback matters for borrowing: the biggest complaints are the shooting feel and the guns repeating lines. For a solo dev, both are things to design around rather than copy.

### Gaps
- Sales or player-count figures for HOL2 were not found.
- Steam user review score was not checked.
- The exact post-patch state of performance is not confirmed. Reviews conflict (one PC reviewer had a locked 120 FPS; others reported problems, and Push Square criticised PS5 visuals).
- I did not confirm whether Kenny, the original main gun, appears in HOL2.

## How does High on Life structure weapons-as-characters, and what makes talking weapons work or annoy?

### Takeaway
In HOL1, the guns ("Gatlians") are modelled on RPG party members. Each has a personality and voice actor, a distinct primary/alt/trick-shot kit, and doubles as a traversal key. Talk is shared: any gun may speak while another is equipped, and lines were written per personality. Strengths are voice quality, kit variety and gating. Weaknesses are repetition of lines, jokes padded thin, and constant chatter.

### Cited Findings
- HOL1 has five living guns plus a sentient knife (the knife is the only melee tool and doubles as a grapple for ziplines). Each gun has primary, alternate and special "trick hole" modes. New guns and equipment open previously unreachable areas, Metroidvania-style. — [Wikipedia](https://en.wikipedia.org/wiki/High_on_Life_(video_game))
- Per-gun kits (paraphrased): a pistol whose alt-fire is a goo shot that moves panels and launches enemies; a melee knife that chains into attacks, deflects some hits, grapples, and opens loot boxes for upgrade currency; a shotgun whose ability pulls enemies in and makes disc platforms on cliff walls; a launcher whose small creatures disable electrical boxes and whose alt mind-controls an enemy; a semi-auto whose crystals explode when shot and whose time bubble slows fans and later makes portals for puzzles and movement; a plasma gun used only in the final battle. — [TheGamer ranking](https://www.thegamer.com/high-on-life-every-gun-weapon-gatlian-ranked-best/); [Dexerto](https://www.dexerto.com/gaming/high-on-life-every-weapon-gatlians-explained-2009548/)
- Developer statement: the Gatlians were modelled on RPG party members. They speak for the player in NPC interactions, and their story reactions differ per gun. Their personalities are tied to the story, not to a leveling system, which the team felt was too "gamey." — [Unreal Engine developer interview](https://www.unrealengine.com/developer-interviews/high-on-life-pushes-the-frontiers-of-comedy-in-video-games)
- Because any gun may speak while another is equipped, each gun line was written once for each of the four gun personalities, which the team itself called an excessive amount of dialogue. — [Unreal Engine interview](https://www.unrealengine.com/developer-interviews/high-on-life-pushes-the-frontiers-of-comedy-in-video-games)
- Choices such as shoot-or-talk branch dialogue, and enemies have lines tied to the current bounty, including headshot reactions. — [Unreal Engine interview](https://www.unrealengine.com/developer-interviews/high-on-life-pushes-the-frontiers-of-comedy-in-video-games)
- Praise (Game Informer): combining primary and alt fire of the living weapons is enjoyable and combat improves as more guns unlock. Criticism: the guns chatter constantly, sometimes nonsensically, enemy variety is small, and jokes repeat the same basic gag. — [Game Informer](https://gameinformer.com/review/high-on-life/low-on-laughs)
- HOL2 guns repeat lines, with complaints about idle standing and skateboarding. — [The Outer Haven](https://www.theouterhaven.net/high-on-life-2-review/)
- Upgrade structure: weapons have upgrades bought or found (Wikipedia). Game Informer says upgrade shops were hard to re-find without a map. — [Wikipedia](https://en.wikipedia.org/wiki/High_on_Life_(video_game)); [Game Informer](https://gameinformer.com/review/high-on-life/low-on-laughs)

### Inferences
- What makes it work: (1) every gun = one voice + one mechanical identity + one world-gating verb, so the personality is felt in play, not only heard; (2) lines are keyed to moments (story beats, NPC choices, kills) rather than a timer; (3) strong casting.
- What makes it annoy: (1) idle or timer-based chatter with a small pool, (2) the same joke format over and over, (3) talk during combat that masks audio cues, (4) no way to turn it down. Reviews cite items 1 to 3 directly.
- Estimate of content a solo dev needs, for a "light version": 3 to 5 weapons; per weapon about 60 to 120 short reactive lines (kill, low health, idle, area-enter, item-pickup, boss) plus 20 to 40 story-scene lines. Total about 300 to 600 lines. If 2 to 3 weapons may comment on the same event (HOL-style cross-talk), multiply the shared lines by the number of voices. HOL1 wrote each shared line once per gun personality, so budget a multiple.
- Cheap variant (estimate): text with a short mumble or blip sound per character (like a talking-sound system) instead of full voice acting, plus subtitle ring.

### Gaps
- No source gave HOL1's actual line count or the number of voiced lines. Hades' number (below) is the only hard benchmark found.
- No source on HOL's technical dialogue-priority/cooldown system; only the Unreal interview's high-level description.

## How does the bounty-hunt loop work, and what are its cheapest versions?

### Takeaway
HOL's loop is: choose a bounty, travel to a themed area, fight through the target's lair gathering clues and enemy chatter, then fight the boss, with hub/side content and Metroidvania gating in between. Reviews say the hubs are large and sparse, which is the main weakness.

### Cited Findings
- Players assassinate select targets by fighting through each target's lair and then face the target in a boss battle. Targets are members of a cartel. Hub: an alien city with the player's house warped there. — [Wikipedia](https://en.wikipedia.org/wiki/High_on_Life_(video_game))
- Planets are large hubs; Game Informer complains of no map or compass, shops hard to find, and NPCs that mostly serve as joke mouthpieces. Praise: Metroid-style ability gating. Optional fights feel like busywork; bosses are flat and sometimes cheap. — [Game Informer](https://gameinformer.com/review/high-on-life/low-on-laughs)
- HOL2 opens with a personal bounty on the player's sister, then returns to picking a bounty to pursue, with targets who are lobbyists. — [The Outer Haven](https://www.theouterhaven.net/high-on-life-2-review/)
- HOL2 hubs: open spaces with collectibles, a cinema of B-movies, an arcade unlocked by finding circuit boards. The sequel's story moves steadily while exploration is optional. — [GamesRadar](https://gamesradar.com/games/fps/high-on-life-2-review)
- Per the studio, each target's enemies have lines tied to the current bounty, which gives each level a unique flavor. — [Unreal Engine interview](https://www.unrealengine.com/developer-interviews/high-on-life-pushes-the-frontiers-of-comedy-in-video-games)

### Inferences (estimates)
- Minimal structure (cheapest to build): board with 1 card per target -> one handcrafted "lair" level (20 to 40 min) -> 1 boss with 2 to 3 phases that each use a different weapon verb. One target needs about 1 environment kit, 3 to 4 enemy types, 1 boss. Reuse enemy types across lairs with palette/behaviour swaps.
- Cheaper stand-ins for "investigate": 3 collectible clues (or 3 NPC talks) that reveal the boss's weakness, with the weakness mapping to a weapon verb. This turns investigation into an equipment check.
- Procedural or semi-repeatable variants (estimate): one boss arena reused with different modifiers.
- The user's own earlier activity report on boards and shared engines should combine with this: HOL shows that a board is just a menu into a single authored mission, so the board can be the same UI used for side jobs.
- Risk: large empty hubs. Prefer small dense hubs with a map from day one.

### Gaps
- No source detailing exactly how many bounties HOL1 or HOL2 contain, or how side quests are structured (the user's earlier question about side quests and minions was only partly answered: minions are enemy types in lairs; side quests are mentioned but not detailed in what I read).
- Gadget systems beyond the weapons and skateboard (HOL2) were not found in any source I opened.

## How are humor, production scale and voice handled (team, improv, cost), and what does this mean for a solo dev?

### Takeaway
HOL was made by about 15 growing to about 50 developers, in Unreal Engine, with a comedic cast partly improvising within a pre-written script. Solo devs cannot copy this scale, but they can copy the pipeline (dummy script first, fast iteration of line plus animation) and the principle that exposition stays scripted.

### Cited Findings
- Real production began in 2020 with about 15 developers and grew to about 50; most of the game was made in the last year and a half. Engine: Unreal; Blueprints let non-programmers prototype. — [Unreal Engine interview](https://www.unrealengine.com/developer-interviews/high-on-life-pushes-the-frontiers-of-comedy-in-video-games)
- They wrote a "dummy" script first, added personality and jokes afterwards. Comedians improvised where lines allowed, while exposition and gameplay instructions stayed on script. Comedy needed heavy rework, and they built a workflow to change lines and animations quickly. — [Unreal Engine interview](https://www.unrealengine.com/developer-interviews/high-on-life-pushes-the-frontiers-of-comedy-in-video-games)
- Each gun was voiced by a different comedian. The earlier Squanch game was roughly 70% improv; HOL1 was "the opposite." — [Game Informer](https://www.gameinformer.com/2022/12/13/justin-roiland-almost-didnt-voice-the-main-gun-in-high-on-life)
- Wikipedia lists development starting 2019, Unreal Engine 4, Metacritic 69 (PC) and 67 (Xbox), with polarised humor (IGN 8/10, GameSpot 7/10, PC Gamer 40/100, Eurogamer "Avoid"). Launch bugs needed patches. Release was 13 Dec 2022 on PC and Xbox, later on PlayStation (July 2023) and Switch platforms. — [Wikipedia](https://en.wikipedia.org/wiki/High_on_Life_(video_game))
- Humor critique: same basic gag repeated and padded; mostly a few standout bits. — [Game Informer](https://gameinformer.com/review/high-on-life/low-on-laughs)
- HOL2 criticism that the humor is hit-or-miss and the crude material lacks confidence. — [GamesRadar](https://gamesradar.com/games/fps/high-on-life-2-review)

### Inferences (estimates)
- Humor cost is mostly iteration, not asset cost: expect to rewrite many lines. Budget playtests with a stranger to see if lines land.
- A solo version: write all lines as text first, use text-to-speech or silent text bubbles during development, and only voice the lines that survive. Voice is the most expensive part (cost depends on actor rates; unverified here).
- Tone pacing: keep jokes in "slots" (arrival, kill-streak, boss intro, hub idle), not constant.

### Gaps
- No postmortem with line counts, budget, or voice recording hours was found. The Shacknews PAX interview page did not contain these details.
- Sales figures were not verifiable here.

## What do comparable designs teach (Hades, Portal, Destiny, Borderlands, Ratchet, Ni no Kuni, spirit weapons)?

### Takeaway
Reactive banter works best when lines are tagged, prioritized and never repeated until the pool is exhausted (Hades). Weapon/companion personality works best when it is mechanical as well as verbal. Sources found for other games are thin, so those entries rely on a few citations plus labelled inference.

### Cited Findings
- Hades: over 21,000 voiced lines across 30 characters; the protagonist has about 8,500 and one NPC has about 75 unique responses to causes of death. Dialogue plays after each death and drives the story. — [Nintendo Wire](https://nintendowire.com/news/2020/12/30/hades-has-over-300000-words-of-voiced-dialogue-heres-a-handy-breakdown-of-who-speaks-most-and-least/); [Game Developer GDC preview](https://gamedeveloper.com/audio/dive-into-the-dialogue-of-i-hades-i-at-gdc-2021). The GDC talk "Breathing Life into Greek Myth" ([GDC Vault](https://gdcvault.com/play/1026975/Breathing-Life-into-Greek-Myth)) would hold the system details, but I did not open it. Nintendo Wire's headline claims 300,000 words, which the article body did not support.
- Destiny's Ghost: the voice was recast, replacing Peter Dinklage's recorded lines with Nolan North's, which drew heavy reaction. Search results show multiple outlets covering it, but I could not open the fetch. — [Daily Dot](https://dailydot.com/peter-dinklage-removed-from-destiny); [Digital Trends](https://digitaltrends.com/gaming/destiny-ghost-recast)
- Sentient weapons in games, per Wikipedia's list: Grimoire Weiss (Nier), Transistor, Lilarcor (Baldur's Gate II), Soul Edge and Soul Calibur, Xenoblade blades, weapons in Boyfriend Dungeon, Modwyr (Pillars of Eternity II), Finnean (Pathfinder: Wrath of the Righteous). The trope notes a weapon can be helper, neutral or antagonist, and may feel moral conflict about being a weapon. — [Wikipedia: Sentient weapon](https://en.wikipedia.org/wiki/Sentient_weapon)
- Claptrap exists as a recurring talking robot in Borderlands, with a playable form in The Pre-Sequel. — [Wikipedia: Claptrap](https://en.wikipedia.org/wiki/Claptrap); [Game Informer](https://gameinformer.com/games/borderlands_the_pre-sequel/b/ps3/archive/2014/08/15/-rolling-with-my-homies-hands-on-with-claptrap-in-borderlands-the-pre-sequel.aspx)

### Inferences (my estimates from general knowledge; not verified in this session)
- Hades-style banter: tag every line with conditions (who, where, what just happened), prefer least-recently-played, mark one-shot story lines as high priority. Cost: low code, high writing. Good for a hub where the team and weapons react to what you did.
- Portal-style cores and Wheatley: personality is attached to a physical object you carry or place, with scripted set-pieces. Works as a small number of authored moments rather than constant chatter.
- Destiny's Ghost: a companion that is useful for UI/revival and exposition, but with few lines per hour. The recast shows voice dependence is risky; keep lines swappable.
- Ratchet and Clank / Borderlands (Claptrap): comic relief plus gadget/weapon variety. Weapon variety is the main fun; the companion adds flavor.
- Ni no Kuni and Monster Hunter Stories: collectable creatures with abilities as a team. This maps to "familiars as companions" and shows the cost of unique animation per creature. I did not retrieve sources for these, so treat as general knowledge only.
- Kingdom Hearts, Dead Space tools, and Nero in Devil May Cry: no sources found; do not cite as verified.

### Gaps
- No sources opened for Portal design, Ratchet and Clank, Ni no Kuni, Monster Hunter Stories, Dragon Quest, Kingdom Hearts, Dead Space or DMC. Search results for Portal returned only wiki pages I did not open; the Ni no Kuni search returned junk.
- Hades' dialogue priority system specifics are unverified (GDC talk not opened).

## How would a living-weapon or familiar system plug into crafting, companions/team, bounty boards and a magic setting?

### Takeaway
All plug-ins below are my own design inferences, built on the cited HOL structure (weapon = voice + kit + gate verb; mission = lair + boss; upgrade currency). Treat them as estimates to test, not verified practice.

### Inferences (estimates; cost labels are mine)
1. Talking sword/staff/grimoire/familiar as a "party member" (the HOL model: modelled on RPG companions, per the Unreal interview). Plain English: your gear is a character that comments on what you do. Cost: medium. Content: 3 to 5 gear characters, 60 to 120 reactive lines each. Risk: repetition and annoyance; give players a "chatty / quiet / story-only" slider.
2. Unique alt-fire or spell verb per living item that also unlocks a space (grapple, time slow, pull, mind control; verbs shown in HOL). Cost: medium (one ability each plus one puzzle type each). Content: 1 to 2 abilities and 2 to 3 puzzle uses per item. Risk: abilities that don't feel good; HOL2 reviewers say gun feel was the main flaw, so prototype feel first.
3. Crafting link: instead of generic stat parts, upgrades are "gifts" or "bonds" with that item (bring a reagent, it levels a personality trait and a mechanical perk). HOL ties personality to story, not leveling (Unreal interview), so this is a deliberate departure and could feel "gamey"; test. Cost: low to medium. Content: 3 to 5 upgrade steps per item with 1 to 2 lines each.
4. Team/town link: living items can be assigned to town buildings or sit on a rack in the hub, and speak to NPCs. Cost: medium. Content: shared hub lines per item, plus relationship lines. Risk: volume grows combinatorially (every pair reacting to every event); cap cross-talk to a few "duet" lines.
5. Bounty board link: target dossier lists weaknesses; the board suggests which item to bring. Each bounty includes 3 to 5 bounty-specific lines per item (HOL gives enemies bounty-specific lines). Cost: low per bounty. Risk: authored content per bounty.
6. Multiverse link: each world changes how the item speaks or behaves (dialect, form), giving reuse without new characters. Cost: low if done with filters or alternate tag sets. Risk: confusing identity.
7. Familiars (creature companions) as a cheaper alternative to talking swords: fewer lines, more animation. Cost: animation is the expensive part for a solo 3D dev; a floating spirit orb or book with simple states is cheaper than a quadruped.
8. Voice cost: text-only with blips (cheap), AI or TTS placeholders during development (cheap but quality and legal/ethics concerns unverified), full actors (expensive). Hades shows 21,000 lines is a major production; a solo target of 300 to 600 lines is orders of magnitude lower.

### Gaps
- No source specific to magic-setting living-weapon design beyond the Wikipedia list; the anime "intelligent weapon" trope was described only generally (a weapon with a will, sometimes a moral conflict or antagonist role, per Wikipedia).
- Costs and line counts are my estimates, not sourced.
- Previous reports (Always something to do activity ideas; Elaborate crafting system bones) were not re-read in depth per instructions, only listed in the directory.
