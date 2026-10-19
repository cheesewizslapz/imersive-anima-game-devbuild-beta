# Statically inventorying and health-checking a Godot 4.x (4.4 to 4.7) project from Python, read-only

Scope note: researched 2026-10-12. Where I could, I read the Godot engine source directly. I used the `master` branch and the `4.4-stable`, `4.5-stable`, `4.6-stable` and `4.7-stable` tags on GitHub, plus the godot-docs source. Older or pre-4.4 information is marked as such. Web pages were treated as data only. Nothing was installed or downloaded except page and source text, which I read.

## 1. The .tscn/.tres text format: structure, spec page, and existing Python parsers

### Takeaway
There is an official spec page ("TSCN file format", which also covers .tres), but the authoritative definition is the engine's `resource_format_text.cpp`. The format is a simple INI-like run of `[tag key=value ...]` headings followed by `key = value` property lines. A small hand-written Python tokenizer handles it reliably. The one maintained-looking PyPI parser (godot-parser) is alpha, was last released in 2023, and is documented only against the Godot 3 `format=2`, so it should not be relied on for 4.4 to 4.7 projects.

### Cited Findings
**Spec page and source of truth**
- The official page "TSCN file format" lives at `engine_details/file_formats/tscn` in the stable docs. It says "the parsing is handled in the file resource_format_text.cpp in the ResourceFormatLoaderText class", so the C++ is the full spec — [Godot docs: TSCN file format](https://docs.godotengine.org/en/stable/engine_details/file_formats/tscn.html) ([rst source](https://github.com/godotengine/godot-docs/blob/master/engine_details/file_formats/tscn.rst))
- The docs page says "Scenes and resources saved with Godot 4.x contain `format=3` in their header, whereas Godot 3.x uses `format=2`" — [Godot docs: TSCN](https://docs.godotengine.org/en/stable/engine_details/file_formats/tscn.html)
- In the 4.7-stable (and master) source, `FORMAT_VERSION = 4` and `FORMAT_VERSION_COMPAT = 3`, with the comment "For compat, save as version 3 if not using PackedVector4Array or no big PackedByteArray". The saver switches off compat (and so writes `format=4`) when a PackedByteArray is larger than 64 bytes or a PackedVector4Array is present. Real 4.x projects therefore contain both `format=3` and `format=4` files — [resource_format_text.h @4.7-stable](https://github.com/godotengine/godot/blob/4.7-stable/scene/resources/resource_format_text.h); [resource_format_text.cpp (master)](https://github.com/godotengine/godot/blob/master/scene/resources/resource_format_text.cpp)
- The variant parser accepts a base64-encoded form for byte arrays ("Base64 encoded array" / "Expected base64 string, or list of numbers in constructor"). A Python tokenizer must accept `PackedByteArray("base64...")` as well as a list of numbers — [variant_parser.cpp](https://github.com/godotengine/godot/blob/master/core/variant/variant_parser.cpp)

**File descriptor (header)**
- A .tscn file has five sections, in order: file descriptor, external resources, internal resources, nodes, connections. The descriptor looks like `[gd_scene format=3 uid="uid://cecaux1sm7mo0"]`. "Scenes saved before Godot 4.6 will also have a `load_steps=<int>` attribute ... now deprecated and should be ignored if present." — [Godot docs: TSCN](https://docs.godotengine.org/en/stable/engine_details/file_formats/tscn.html)
- A .tres header is written as `[gd_resource type="<Class>" script_class="<GlobalName>" format=N uid="uid://..."]`. `script_class` is present only when the resource has a script with a global `class_name`. The body is a `[resource]` section — [resource_format_text.cpp](https://github.com/godotengine/godot/blob/master/scene/resources/resource_format_text.cpp); the ArrayMesh .tres example appears in [Godot docs: TSCN](https://docs.godotengine.org/en/stable/engine_details/file_formats/tscn.html)
- Comments start with `;`. Whitespace outside strings is not significant. Default-valued properties are not stored. Headings are `[<resource_type> key1=value1 ...]`, where the type is `ext_resource`, `sub_resource`, `node` or `connection` — [Godot docs: TSCN](https://docs.godotengine.org/en/stable/engine_details/file_formats/tscn.html)

**[ext_resource]**
- Example: `[ext_resource type="Texture2D" uid="uid://ccbm14ebjmpy1" path="res://gradient.tres" id="2_eorut"]`. Fields are type, uid, path and id. Paths are normally `res://`-absolute, but "paths relative to the TSCN file's location are also valid". Properties refer to it as `ExtResource("2_eorut")` — [Godot docs: TSCN](https://docs.godotengine.org/en/stable/engine_details/file_formats/tscn.html)
- When a referenced file is missing, the loader errors with `"[ext_resource] referenced non-existent resource at: " + path`. Otherwise, if missing resources are not set to abort, it calls `notify_dependency_error` and carries on loading. This is the "breaks silently" case — [resource_format_text.cpp](https://github.com/godotengine/godot/blob/master/scene/resources/resource_format_text.cpp)

**[sub_resource]**
- `[sub_resource type="CapsuleShape3D" id="CapsuleShape3D_fdxgg"]` has no path. It is referenced as `SubResource("id")`. "the referring resource must appear *before* the reference to it", so order matters — [Godot docs: TSCN](https://docs.godotengine.org/en/stable/engine_details/file_formats/tscn.html)

**[node]**
- Example: `[node name="PlayerCamera" type="Camera" parent="Player/Head" unique_id=1697057368]`. Other keys are `instance`, `instance_placeholder`, `owner`, `index`, `groups` and `node_paths`. The root has no `parent`. Direct children of the root use `parent="."`. Deeper parents are paths that exclude the root's own name. There must be exactly one root. `unique_id` "is only present in scenes saved with Godot 4.6 or later" — [Godot docs: TSCN](https://docs.godotengine.org/en/stable/engine_details/file_formats/tscn.html)
- `instance=` is written as an ExtResource reference (an instanced sub-scene). `instance_placeholder=` is written as a plain path string, and the saver skips placeholders when building the ext_resource list ("if is_node_instance_placeholder ... continue"). A reference graph built only from `[ext_resource]` lines will therefore miss placeholder scenes — [resource_format_text.cpp](https://github.com/godotengine/godot/blob/master/scene/resources/resource_format_text.cpp)
- `NodePath("..")`-style values hold node references inside properties. Animation tracks use `tracks/N/path = NodePath("Box:scale")` — [Godot docs: TSCN](https://docs.godotengine.org/en/stable/engine_details/file_formats/tscn.html)

**[connection] and [editable]**
- These are written by the saver as `[connection signal="..." from="..." to="..." method="..."`, plus optional `flags=N` (omitted when equal to CONNECT_PERSIST), `from_uid_path=PackedInt32Array(...)`, `to_uid_path=...`, `unbinds=N` and `binds= [...]`, then `]`. `[editable path="..."]` lines (editable children of instanced scenes) follow the connections — [resource_format_text.cpp](https://github.com/godotengine/godot/blob/master/scene/resources/resource_format_text.cpp)
- `from_uid_path` / `to_uid_path` appear in the 4.6-stable and 4.7-stable source but not in 4.4-stable or 4.5-stable. They are new in 4.6, alongside node `unique_id` — checked by grepping each tag's [resource_format_text.cpp](https://github.com/godotengine/godot/blob/4.6-stable/scene/resources/resource_format_text.cpp)
- The docs page does not document `[connection]` keys in prose. The C++ writer is the only precise reference I found — [Godot docs: TSCN](https://docs.godotengine.org/en/stable/engine_details/file_formats/tscn.html) vs [resource_format_text.cpp](https://github.com/godotengine/godot/blob/master/scene/resources/resource_format_text.cpp)

**Existing Python parsers**
- **godot-parser (PyPI)**: latest 0.1.7, released 2023-10-01. Status is "3 - Alpha", with one maintainer and an MIT license. It depends on `pyparsing>=3`. Its examples use `format=2` (Godot 3) and it does not mention `format=3`. It reports a "better error message for binary scenes", meaning binary .scn/.res are not parsed — [PyPI: godot-parser](https://pypi.org/project/godot-parser/) (release dates from the PyPI JSON API)
- **gdtoolkit** parses only GDScript, not .tscn/.tres (see Q3) — [gdtoolkit GitHub](https://github.com/Scony/godot-gdscript-toolkit)
- **godot-project-doctor (PyPI)** has its own pure-Python .tscn/.tres/.gd parser ("No Godot engine is invoked") but does not support binary `.res`/`.scn` (see Q6) — [PyPI: godot-project-doctor](https://pypi.org/project/godot-project-doctor/)

### Inferences
- **Cheap route (recommended):** write a roughly 200-line tokenizer.
  - A heading is a line beginning with `[` whose first word is a known tag (`gd_scene`, `gd_resource`, `ext_resource`, `sub_resource`, `node`, `connection`, `editable`, `resource`).
  - Parse heading key=value pairs with a string-aware scanner. Values can be quoted strings with C escapes, ints, `PackedStringArray(...)`, `[...]` arrays (`groups=[...]`) or `ExtResource("id")`.
  - Property values can span many lines (dictionaries, `_surfaces = [{...}]`, `tracks/0/keys = {...}`). Collect them with bracket-depth and string-state counting. Do not parse them fully: only regex-scan them for `ExtResource("...")`, `SubResource("...")`, `"res://..."` and `"uid://..."` tokens.
- Do not depend on `load_steps`, `unique_id` or `from_uid_path`. Treat them as optional, because 4.4/4.5 files lack the last two and 4.6+ files drop the first.
- Binary `.scn`/`.res` files cannot be parsed this way. Report them as "opaque" rather than "fine".
- godot-parser would add a dependency that is unmaintained and unverified for format=3/4. A purpose-built parser is cheaper to own.

### Gaps
- I could not find a page that formally documents `[connection]` flag values or `binds` semantics beyond the C++ writer.
- I did not confirm which Godot version first wrote `format=4`. I believe it arrived with PackedVector4Array (likely 4.3), but this is unverified because the 4.2/4.3 headers did not contain the constant where I looked.
- I did not test godot-parser against a real 4.x file. Its Godot 4 support is "unknown", not "known broken".

## 2. project.godot format (autoloads, input map, main scene, plugins) and resolving uid:// from outside the editor

### Takeaway
project.godot is a Godot ConfigFile: INI sections plus Godot Variant values (`config_version=5` in 4.7). Since 4.4, the main scene is stored as a `uid://` string. Since 4.6, autoloads are stored as `"*uid://..."`. A watcher must therefore resolve UIDs itself. That is fully doable offline by reading:
- `.uid` sidecar files (4.4+)
- the `uid=` field in `.import` files
- `.tscn`/`.tres` header `uid=` fields
- optionally `.godot/uid_cache.bin`, a simple binary list

### Cited Findings
**Config version and conversion**
- `CONFIG_VERSION = 5` in both 4.7-stable and master. Godot refuses a project whose `config_version` is newer than it supports — [project_settings.h @4.7-stable](https://github.com/godotengine/godot/blob/4.7-stable/core/config/project_settings.h); [project_settings.cpp](https://github.com/godotengine/godot/blob/master/core/config/project_settings.cpp)
- The loader converts old input actions (config_version ≤3) from plain arrays to `{"deadzone": ..., "events": [...]}`. Current input actions are stored under keys `input/<action>` with a Dictionary holding `deadzone` and `events` — [project_settings.cpp](https://github.com/godotengine/godot/blob/master/core/config/project_settings.cpp)
- The same function maps the "legacy boot splash (removed in 4.6)" setting to a new one. Project settings keys changed in 4.6 — [project_settings.cpp](https://github.com/godotengine/godot/blob/master/core/config/project_settings.cpp)

**Autoloads**
- Autoloads are keys `autoload/<Name>`. A value beginning with `*` means `is_singleton = true` (enabled as a global), and the path is the rest. A newer `autoload_prepend/<Name>` key also exists — [project_settings.cpp](https://github.com/godotengine/godot/blob/master/core/config/project_settings.cpp)
- The editor writes autoloads as `"*" + ResourceUID::path_to_uid(p_path)` and creates them with "can't load from UID or path". `path_to_uid` is present in editor_autoload_settings.cpp in 4.6-stable and 4.7-stable but not in 4.4-stable or 4.5-stable. Autoloads added in 4.6+ will look like `Name="*uid://abc..."` — [editor_autoload_settings.cpp (master)](https://github.com/godotengine/godot/blob/master/editor/settings/editor_autoload_settings.cpp)

**Main scene**
- The editor sets `application/run/main_scene` to `ResourceUID::path_to_uid(...)` (present in 4.4-stable through 4.7-stable). At startup, main.cpp handles `main_scene.begins_with("uid://")`. In `[application]` it reads `run/main_scene="uid://..."` — [editor_node.cpp](https://github.com/godotengine/godot/blob/master/editor/editor_node.cpp); [main.cpp](https://github.com/godotengine/godot/blob/master/main/main.cpp)

**Enabled plugins**
- These are read from `editor_plugins/enabled` (a PackedStringArray of plugin.cfg paths) — [editor_node.cpp](https://github.com/godotengine/godot/blob/master/editor/editor_node.cpp)

**Built-in ui_ actions**
- The built-in `ui_*` input actions are defined in engine code, not in project.godot. Examples are `ui_accept`, `ui_cancel`, `ui_left`, `ui_text_*`, `ui_filedialog_*`, `ui_graph_*`, `ui_menu` and `ui_swap_input_direction`. Code may use them without a project.godot entry — [input_map.cpp](https://github.com/godotengine/godot/blob/master/core/input/input_map.cpp)

**UID system (4.4+)**
- `.uid` files are "automatically generated by Godot when saving a script or shader" and sit beside the file as `some_file.gd.uid`. "Each imported resource in Godot has a `.import` file, which allows for storing a UID." "Godot's own scene and resource file formats store a UID in their header." You should commit `.uid` files. If they are missing on another machine, Godot falls back to paths and prints a warning for each affected reference. External moves must move the `.uid` too, and re-saving referencing scenes clears the warnings — [Godot blog: UID changes coming to Godot 4.4](https://godotengine.org/article/uid-changes-coming-to-godot-4-4/)
- A `.uid` file's content is read as `text_to_id(file->get_line())`, so the first line is the `uid://...` text. Loader support for `.uid` is in 4.4-stable but not 4.3-stable — [resource_loader.cpp](https://github.com/godotengine/godot/blob/master/core/io/resource_loader.cpp)
- A `.import` file is written as:
  ```
  [remap]
  importer="..."
  type="..."
  uid="uid://..."
  path="res://.godot/imported/..."
  [deps]
  source_file="res://..."
  dest_files=[...]
  [params]
  ...
  ```
  Source: [editor_file_system.cpp](https://github.com/godotengine/godot/blob/master/editor/file_system/editor_file_system.cpp)
- **UID text encoding.** The alphabet is `a`..`y` followed by `0`..`8`, which is 34 symbols (`char_count = 'z'-'a'` = 25, `base = char_count + ('9'-'0')` = 34). Decoding goes left to right: `uid = uid*34 + (c-'a')` for letters and `+ (c-'0'+25)` for digits, masked to 63 bits. `"uid://<invalid>"` is the sentinel — [resource_uid.cpp](https://github.com/godotengine/godot/blob/master/core/io/resource_uid.cpp)
- **UID cache.** The cache file is `<project data path>/uid_cache.bin`, i.e. `.godot/uid_cache.bin`. Binary layout: `u32 entry_count`, then for each entry `u64 id`, `u32 len` and `len` bytes of a UTF-8 path. The editor can also append to it — [resource_uid.cpp](https://github.com/godotengine/godot/blob/master/core/io/resource_uid.cpp)
- The global class cache path is `<project data path>/global_script_class_cache.cfg`, i.e. `.godot/global_script_class_cache.cfg` — [project_settings.cpp](https://github.com/godotengine/godot/blob/master/core/config/project_settings.cpp)
- **Prior art for resolution.** godot-project-doctor resolves `uid://` "from `.uid` sidecar files, `.import` files, and `.godot/uid_cache.bin`". It notes the last is "a best-effort parse that fails silently" — [PyPI: godot-project-doctor](https://pypi.org/project/godot-project-doctor/)

### Inferences
**Recommended uid to path resolution (pure Python, read-only)**
1. Walk the project, skipping `.godot/`. Collect:
   - each `X.uid` → (uid on line 1 → `X`)
   - each `X.import` → (`[remap] uid=` → `X`)
   - each `.tscn`/`.tres` header `uid=` → that file
2. Treat any UID claimed by two files as a DUPLICATE_UID finding.
3. Use `.godot/uid_cache.bin` only as a fallback and stale-hint. It reflects the last editor session, not the current disk.
4. When an `[ext_resource]` has both uid and path, check both:
   - uid resolves and path exists and they agree: OK
   - uid resolves but the path is stale: "moved outside editor" warning, which Godot tolerates
   - the uid is unknown but the path exists: "missing .uid / warning on clone"
   - neither: broken

**Parsing project.godot**
- Python's `configparser` will choke on multi-line Variant values such as the `[input]` dictionaries. Use the same bracket-depth line collector as for .tscn, keeping `section/key` names.
- Values needed: `[application] run/main_scene`, `[autoload]`, `[input]`, `[editor_plugins] enabled`, and `[autoload_prepend]` if present.
- Input action names are the keys under `[input]`.
- Event objects appear as `Object(InputEventKey,...)` text. Regex them only if you need key bindings.

**Endianness of uid_cache.bin**
- Godot's StreamPeerBuffer/FileAccess default is little-endian. This is an inference to verify against one real file (`struct.unpack('<I')`, `'<Q'`).

### Gaps
- I did not find official docs (beyond source) that state autoloads switched to `uid://` storage in 4.6. This is inferred from the stable-tag source diff.
- I did not verify whether the editor auto-creates missing `.uid` files during a headless `--import` scan. If it does, a headless import writes into the source tree, not just `.godot/` (see Q5).

## 3. gdtoolkit (gdlint, gdformat, gdparse) for GDScript 2 parsing

### Takeaway
gdtoolkit 4.x is the only mature Python GDScript-2 parser. Its latest release is 4.5.0 (2025-10-09), which added Godot 4.5's `@abstract` and variadic functions. It parses with a Lark grammar and gives a lossless parse tree, not a semantic AST. Rules include `classname_stmt`, `extends_stmt` (name or string path), `signal_stmt`, `func_def`/`func_header`, `class_def`, `enum_stmt`, `const_stmt`, `class_var_stmt` and `annotation`. It has had no release since Godot 4.6/4.7, so any newer syntax may fail to parse.

### Cited Findings
**Releases and install**
- Install for Godot 4 with `pip3 install "gdtoolkit==4.*"` or `pipx install "gdtoolkit==4.*"`; use `"gdtoolkit==3.*"` for Godot 3.
- The tools are gdlint (static analysis/linter), gdformat (formatter), gdparse (parser, "for debugging and educational purposes", "outputs a tree that represents your code's structure") and gdradon (cyclomatic complexity).
- The README warns "Formatting may lead to data loss". Never run gdformat from a read-only watcher.
- Source: [gdtoolkit GitHub README](https://github.com/Scony/godot-gdscript-toolkit)
- PyPI shows the latest version as 4.5.0 (uploaded 2025-10-09). Earlier 4.x releases: 4.3.4 (2025-06-29), 4.3.3 (2024-11-02), 4.3.2 (2024-10-20). It requires Python ≥3.7. Dependencies are pinned: `lark[regex]==1.2.2`, `docopt-ng==0.9.0`, `pyyaml>=5.1`, `radon==6.0.1`, `setuptools` — [PyPI JSON: gdtoolkit](https://pypi.org/project/gdtoolkit/)

**Changelog: GDScript-2 coverage**
- 4.5.0 added `@abstract` functions and variadic functions.
- 4.3.2 added multi-statement lambdas and typed dictionaries.
- 4.3.0 added string-based unique node names, `get():` property syntax and guarded match branches.
- 4.0.0 added await, typed arrays, annotations, unique node names and inline lambdas.
- 4.1.0 added `static` class variables and `not in`.
- Source: [gdtoolkit CHANGELOG](https://github.com/Scony/godot-gdscript-toolkit/blob/master/CHANGELOG.md)

**Grammar rules (useful for an inventory)**
- `classname_stmt: "class_name" NAME`
- `extends_stmt: "extends" (NAME | string) ("." NAME)*`, so `extends "res://x.gd"` paths are captured
- `signal_stmt: "signal" NAME [signal_args]`
- `func_header: "func" NAME func_args ["->" TYPE_HINT] ":"`
- `class_def` (inner classes), `enum_stmt`/`enum_named`, `const_stmt`, `class_var_stmt` variants and `annotation: "@" NAME [annotation_args]`
- I found no dedicated rule for `preload`/`load`. They parse as ordinary call expressions with string arguments.
- Source: [gdtoolkit grammar gdscript.lark](https://github.com/Scony/godot-gdscript-toolkit/blob/master/gdtoolkit/parser/gdscript.lark)

**README gaps**
- The README gives no Python minimum beyond "python3 and pip" and no Windows-specific notes — [gdtoolkit GitHub README](https://github.com/Scony/godot-gdscript-toolkit)

### Inferences
**What gdtoolkit buys over regex**
- Correct handling of multi-line strings, comments, inner classes (an inner `func` is not a top-level method) and lambdas.
- Exact function lists for the "signal connected to a missing method" check.

**Cost and risk**
- It is an extra pure-Python dependency, with lark pinned exactly at 1.2.2, which could conflict with other packages in Mother Sentinel's environment. Put it in its own venv or pipx.
- A parse failure on new 4.6/4.7 syntax must degrade to the regex path and be reported as "parser-unsupported file", not as "broken script".
- A security review applies before installing (the owner's rules require vetting outside packages).

**Cheap regex fallback, good enough for most inventory fields**
- `^class_name\s+(\w+)` (top level, column 0)
- `^extends\s+(\S+)`
- `^\s*signal\s+(\w+)`
- `^\s*(?:static\s+)?func\s+(\w+)`
- `\b(?:pre)?load\(\s*["']((?:res|uid)://[^"']+)["']`
- `ResourceLoader\.load\(\s*["'](...)["']`
- string-literal `"res://..."` anywhere

Indentation tells you whether a `func` is inside an inner `class`.

**Engine-accurate alternative (heavier)**
- `godot --doctool <out> --gdscript-docs <path>` makes the engine itself extract classes, methods and signals from GDScript into XML (see Q5). It is an editor-build option and writes output files.

### Gaps
- I found no gdtoolkit issue or release note confirming or denying support for any GDScript syntax added in Godot 4.6 or 4.7. The GitHub API was unavailable in this session and search returned nothing specific.
- I did not run gdparse on Windows to confirm install or behaviour there. The README has no Windows notes.
- I did not verify exact call-expression node names in the parse tree (e.g. `standalone_call`, `getattr_call`). Confirm against gdparse output before coding the walker.

## 4. Silent-breakage checks worth doing (method, data source, false-positive risks)

### Takeaway
Every requested check can be done statically from the files above. Most are reliable. The three that need care are:
- Signal targets, which need the inherited script chain and engine built-in methods.
- "Unused" assets, which are always "candidates" because of dynamic loads and project-settings references.
- Input actions, which need to exclude the engine's built-in `ui_*` actions.

The prior-art tool godot-project-doctor already implements a 14-rule version of this list in pure Python, which validates the approach.

### Cited Findings
**Prior-art rule set (godot-project-doctor 0.8.3)**
- Errors: `MISSING_EXT_RESOURCE` (a .tscn/.tres/.gd references a nonexistent path), `MISSING_AUTOLOAD`, `MISSING_MAIN_SCENE`, `CIRCULAR_DEPENDENCY`.
- Warnings: `DUPLICATE_UID`, `BROKEN_SIGNAL_CONNECTION` ("Inherited methods are not checked"), `UNDEFINED_INPUT_ACTION` (`Input.is_action_*()` / `get_action_strength()` with undeclared action; "Built-in `ui_*` actions are excluded"), `UNUSED_AUTOLOAD`, `UNUSED_ASSET_CANDIDATE`, `UNUSED_SCRIPT` ("Dynamically loaded or tool scripts may be false positives"), `LARGE_TEXTURE`, `LARGE_AUDIO`.
- Info: `NO_MAIN_SCENE`, `NO_EXPORT_PRESETS`.
- It ignores `addons/` and `script_templates/` by default.
- Stated limits: dynamic `load()` with variable paths is undetectable, and binary .res/.scn are unsupported.
- Source: [PyPI: godot-project-doctor](https://pypi.org/project/godot-project-doctor/)

**Other tools' checks and warnings**
- A Godot 4.7.2-tested editor addon (also named "Godot Project Doctor", by a different author) checks broken resource paths, missing resources, missing scripts, invalid or unresolved UIDs, empty script files and a missing main scene. v0.3.0 (Sept 12, 2026) added duplicate UIDs and possibly-unused resources — [Godot Forum: Godot Project Doctor addon](https://forum.godotengine.org/t/godot-project-doctor-scan-your-project-for-broken-paths-missing-resources-invalid-uids/143847)
- Godot Resource Cleaner warns that static analysis misses files loaded through "string paths in load(), preload(), etc.". It also warns that assets referenced only from Project Settings (main scene, app icon, splash) can falsely appear unused, and it uses a "Keep List" for exclusions. Its Clean tool removes "orphaned `.import` and `.uid` files" — [itch.io: Godot Resource Cleaner](https://freetimedev.itch.io/godot-resource-cleaner)

**Engine behaviours behind several checks**
- Missing ext_resources are tolerated at load time unless abort-on-missing is set (`notify_dependency_error`). Missing scripts and sub-scenes are a real "silent" class — [resource_format_text.cpp](https://github.com/godotengine/godot/blob/master/scene/resources/resource_format_text.cpp)
- Built-in `ui_*` actions live in engine code (`input_map.cpp`), not project.godot — [input_map.cpp](https://github.com/godotengine/godot/blob/master/core/input/input_map.cpp)
- `instance_placeholder` scenes are stored as plain path strings, not ext_resources — [resource_format_text.cpp](https://github.com/godotengine/godot/blob/master/scene/resources/resource_format_text.cpp)
- Missing or uncommitted `.uid` files cause path fallback plus warnings, not errors — [Godot blog: UID changes 4.4](https://godotengine.org/article/uid-changes-coming-to-godot-4-4/)

### Inferences
Each check below lists its method, its confidence and its false-positive risks.

1. **Missing ext_resource / uid**
   - Method: for every `[ext_resource]` in .tscn/.tres, resolve uid and/or path (relative paths are relative to the file) and test existence. Also check `.import` `source_file` existence.
   - Confidence: high.
   - Extra: add a case-mismatch check (the path exists only case-insensitively). Windows tolerates it, but exported packs and Linux/Android likely do not. This exported-pack claim is my inference and is unverified.
2. **Script attached but missing**
   - Method: find a node or `[resource]` property `script = ExtResource("id")` where the ext_resource `type="Script"` path or uid is missing. Also check `.tres` `script_class=` names that no `class_name` defines.
   - Confidence: high.
3. **Signal connection to a nonexistent method**
   - Method: for each `[connection]`, resolve `to` relative to the scene root (`"."` = root, or a path under the root) to a `[node]`. Find its `script` (and for instanced nodes, the instanced scene's root script). Collect `func` names, following the `extends` chain through `class_name` and `res://` paths to the top.
   - If the method is still not found, it may be an engine built-in (e.g. `queue_free`, `hide`). Check against an engine method list from `godot --dump-extension-api` (Q5), or report "unverified" instead of "broken".
   - Confidence: high once inheritance and built-ins are handled; medium without them. godot-project-doctor admits to false negatives on inherited methods.
   - Also flag `from`/`to` paths that point to no node in the scene, a cheap and high-value check.
4. **Autoload pointing to a missing file**
   - Method: in `[autoload]`, strip the leading `*`, resolve `uid://` (4.6+ format) or `res://`, and test existence. Also report autoload names never referenced in any .gd (UNUSED_AUTOLOAD).
   - Confidence: high.
5. **Main scene and enabled plugins**
   - Method: resolve `run/main_scene` (often `uid://`). For each `editor_plugins/enabled` entry, check that plugin.cfg exists and that its `script=` file exists.
   - Confidence: high.
6. **Unused scenes, scripts and assets (always "candidates")**
   - Method: build a directed reference graph whose edges come from:
     - ext_resource paths
     - `instance_placeholder` strings
     - `"res://"` and `"uid://"` string literals in .gd, .tscn, .tres and JSON data
     - `class_name` usages in .gd
     - project.godot values (main scene, autoloads, icon, splash, themes, bus layout, any `res://` string)
     - export_presets.cfg
   - Report nodes with no inbound edges, excluding `addons/` and `.godot/`.
   - Confidence: medium. Dynamic `load("res://levels/" + name + ".tscn")` makes false positives unavoidable. Optionally detect string-concatenated `res://` prefixes and mark everything under that folder "possibly dynamic".
7. **load()/preload() string paths that do not exist**
   - Method: regex or gdtoolkit literal-arg calls (including `uid://`) checked against disk and the UID map. Also check `.tres` and JSON strings.
   - Confidence: high for literals. Variable paths are out of scope and should be counted and reported as "N dynamic loads not checked".
8. **Input actions used vs. defined**
   - Method: gather `[input]` keys. In code, gather string or StringName (`&"jump"`) first arguments of `Input.is_action_pressed/just_pressed/just_released/get_action_strength/get_action_raw_strength/get_axis/get_vector`, `event.is_action*`, `InputMap.*` and `action_press/release`. `get_axis` and `get_vector` take 2 or 4 action names.
   - Report actions used but undefined (excluding built-in `ui_*` from input_map.cpp) and actions defined but never used.
   - Confidence: medium-high. Actions built from variables, and remapping UIs that iterate `InputMap.get_actions()`, are false-positive sources.
9. **Duplicate class_name**
   - Method: top-level `class_name X` across all .gd files.
   - Also flag a class_name equal to an autoload name or an engine class name. These clash at load time; this is my inference and should be verified with a quick Godot test.
   - Confidence: high for duplicates.
10. **Extra cheap checks**
    - DUPLICATE_UID across `.uid`, `.import` and headers.
    - Orphan `.uid` or `.import` files whose source is gone (Resource Cleaner treats these as cleanup targets).
    - A .gd or .gdshader with no `.uid` sidecar in a 4.4+ project, meaning the file was probably not committed.
    - Scenes with zero or several roots (a node without `parent`).
    - `SubResource` used before definition.
    - `[connection]` to a node path not in the scene.
    - JSON data files that fail `json.loads`.
    - Binary .scn/.res counted as "opaque".
11. **Tests (GdUnit4)**
    - Inventory statically: files that `extends GdUnitTestSuite` and count `func test_*` in them. Check that `addons/gdUnit4` is present and enabled in `editor_plugins/enabled`.
    - For last-run status, read the newest `res://reports/.../results.xml` (JUnit) without running anything.
    - Note: the `extends GdUnitTestSuite` / `test_` convention comes from my knowledge of GdUnit4 and was not confirmed on the pages fetched (see Q6).

### Gaps
- I did not find an authoritative list of every project.godot key that can hold a resource path. The list in item 6 is from experience; a robust approach regex-scans all `res://` and `uid://` strings in project.godot.
- I did not verify engine behaviour for a class_name that shadows an autoload or engine class in 4.7.
- I found no source quantifying false-positive rates of "unused asset" detection on real projects.

## 5. Godot headless options: what is safe and read-only, and what writes to .godot/ or the project

### Takeaway
Only `--script <file> --check-only` (with `--headless`) is close to read-only, and it checks one script per launch. It also fails on `class_name` and autoload references unless the `.godot/` class cache already exists, which requires a prior editor or import run. Everything else useful (`--import`, `--export-*`, `--editor`, `--build-solutions`) starts the editor and writes `.godot/` and possibly project files. To keep Mother Sentinel strictly read-only, run Godot only against a throwaway copy of the project in a temp folder, or not at all.

### Cited Findings
**Options from the command-line reference**
- `--headless`: "Enable headless mode (`--display-driver headless --audio-driver Dummy`). Useful for servers and with `--script`."
- `-s, --script <script>`: "Run a script" (a res:// path or absolute path).
- `--check-only`: "Only parse for errors and quit (use with `--script`)."
- `--import`: "Starts the editor, waits for any resources to be imported, and then quits. Implies `--editor` and `--quit`."
- `--export-debug` and `--export-pack` "Imply `--import`".
- `--recovery-mode` (editor): "disables ... tool scripts, editor plugins, and GDExtension addons".
- `--doctool [<path>]` with `--gdscript-docs <path>`: "generate API reference from the inline documentation in the GDScript files found in `<path>`".
- `--dump-extension-api`: "Generate JSON dump of the Godot API ... named "extension_api.json" in the current folder".
- `--log-file`: "Write output/error log to the specified path instead of the default location defined by the project".
- `--path <directory>`: point at the project.
- `--upwards`: search parent directories for project.godot.
- Source: [Godot docs: Command line tutorial](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html) ([rst source](https://github.com/godotengine/godot-docs/blob/master/tutorials/editor/command_line_tutorial.rst))

**What --check-only actually does**
- In 4.7-stable main.cpp, `--check-only` loads the single `--script` resource and immediately returns `script_res->is_valid() ? EXIT_SUCCESS : EXIT_FAILURE`. It gives a pass/fail exit code per script, with parse errors on stderr — [main.cpp @4.7-stable](https://github.com/godotengine/godot/blob/4.7-stable/main/main.cpp)

**CI experience (Godot 4.2.2, older)**
- Running `--check-only` over all scripts failed with "Identifier not found: Globals" (an autoload) and "Could not find type "CameraRigTP" in the current scope" (class_name types). No fix was posted — [Godot Forums: CI validate all GDScript](https://godotforums.org/d/40011-ci-validate-all-gdscript)

**Writes to .godot/**
- The UID cache is written to `.godot/uid_cache.bin` (`save_to_cache` creates the dir if needed). The class-name cache lives at `.godot/global_script_class_cache.cfg`. `.import` files and `.godot/imported/...` targets are written by the editor file system during import — [resource_uid.cpp](https://github.com/godotengine/godot/blob/master/core/io/resource_uid.cpp); [project_settings.cpp](https://github.com/godotengine/godot/blob/master/core/config/project_settings.cpp); [editor_file_system.cpp](https://github.com/godotengine/godot/blob/master/editor/file_system/editor_file_system.cpp)

**GdUnit4's CLI also writes**
- It writes reports to `res://reports/` (keeps the last 20, deleting older ones) as `index.htm` and `results.xml`.
- It needs a `GODOT_BIN` env var (Windows: `setx GODOT_BIN ...`).
- Exit codes: 0 = pass, 100 = failures, 101 = warnings.
- Source: [GdUnit4 docs: Command Line Tool](https://godot-gdunit-labs.github.io/gdUnit4/latest/advanced_testing/cmd/)

### Inferences
**Safety tiers for Mother Sentinel**
- **Tier 0 (pure Python on the live project):** read-only, zero risk, instant. Covers everything in Q4 except engine-accurate script compilation.
- **Tier 1 (Godot on a temp copy):** robocopy the project, including the existing `.godot/` so the class cache and imports are warm, to `%TEMP%\sentinel_godot\<hash>`. Then run there:
  - `godot --headless --path <copy> --import`, which refreshes caches in the copy
  - a single `--headless --script res://_sentinel_check.gd` tool script that iterates all `.gd` files, `load()`s each and reports `is_valid()` / `can_instantiate()` failures
  
  Discard the copy afterwards. Booting once is far faster than one Godot launch per script. Cost: disk copy time, a few seconds of CPU and GPU (the RTX 4060 is irrelevant in headless mode), and the risk that project `@tool` scripts, editor plugins or GDExtensions execute code during import. `--recovery-mode` is documented to disable those but is an editor-start option; whether it combines with `--import` is unverified.
- **Tier 1b (once per Godot version):** `godot --headless --dump-extension-api` run with the working directory set to a temp folder. It produces `extension_api.json`, the full engine class, method and signal list, which makes the "signal → built-in method" check exact. Cache it keyed by Godot version (4.7.2).
- **Never run against the live project:** `--import`, `--editor`, `--export-*`, `--build-solutions`, `--convert-3to4`, the GdUnit4 runner (writes `res://reports/`), and gdformat.

**Other notes**
- Even `--check-only` on the live project likely writes Godot's own log files to the user data directory (outside the project). Pass `--log-file` pointing to a temp path to control that. Whether the default log lives outside the project is my inference from the "default location defined by the project" wording.

### Gaps
- I could not confirm from source or docs whether a headless `--import` on a 4.4+ project creates missing `.uid` sidecars or rewrites `.import`/`.tscn` files in the source tree. Assume it can, so use the temp-copy rule.
- I did not confirm whether `--headless --script` with `--check-only` on the live project creates `.godot/` when it is absent.
- I did not confirm whether `--recovery-mode` can be combined with `--import`/`--headless` to block `@tool` code during a temp-copy import.
- `--doctool --gdscript-docs` behaviour (whether it needs `--path`, and what it writes) was not tested.

## 6. Prior art: unused-resource finders, dependency viewers, CI linters

### Takeaway
The closest prior art is godot-project-doctor (PyPI, pure Python, MIT, 0.8.3, June 2026). It already does the static rule set, outputs JSON and SARIF, and even has a `context` command that writes a Markdown report "for AI assistants". That is very close to Mother Sentinel's goal, so it is a good design reference to read, not necessarily to install. The editor itself has an Orphan Resource Explorer and a dependency ("Owners") editor, and several editor addons exist, but those run inside Godot and are not usable from an external watcher.

### Cited Findings
**godot-project-doctor (gdoctor)**
- Self-description: "A deterministic CLI auditor for Godot 4 projects", "Not an AI tool. Pure static analysis".
- Commands: `gdoctor scan`, `gdoctor graph` (text or mermaid dependency graph) and `gdoctor context` (a Markdown report for AI assistants).
- Output formats are text, json (`schema_version` 1.2 with `refs[].resolved_path` and `resolved_via`), markdown and SARIF 2.1.0 (with a GitHub Action). It supports baseline suppression and per-check severity overrides.
- Packaging: Python ≥3.11, core dependency only `click>=8.0.0`. Version 0.8.3 was released 2026-06-01, with three versions that day. There is one maintainer, the project is pre-1.0, and it was uploaded with twine rather than Trusted Publishing.
- Source: [PyPI: godot-project-doctor](https://pypi.org/project/godot-project-doctor/)

**Editor addons**
- The "Godot Project Doctor" editor addon (a different project, by forum user mrseghiour, $3.99 on itch.io, tested with 4.7.2) has GDScript "written with substantial AI assistance" according to a forum reply — [Godot Forum thread](https://forum.godotengine.org/t/godot-project-doctor-scan-your-project-for-broken-paths-missing-resources-invalid-uids/143847)
- Godot Resource Cleaner is an editor addon at v0.8.1-beta for Godot 4.x, updated 2026-09-03, "name your own price". It scans "at the file system level", which finds non-imported `.blend`/`.psd`/`.aseprite` files. It has a Keep List and a Clean tool for orphaned `.import`/`.uid` files — [itch.io: Godot Resource Cleaner](https://freetimedev.itch.io/godot-resource-cleaner)
- Search also surfaced "Scene Dependency Viewer" and "Asset Audit" (mesh-lab, on the Godot store) and "Import Cleaner" (Asset Library). I did not read these pages, so their features are unverified — [store: scene dependency viewer](https://store.godotengine.org/asset/mesh-lab/scene-dependency-viewer/); [store: asset audit](https://store.godotengine.org/asset/mesh-lab/asset-audit/); [Asset Library: Import Cleaner](https://www.godotengine.org/asset-library/asset/edit/13468)

**Built into the engine**
- The editor has an "Orphan Resource Explorer" dialog ("Resources Without Explicit Ownership:"). Its dependency editor shows "Owners of: %s" and offers "Fix Dependencies" — [dependency_editor.cpp](https://github.com/godotengine/godot/blob/master/editor/file_system/dependency_editor.cpp)

**Testing framework**
- GdUnit4 6.2.0 (MIT) is listed on the Asset Library as built on "Godot v4.5.stable" and dated 2026-07-30. It offers a command-line tool to "Run tests outside the Godot editor for CI/CD pipelines" with HTML and JUnit XML reports — [Godot Asset Library: GdUnit4](https://godotengine.org/asset-library/asset/4390)
- The GdUnit4 CLI is `addons/gdUnit4/bin/GdUnitCmdTool.gd` via `runtest.cmd`/`runtest.sh`, with options `-a <dir|suite>`, `-i <ignore>`, `-c` (continue), `-conf` (config file) and `-rd`/`-rc` (report directory and count) — [GdUnit4 docs: Command Line Tool](https://godot-gdunit-labs.github.io/gdUnit4/latest/advanced_testing/cmd/)

**Linters**
- gdtoolkit's gdlint is the standard GDScript linter (style and structure, not cross-file references) — [gdtoolkit GitHub](https://github.com/Scony/godot-gdscript-toolkit)

### Inferences
**How to use godot-project-doctor**
- Treat it as a reference design. Its rule names, JSON schema (`refs[].resolved_path` / `resolved_via`) and "context for AI" report are a good template for Mother Sentinel's Godot plug-in output.
- Installing it would need a security review: it is a single-maintainer 0.x release that is not trusted-published. It also requires Python 3.11+, so check the Python version Mother Sentinel runs on.
- A low-risk middle path is to read its source on GitHub (chamcat97/godot-project-doctor) and reimplement the few rules needed in Mother Sentinel's own parser. That avoids a runtime dependency.

**Editor-side tools**
- The editor addons and the built-in Orphan Resource Explorer confirm that "unused" detection is inherently a candidate list needing a keep or ignore list. Mother Sentinel should support an allowlist file, e.g. `sentinel_keep.txt`.

**Route summary (cheap → heavy)**
- **Pure-Python regex and INI parsing:** free, instant and read-only. Covers about 90% of the checks.
- **Adding gdtoolkit:** one pinned pure-Python dependency. It gives exact function and class structure but can lag new syntax.
- **Godot headless on a temp copy:** engine-accurate compile errors and the class cache. It costs a copy and some seconds of compute, and risks project `@tool` or plugin code running.

The AI that later writes build plans needs findings tagged with confidence (`confirmed` / `candidate` / `unverified`) and route (`static` / `engine`) so it does not plan work around false positives.

### Gaps
- I did not read the godot-project-doctor source code, so its parser's handling of format=4, `unique_id`, `from_uid_path` and the 4.6+ `*uid://` autoloads is unknown.
- GdUnit4's exact supported Godot range for 4.6/4.7 was not stated on the pages fetched; the Asset Library listing says it was built on 4.5.
- I found no maintained Godot-4 CI linter (GitHub Action) that does cross-file reference checking, other than gdoctor's SARIF action.
