# R1: Plug-in architecture for Mother Sentinel (v1)

Evidence Map · checked 2026-10-11 · 12 of 12 web fetches used · read-only

## Question

How can a small Python program that uses only the standard library take on new checks, sources, notifiers, judges (model slots) and outside tools over time, with the least lock-in and the least code, while publishing events a later widget can read?

**My first answer, before reading:** each plugin is a folder holding a JSON manifest (a label file) whose fields copy MCP's tool fields. A small home-made registry follows pluggy's rules. Trusted code runs inside her program and outside tools run as separate programs. Everything she does goes into one JSON Lines event file.

## Bottom line + what I'd do

That first answer holds, with one correction. Permissions written in a manifest can't be enforced on Python code that runs inside her program. They work as a label Tyler reviews and a gate the core checks before loading a plugin, not as a wall.

What I'd do:
- Load only plugin folders that Tyler's config lists.
- Call plugin functions with named arguments.
- Run outside tools as child programs that pass JSON in and out and have a timeout.
- Keep one append-only `events.jsonl` file.

Skip pluggy, entry points and MCP libraries for now, but keep the shapes compatible with them.

## Evidence for (strongest first)

1. **Our own code (1, read):** `sentinel.py:226` `CHECKS = [check_duplicates, …]` is a fixed list, so a new check means editing the core. Checks already carry `lane` and `version`, and findings carry `schema_version` (line 284). *Supports:* the plug-in seam exists and only needs discovery.
2. **pluggy (2) [1]:** the host declares hook specs and plugins implement them. An implementation may take fewer arguments than its spec but not more, which is checked when it registers. It also offers `firstresult`, `tryfirst`/`trylast`, wrappers and `historic` hooks. *Supports:* the rules are small enough to copy, and they keep old plugins working when hooks gain arguments.
3. **Python Packaging Guide (2) [2]:** there are three official discovery routes: a naming convention, namespace packages, and entry points (`importlib.metadata.entry_points(group=…)`). All are standard library. *Qualifies:* entry points need each plugin installed as a package, while a folder scan doesn't.
4. **pytest (2) [3]:** blocked plugins (`-p no:name`) are applied first, then built-ins, then entry points "unless the PYTEST_DISABLE_PLUGIN_AUTOLOAD environment variable is set", then folder-local `conftest.py` plugins. *Supports:* folder plugins and installed plugins can coexist, with a block list and an autoload off-switch.
5. **MCP Tools spec (2) [4]:** a tool is `name`, `title`, `description`, `inputSchema` (JSON Schema), an optional `outputSchema`, and `annotations`. Results carry `content`, `structuredContent` and `isError`, and `notifications/tools/list_changed` announces new tools. *Supports:* manifests using these fields map onto MCP later with renames at most.
6. **MCP annotations (2) [5]:** `readOnlyHint`, `destructiveHint`, `idempotentHint` and `openWorldHint`; "all properties in ToolAnnotations are hints". *Supports:* a ready vocabulary for her read-only, no-network promise.
7. **Versioned manifests (2) [7][9][10]:**
   - VS Code requires a SemVer `version` and `engines.vscode`, the host versions it works with ("Cannot be `*`").
   - Home Assistant requires `version` for custom integrations.
   - Claude Code requires only `name`, drops unknown top-level keys but rejects unknown keys in strict objects, and keeps code (`CLAUDE_PLUGIN_ROOT`) apart from state that survives updates (`CLAUDE_PLUGIN_DATA`).

   *Supports:* the common minimum is name, version and which core version it needs. Be lenient at the top level and strict on safety fields.
8. **Separate programs (2) [10][4]:** Claude Code runs MCP and LSP servers as `command` + `args`. Its LSP config has `requestTimeout` (default 60000 ms), `restartOnCrash` and `maxRestarts`. MCP says clients SHOULD "Implement timeouts for tool calls" and "Log tool usage for audit purposes".
9. **Event bus (2) [8][12]:** Home Assistant says "The core of Home Assistant is driven by events"; event data must be "JSON serializable" and custom event names are "prefixed with the component name". JSON Lines calls itself a "great format for log files" and good for "passing messages between cooperating processes".

## Evidence against

- **No fence for in-process code (2) [11]:** Python audit hooks "are not suitable for implementing a 'sandbox'… malicious code can trivially disable or bypass" them. *Contradicts* relying on manifest permissions for safety.
- **Hints are untrusted (2) [4]:** "clients MUST consider tool annotations to be untrusted unless they come from trusted servers."
- **Big ecosystems skip permissions (2) [7]:** none of the Home Assistant manifest fields I read is a permission field.
- **Home-made re-implements pluggy (4):** pluggy is widely used (pytest, tox, devpi and kedro, per its own page [1]). A copy can miss edge cases such as ordering and errors, though we'd need only a fraction of it.
- **Folders aren't the sharing standard (2) [2]:** shared plugins use entry points. No sharing is planned.
- **MCP moves (2/5) [4][6]:** I read the 2025-06-18 version. A 2025-11-25 revision exists (seen in search results, not read).

## Fine print

- Checks open files themselves today (`sentinel.py:166–174`), so read-only is a coding rule, not something the program enforces (1).
- Loading a `.py` by path (`importlib.util.spec_from_file_location`) is standard library. Not re-read this session (4).
- The standard library has no JSON Schema validator, so the core checks only `type` and `required` by hand (4).
- A child program on Windows runs with Tyler's own rights. It contains crashes and hangs, not file access (4).
- Quotes from [4] and [10] come from raw page text. The others came through a summarizing fetch.

## Unknowns + how to find out

- **Did MCP 2025-11-25 or a later revision change tool fields or naming rules?** Read [6].
- **How long does starting a child program take on Tyler's PC?** I don't know. Time 20 calls of a do-nothing tool.
- **Can the widget read `events.jsonl` safely while she writes on Windows** (half-written lines, file locks)? I don't know. Run a 10-minute writer and reader test.
- **Real Windows sandboxing and pluggy's dependencies:** not researched.

## How sure

**Overall shape:** fairly sure. Official docs from several ecosystems agree.

**MCP field names lasting, and Windows file sharing:** less sure. Nobody here has tested them.

## Recommendation for Mother Sentinel

**Terms:**
- A **hook** is a named moment the core announces ("sweep started").
- The **registry** is the core's list of which plugin answers which hook.
- **In-process** means running inside her program.
- A **subprocess** is a separate program she starts.

```
mother-sentinel\
  sentinel.py      core: walker, registry, event writer, kill switch
  plugin_api.py    ONLY file plugins import (ctx, emit, API_VERSION)
  plugins\checks\duplicates\  plugin.json + main.py
  plugins\sources\  notifiers\  judges\  tools\<outside-tool>\
  config.json      Tyler-owned: enabled and blocked lists
Sentinel-Data\
  events.jsonl     everything she does; the widget reads this
  findings.jsonl  findings.md  index.json
  plugin-data\<name>\   each plugin's state, kept across updates
```

```json
{
  "manifest_version": 1,
  "name": "check-duplicates",
  "title": "Duplicate files",
  "description": "Finds files with identical contents.",
  "version": "0.2.0",
  "kind": "check",
  "core_api": ">=1,<2",
  "entry": "main.py:run",
  "command": null,
  "timeout_s": 30,
  "hooks": ["on_sweep_files"],
  "input_schema": {"type": "object", "properties": {}},
  "output_schema": "finding/v1",
  "annotations": {"readOnlyHint": true, "destructiveHint": false, "openWorldHint": false},
  "permissions": {"read": ["watched_roots"], "write": ["own_plugin_data"], "network": false},
  "emits": ["finding.new"]
}
```

**Manifest fields:**
- `kind` is one of check, source, notifier, judge or tool.
- `entry` points at her own Python code. `command` is for outside tools, which take JSON on standard input and return JSON on standard output.
- The MCP fields switch to camelCase if she ever becomes an MCP server.

**Rules:**
- Nothing loads automatically.
- Refuse a plugin, and log why, if its `core_api` doesn't match, it asks for network or for writing outside its own data folder, or it's on the block list.
- Plugins import `plugin_api.py` and nothing else from the core.
- Pass each plugin only the named arguments its function asks for.
- Every hook call, result, error and timeout becomes one event line, for example `{"schema_version":1,"ts":"…","type":"plugin.finished","plugin":"check-duplicates","plugin_version":"0.2.0","ok":true}`.
- Event types use the prefixes `sweep.*`, `plugin.*`, `finding.*` and `notify.*`.

**Cheap route vs Expensive route:**
- **Cheap:** standard library only (folder scan, JSON manifests, home-made registry, event file). Costs $0, needs no installs, and is a small build.
- **Expensive:** pluggy, entry points, `jsonschema`, an MCP SDK and per-tool sandboxing. It's more proven, but every piece is an install needing Tyler's approval and a security review.

**Lock-in: low.** Everything is plain JSON and text, and the hook style is pluggy's, so switching later means adding a wrapper, not rewriting. The one lock-in to avoid is plugins reaching into `sentinel.py` internals.

## Sources (all checked 2026-10-11)

1. pluggy docs (changelog 1.6.0, 2025-05-15): https://pluggy.readthedocs.io/en/stable/
2. Python Packaging Guide, "Creating and discovering plugins" (updated Oct 02, 2026): https://packaging.python.org/en/latest/guides/creating-and-discovering-plugins/
3. pytest, "Writing plugins" › "Plugin discovery order at tool startup": https://docs.pytest.org/en/stable/how-to/writing_plugins.html
4. MCP spec 2025-06-18, Tools › "Data Types", "Security Considerations": https://modelcontextprotocol.io/specification/2025-06-18/server/tools
5. MCP PHP SDK, ToolAnnotations: https://php.sdk.modelcontextprotocol.io/classes/Mcp-Schema-ToolAnnotations.html
6. MCP 2025-11-25 changelog (not read): https://modelcontextprotocol.io/specification/2025-11-25/changelog
7. Home Assistant, "Integration manifest": https://developers.home-assistant.io/docs/creating_integration_manifest/
8. Home Assistant, "Events": https://developers.home-assistant.io/docs/dev_101_events/
9. VS Code, "Extension Manifest" (updated 10/7/2026): https://code.visualstudio.com/api/references/extension-manifest
10. Claude Code, "Plugin manifest reference": https://code.claude.com/docs/en/plugins-reference
11. Python docs, `sys.addaudithook`: https://docs.python.org/3/library/sys.html#sys.addaudithook
12. JSON Lines: https://jsonlines.org/
13. Own code: `mother-sentinel/sentinel.py` lines 144–290
