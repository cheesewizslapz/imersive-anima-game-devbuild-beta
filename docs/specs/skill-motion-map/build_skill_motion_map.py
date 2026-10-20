#!/usr/bin/env python3
"""Build the skill-to-motion map from canon data files.

Reads the canon class ability files and archetype_rules.json, assigns each
ability to one of the 30 animation archetypes by the rules, compares the
result with the hand-made map in the 2026-10-19 weapon/skill research report,
and writes a CSV plus a Markdown spec.

Run from anywhere (stdlib only):
    python -I docs/specs/skill-motion-map/build_skill_motion_map.py
    python -I docs/specs/skill-motion-map/build_skill_motion_map.py --check

--check rebuilds in memory and exits 1 if the files on disk differ.
Paths are resolved from this script's own location, never the working folder.
The script holds no skill names: every decision comes from the rules file.
"""

import argparse
import csv
import hashlib
import io
import json
import re
import sys
from collections import Counter, OrderedDict
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
DONE_MARKER = "SKILL_MOTION_MAP_DONE"

LIST_KEYS = {"activation", "mode", "effective_mode", "mode_shape_conflict", "family", "shape",
             "combat_kind", "kind", "level"}
OTHER_KEYS = {"coefficient_min", "coefficient_max", "effect_re",
              "effect_not_re", "name_re"}
TEXT_KEYS = {"effect_re", "name_re"}
CONF_RANK = {"low": 1, "medium": 2, "high": 3}
CODE_RE = re.compile(r"\b([A-Z]{2})\b")


class BuildError(Exception):
    pass


# ---------------------------------------------------------------- loading

def find_repo_root(start):
    for folder in [start] + list(start.parents):
        if (folder / "AGENTS.md").is_file() and (folder / "docs").is_dir():
            return folder
    raise BuildError("repo root (folder with AGENTS.md) not found above " + start.name)


def read_csv(path):
    with open(path, encoding="utf-8-sig", newline="") as handle:
        return list(csv.DictReader(handle))


def sha12(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()[:12]


def load_rules(path):
    with open(path, encoding="utf-8") as handle:
        rules = json.load(handle)
    codes = [a["code"] for a in rules["archetypes"]]
    if len(codes) != 30 or len(set(codes)) != 30:
        raise BuildError("rules file must list 30 unique archetype codes, found %d" % len(set(codes)))
    seen = set()
    for rule in rules["rules"]:
        rid = rule.get("id")
        if not rid or rid in seen:
            raise BuildError("missing or repeated rule id: %r" % rid)
        seen.add(rid)
        if not isinstance(rule.get("tier"), int):
            raise BuildError(rid + ": tier must be an integer")
        unknown = set(rule["when"]) - LIST_KEYS - OTHER_KEYS
        if unknown:
            raise BuildError(rid + ": unknown condition keys " + ", ".join(sorted(unknown)))
        for key in LIST_KEYS & set(rule["when"]):
            if not isinstance(rule["when"][key], list):
                raise BuildError(rid + ": condition %s must be a list" % key)
        if ("archetype" in rule) == ("open" in rule):
            raise BuildError(rid + ": give exactly one of 'archetype' or 'open'")
        named = []
        if "archetype" in rule:
            named.append(rule["archetype"])
            if rule.get("confidence") not in CONF_RANK:
                raise BuildError(rid + ": confidence must be high, medium or low")
        else:
            named += rule["open"].get("candidates", [])
            for cands in rule["open"].get("candidates_by_family", {}).values():
                named += cands
            if not named:
                raise BuildError(rid + ": open rule names no candidates")
            if not isinstance(rule["open"].get("label_note", ""), str):
                raise BuildError(rid + ": label_note must be text")
        if "provisional" in rule:
            named.append(rule["provisional"]["archetype"])
        for code in named:
            if code not in codes:
                raise BuildError(rid + ": unknown archetype code " + code)
        if not rule.get("why"):
            raise BuildError(rid + ": every rule needs a 'why'")
    eff = rules.get("effective_mode")
    if not isinstance(eff, dict) or not isinstance(eff.get("shape_overrides"), dict) or not eff.get("why"):
        raise BuildError("rules file needs effective_mode with shape_overrides and why")
    guard = rules.get("report_guard")
    if not isinstance(guard, dict) or not isinstance(guard.get("tiers"), list) or not guard.get("ref"):
        raise BuildError("rules file needs report_guard with tiers and ref")
    for q in rules.get("report_non_archetype_questions", []):
        if not all(q.get(k) for k in ("re", "topic", "ref")):
            raise BuildError("each report_non_archetype_questions entry needs re, topic and ref")
        re.compile(q["re"])
    return rules


# ---------------------------------------------------------------- canon join

def build_class_info(rules, classes_rows, weapon_rows):
    names = OrderedDict((r["id"], r["name"]) for r in classes_rows)
    forms_by_class = {name: [] for name in names.values()}
    for row in weapon_rows:
        for cname in json.loads(row["classes"]):
            if cname not in forms_by_class:
                raise BuildError("weapon form %s names unknown class %s" % (row["name"], cname))
            forms_by_class[cname].append(row["name"])
    family_of = {}
    for cname, forms in forms_by_class.items():
        fams = set()
        for form in forms:
            if form not in rules["form_family"]:
                raise BuildError("form %s missing from form_family in rules" % form)
            fam = rules["form_family"][form]
            if fam != "offhand":
                fams.add(fam)
        if len(fams) != 1:
            raise BuildError("class %s spans families %s; add a rule" % (cname, sorted(fams)))
        family_of[cname] = fams.pop()
    return names, forms_by_class, family_of


def join_abilities(rules, abilities, targeting, contracts, class_names, forms_by_class, family_of):
    checks = []
    targ_by = {r["ability_id"]: r for r in targeting}
    exec_by = {r["ability"]: r for r in contracts}
    ids = [r["id"] for r in abilities]
    checks.append(("rows in class_abilities / ability_targeting / ability_execution_contracts",
                   "%d / %d / %d" % (len(abilities), len(targeting), len(contracts)),
                   len(abilities) == len(targeting) == len(contracts)))
    same_ids = set(ids) == set(targ_by) == set(exec_by) and len(set(ids)) == len(ids)
    checks.append(("same ability ids in all three files, no repeats", "yes" if same_ids else "NO", same_ids))
    if not same_ids:
        raise BuildError("ability ids differ between the three canon files")
    name_counts = Counter(r["name"] for r in abilities)
    dup = sorted(n for n, c in name_counts.items() if c > 1)
    checks.append(("ability names unique", "yes" if not dup else ", ".join(dup), not dup))

    mismatch = Counter()
    joined = []
    for row in abilities:
        aid = row["id"]
        t = targ_by[aid]
        e = exec_by[aid]
        embedded = json.loads(row["targeting_policy"])
        exec_target = json.loads(e["targeting"])
        flags = []
        pairs = [
            ("class_id", row["class_id"], t["class_id"]),
            ("class_id (contracts)", row["class_id"], e["class_id"]),
            ("level vs unlock_level", row["level"], e["unlock_level"]),
            ("resource_cost vs cost", row["resource_cost"], e["cost"]),
            ("cooldown vs cooldown_seconds", row["cooldown"], e["cooldown_seconds"]),
            ("targeting mode (embedded vs ability_targeting)", embedded["mode"], t["mode"]),
            ("targeting mode (contracts vs ability_targeting)", exec_target["mode"], t["mode"]),
            ("default_fallback", embedded["default_fallback"], t["default_fallback"]),
            ("status_effects vs status_ids", json.loads(row["status_effects"] or "[]"), json.loads(e["status_ids"] or "[]")),
            ("interaction_contract_ids vs combo_contract_ids", json.loads(row["interaction_contract_ids"] or "[]"), json.loads(e["combo_contract_ids"] or "[]")),
            ("name", row["name"], t["name"]),
        ]
        for label, left, right in pairs:
            if left != right:
                mismatch[label] += 1
                flags.append("%s differs" % label)
        act_text = row["activation_mode"]
        if act_text not in rules["activation_aliases"]:
            raise BuildError(aid + ": activation_mode not in rules: " + act_text)
        shape_text = row["target_shape"]
        if shape_text not in rules["shape_aliases"]:
            raise BuildError(aid + ": target_shape not in rules: " + shape_text)
        shape = rules["shape_aliases"][shape_text]
        mode = t["mode"]
        effective = rules["effective_mode"]["shape_overrides"].get(shape, mode)
        conflict = effective != mode
        if conflict:
            flags.append("targeting mode %s but target_shape %s (reach %s m)" % (mode, shape, row["base_reach_m"]))
        cname = class_names.get(row["class_id"])
        if cname is None:
            raise BuildError(aid + ": unknown class " + row["class_id"])
        joined.append({
            "id": aid,
            "class_id": row["class_id"],
            "class_name": cname,
            "name": row["name"],
            "level": int(row["level"]),
            "kind": row["kind"],
            "combat_kind": row["combat_kind"],
            "activation": rules["activation_aliases"][act_text],
            "mode": mode,
            "effective_mode": effective,
            "mode_shape_conflict": conflict,
            "shape": shape,
            "coefficient": float(row["coefficient"]),
            "cooldown": int(float(row["cooldown"])),
            "reach": row["base_reach_m"],
            "effect": row["effect"],
            "family": family_of[cname],
            "forms": forms_by_class[cname],
            "flags": flags,
        })
    for label in ["class_id", "class_id (contracts)", "level vs unlock_level", "resource_cost vs cost",
                  "cooldown vs cooldown_seconds", "targeting mode (embedded vs ability_targeting)",
                  "targeting mode (contracts vs ability_targeting)", "default_fallback",
                  "status_effects vs status_ids", "interaction_contract_ids vs combo_contract_ids", "name"]:
        checks.append(("cross-file: " + label, "%d mismatches" % mismatch[label], mismatch[label] == 0))
    shape_flag = [j for j in joined if j["mode_shape_conflict"]]
    checks.append(("rows whose target_shape overrides the targeting mode (mode_shape_conflict)",
                   "%d rows (%s; flagged, not resolved)" % (
                       len(shape_flag), ", ".join(sorted({"%s vs shape %s" % (j["mode"], j["shape"]) for j in shape_flag})) or "none"),
                   not shape_flag))
    reach = Counter((j["family"], j["reach"]) for j in joined)
    checks.append(("base_reach_m by class family (family, metres: rows)",
                   "; ".join("%s %s m: %d" % (f, r, c) for (f, r), c in
                             sorted(reach.items(), key=lambda kv: (kv[0][0], float(kv[0][1])))), True))
    joined.sort(key=lambda j: (j["class_id"], j["level"], j["id"]))
    return joined, checks


# ---------------------------------------------------------------- rules

def rule_matches(rule, ab):
    for key, cond in rule["when"].items():
        if key in LIST_KEYS:
            value = ab["level"] if key == "level" else ab[key]
            if value not in cond:
                return False
        elif key == "coefficient_min":
            if ab["coefficient"] < cond:
                return False
        elif key == "coefficient_max":
            if ab["coefficient"] > cond:
                return False
        elif key in ("effect_re", "name_re"):
            text = ab["effect"] if key == "effect_re" else ab["name"]
            patterns = cond if isinstance(cond, list) else [cond]
            if not all(re.search(p, text, re.IGNORECASE) for p in patterns):
                return False
        elif key == "effect_not_re":
            patterns = cond if isinstance(cond, list) else [cond]
            if any(re.search(p, ab["effect"], re.IGNORECASE) for p in patterns):
                return False
    return True


def open_candidates(rule, ab):
    spec = rule["open"]
    if "candidates_by_family" in spec:
        return list(spec["candidates_by_family"].get(ab["family"], []))
    return list(spec["candidates"])


def assign(rules, ab):
    tiers = sorted({r["tier"] for r in rules["rules"]})
    for tier in tiers:
        hits = [r for r in rules["rules"] if r["tier"] == tier and rule_matches(r, ab)]
        if not hits:
            continue
        decided = []
        candidates = []
        provisional = None
        label_note = ""
        any_open = False
        for rule in hits:
            if "archetype" in rule:
                decided.append(rule["archetype"])
                candidates.append(rule["archetype"])
            else:
                any_open = True
                candidates += open_candidates(rule, ab)
                label_note = label_note or rule["open"].get("label_note", "")
            if "provisional" in rule and provisional is None:
                provisional = rule["provisional"]
        candidates = list(OrderedDict.fromkeys(candidates))
        if not any_open and len(set(decided)) == 1:
            conf = max((r["confidence"] for r in hits), key=lambda c: CONF_RANK[c])
            return {"status": "SETTLED", "archetype": decided[0], "confidence": conf,
                    "rules": [r["id"] for r in hits], "candidates": [], "provisional": None,
                    "why": " ".join(r["why"] for r in hits), "tier": tier}
        reason = "open rule"
        why = " ".join(r["why"] for r in hits)
        if len(set(decided)) > 1 or (any_open and decided):
            reason = "rules disagree"
            why = "Rules disagree (%s). %s" % (" vs ".join(candidates), why)
        return {"status": "OPEN", "archetype": None, "confidence": "open",
                "rules": [r["id"] for r in hits], "candidates": candidates,
                "provisional": provisional, "why": why, "label_note": label_note,
                "open_reason": reason, "tier": tier}
    return {"status": "OPEN", "archetype": None, "confidence": "open", "rules": [],
            "candidates": [], "provisional": None, "why": "No rule matched.", "label_note": "",
            "open_reason": "no rule matched", "tier": None}


# ---------------------------------------------------------------- report

def section_lines(lines, heading):
    start = None
    for i, line in enumerate(lines):
        if line.strip() == heading:
            start = i + 1
            break
    if start is None:
        return None
    out = []
    for line in lines[start:]:
        if line.startswith("#"):
            break
        out.append(line)
    return out


def table_rows(lines):
    rows = []
    for line in lines:
        s = line.strip()
        if not s.startswith("|") or set(s) <= set("|-: "):
            continue
        rows.append([c.strip() for c in s.strip("|").split("|")])
    return rows


def parse_report(rules, path):
    info = {"found": path.is_file(), "stated_counts": {}, "full_map": {}, "canon_data": {},
            "problems": []}
    if not info["found"]:
        info["problems"].append("report file not found")
        return info
    lines = path.read_text(encoding="utf-8").splitlines()
    codes = {a["code"] for a in rules["archetypes"]}
    sec = rules["report_sections"]

    arch = section_lines(lines, sec["archetype_table"])
    if arch is None:
        info["problems"].append("archetype table heading not found")
    else:
        for cells in table_rows(arch):
            if len(cells) >= 3 and cells[0] in codes and cells[2].isdigit():
                info["stated_counts"][cells[0]] = int(cells[2])

    full = section_lines(lines, sec["full_map"])
    if full is None:
        info["problems"].append("full map heading not found")
    else:
        for cells in table_rows(full):
            if len(cells) < 8 or not cells[0].isdigit():
                continue
            code = cells[5]
            if code not in codes:
                info["problems"].append("full map row %s has unknown code %s" % (cells[0], code))
            key = (cells[1].lower(), cells[3].lower())
            info["full_map"][key] = {"archetype": code, "ambiguous": "[AMBIGUOUS]" in cells[7],
                                     "notes": cells[7], "row": int(cells[0]),
                                     "named": named_codes(cells[7], codes)}

    canon = section_lines(lines, sec["canon_data_table"])
    if canon is None:
        info["problems"].append("canon-data table heading not found")
    else:
        for cells in table_rows(canon):
            if len(cells) != 4 or cells[0] == "Skill":
                continue
            status_text = cells[3]
            plain = status_text.replace("**", "")
            alt = re.search(r"alternative ([A-Z]{2}) applies", plain)
            if plain.startswith("Resolved"):
                category = "resolved"
            elif plain.startswith("Consistent"):
                category = "open" if re.search(r"\bopen\b|\bremains\b", plain) else "consistent"
            else:
                category = "open"  # Open, Narrowed, Canon data contradicts
            for name in cells[0].split(","):
                info["canon_data"][name.strip().lower()] = {
                    "category": category,
                    "alt": alt.group(1) if (alt and category == "resolved") else None,
                    "text": plain,
                    "named": named_codes(plain, codes)}
    return info


def named_codes(text, codes):
    return list(OrderedDict.fromkeys(c for c in CODE_RE.findall(text) if c in codes))


def report_view(rules, report, ab):
    """The report's view of one row.

    status: settled (plain full-map row), resolved / consistent (canon-data table),
    open (the archetype is open), open_other (open on something other than the
    archetype: the note names no other archetype code and matches a
    report_non_archetype_questions pattern).
    """
    key = (ab["class_name"].lower(), ab["name"].lower())
    row = report["full_map"].get(key)
    if row is None:
        return None
    effective = row["archetype"]
    status = "settled"
    other = None
    named = list(row["named"])
    cd = report["canon_data"].get(ab["name"].lower())
    if cd is not None:
        status = cd["category"]
        if cd["alt"]:
            effective = cd["alt"]
        for q in rules.get("report_non_archetype_questions", []):
            if re.search(q["re"], cd["text"], re.IGNORECASE):
                other = q
                break
        if status == "open" and other and not [c for c in cd["named"] if c != effective]:
            status = "open_other"
        named = list(OrderedDict.fromkeys(cd["named"] + named))
    elif row["ambiguous"]:
        status = "open"
    return {"full": row["archetype"], "effective": effective, "status": status,
            "open": status == "open", "ambiguous": row["ambiguous"], "other": other,
            "named_other": [c for c in named if c != effective],
            "note": cd["text"] if cd is not None else row["notes"]}


# ---------------------------------------------------------------- outputs

def md_cell(text):
    return str(text).replace("|", "\\|").replace("\n", " ")


def md_table(header, rows):
    out = ["| " + " | ".join(header) + " |", "|" + "|".join("---" for _ in header) + "|"]
    for row in rows:
        out.append("| " + " | ".join(md_cell(c) for c in row) + " |")
    return out


def build(root, rules_path):
    rules = load_rules(rules_path)
    inp = {k: root / v for k, v in rules["inputs"].items()}
    for key, path in inp.items():
        if key != "report" and not path.is_file():
            raise BuildError("missing input " + rules["inputs"][key])
    abilities = read_csv(inp["class_abilities"])
    targeting = read_csv(inp["ability_targeting"])
    contracts = read_csv(inp["ability_execution_contracts"])
    class_names, forms_by_class, family_of = build_class_info(
        rules, read_csv(inp["classes"]), read_csv(inp["weapon_profiles"]))
    joined, checks = join_abilities(rules, abilities, targeting, contracts,
                                    class_names, forms_by_class, family_of)
    report = parse_report(rules, inp["report"])
    arch_name = {a["code"]: a["name"] for a in rules["archetypes"]}
    codes = [a["code"] for a in rules["archetypes"]]

    guard = rules["report_guard"]
    rule_by_id = {r["id"]: r for r in rules["rules"]}
    results = []
    for ab in joined:
        res = assign(rules, ab)
        rep = report_view(rules, report, ab) if report["found"] else None
        held = False
        if res["status"] == "SETTLED" and rep and rep["open"] and res["tier"] in guard["tiers"]:
            held = True
            cands = list(OrderedDict.fromkeys([res["archetype"]] + rep["named_other"] + [rep["effective"]]))
            res = {"status": "OPEN", "archetype": None, "confidence": "open", "rules": res["rules"],
                   "candidates": cands, "provisional": None, "tier": res["tier"],
                   "label_note": "held open by the report",
                   "open_reason": "held open by report",
                   "why": "Held open: the report leaves this archetype open and only a tier-%d rule decides it "
                          "(rule gives %s). %s" % (res["tier"], res["archetype"], res["why"])}
        label = ""
        final = res["archetype"]
        if res["status"] == "OPEN":
            note = ("; " + res["label_note"]) if res.get("label_note") else ""
            if res["provisional"]:
                final = res["provisional"]["archetype"]
                label = "PROVISIONAL (%s%s)" % (res["provisional"]["ref"], note)
            elif rep and rep["effective"] in res["candidates"]:
                final = rep["effective"]
                label = "PROVISIONAL (%s%s)" % (guard["ref"], note)
            elif res["candidates"]:
                final = res["candidates"][0]
                label = "PROVISIONAL (%s; report value not a candidate, first candidate used%s)" % (guard["ref"], note)
            else:
                final = ""
                label = "NO DEFAULT"
        diff = []
        if rep is not None:
            if final != rep["effective"]:
                diff.append("archetype" if res["status"] == "SETTLED" else "provisional archetype")
            if (res["status"] == "OPEN") != rep["open"]:
                diff.append("opened by data" if res["status"] == "OPEN" else "settled by data")
        clip = []
        if ab["kind"] == "signature" and ab["cooldown"] >= 60:
            clip.append("capstone (OQ 18)")
        if ab["kind"] == "signature" and ab["level"] == 1:
            clip.append("level-1 basic (OQ 18)")
        results.append({"ab": ab, "res": res, "rep": rep, "final": final, "held": held,
                        "label": label, "diff": diff, "clip": clip, "fitted": False})

    # How many rows each rule takes part in deciding (hits in the deciding tier).
    rule_hits = Counter()
    for r in results:
        for rid in r["res"]["rules"]:
            rule_hits[rid] += 1
    # A settled row whose deciding rules all read text and decide no other row
    # hangs on a rule written for it: mark it low.
    for r in results:
        res = r["res"]
        if (res["status"] == "SETTLED" and res["rules"]
                and all(rule_hits[rid] == 1 for rid in res["rules"])
                and any(TEXT_KEYS & set(rule_by_id[rid]["when"]) for rid in res["rules"])):
            res["confidence"] = "low"
            r["fitted"] = True

    total = len(results)
    open_rows = [r for r in results if r["res"]["status"] == "OPEN"]
    settled = [r for r in results if r["res"]["status"] == "SETTLED"]
    diffs = [r for r in results if r["diff"]]
    arch_diffs = [r for r in results if "archetype" in r["diff"]]
    prov_diffs = [r for r in results if "provisional archetype" in r["diff"]]
    opened = [r for r in results if "opened by data" in r["diff"]]
    settled_by = [r for r in results if "settled by data" in r["diff"]]
    internal = [r for r in results if r["rep"] and r["rep"]["full"] != r["rep"]["effective"]]
    vs_full = [r for r in results if r["rep"] and r["final"] != r["rep"]["full"]]
    vs_full_gen = [r for r in vs_full if r["final"] != r["rep"]["effective"] and r["rep"]["full"] == r["rep"]["effective"]]
    vs_full_rep = [r for r in vs_full if r["final"] == r["rep"]["effective"]]
    vs_full_both = [r for r in vs_full if r not in vs_full_gen and r not in vs_full_rep]
    held_rows = [r for r in results if r["held"]]
    fitted_rows = [r for r in results if r["fitted"]]
    other_q = [r for r in results if r["rep"] and r["rep"]["other"]]
    conflict_rows = [r for r in results if r["ab"]["mode_shape_conflict"]]
    arch_open_report = [r for r in results if r["rep"] and r["rep"]["open"]]
    unmatched_report = []
    if report["found"]:
        canon_keys = {(r["ab"]["class_name"].lower(), r["ab"]["name"].lower()) for r in results}
        unmatched_report = sorted(k for k in report["full_map"] if k not in canon_keys)
    unmatched_canon = [r for r in results if report["found"] and r["rep"] is None]

    # ------------------------------------------------ CSV
    header = ["ability_id", "class_id", "class_name", "name", "level", "kind", "combat_kind",
              "activation", "targeting_mode", "effective_mode", "target_shape", "coefficient",
              "cooldown_s", "class_family", "class_forms", "archetype", "archetype_name", "status",
              "confidence", "rules_matched", "candidates", "provisional_label",
              "report_full_map", "report_after_canon_data", "report_status", "report_other_question",
              "difference", "clip_note", "data_flags"]
    buf = io.StringIO()
    writer = csv.writer(buf, lineterminator="\n")
    writer.writerow(header)
    for r in results:
        ab, res, rep = r["ab"], r["res"], r["rep"]
        writer.writerow([
            ab["id"], ab["class_id"], ab["class_name"], ab["name"], ab["level"], ab["kind"],
            ab["combat_kind"], ab["activation"], ab["mode"], ab["effective_mode"], ab["shape"],
            ("%g" % ab["coefficient"]), ab["cooldown"], ab["family"], "; ".join(ab["forms"]),
            r["final"], arch_name.get(r["final"], ""), res["status"], res["confidence"],
            "+".join(res["rules"]), "/".join(res["candidates"]), r["label"],
            rep["full"] if rep else "", rep["effective"] if rep else "",
            rep["status"] if rep else "",
            ("%s [%s]" % (rep["other"]["topic"], rep["other"]["ref"])) if rep and rep["other"] else "",
            "; ".join(r["diff"]), "; ".join(r["clip"]),
            "; ".join(ab["flags"] + (["settled by a rule fitted to this row only"] if r["fitted"] else []))])
    csv_text = buf.getvalue()

    # ------------------------------------------------ Markdown
    hashes = [(k, rules["inputs"][k], sha12(p) if p.is_file() else "missing") for k, p in inp.items()]
    hashes.append(("rules", "docs/specs/skill-motion-map/archetype_rules.json", sha12(rules_path)))
    md = []
    md.append("# Skill-to-motion map (generated)")
    md.append("")
    md.append("Date: 2026-10-19. Queue item 6 in `studio/NONSTOP-RUN.md`. "
              "Generated by `docs/specs/skill-motion-map/build_skill_motion_map.py` from canon data. "
              "Do not edit this file by hand: change `docs/specs/skill-motion-map/archetype_rules.json` and rerun.")
    md.append("")
    md.append("**Status: untested as a motion plan.** The data generation was run. No clips exist and nothing "
              "was played in Godot or Blender. Every archetype here is an INFERRED design proposal keyed to canon fields; "
              "Tyler rules on OQ 16 and OQ 17.")
    md.append("")
    md.append("Rerun: `python -I docs/specs/skill-motion-map/build_skill_motion_map.py` "
              "(add `--check` to confirm the files on disk are current).")
    md.append("")
    md.append("## Summary")
    md.append("")
    conf = Counter(r["res"]["confidence"] for r in results)
    md.append("- Abilities: %d (%s)." % (total, ", ".join(
        "%s %d" % (class_names[c], sum(1 for r in results if r["ab"]["class_id"] == c)) for c in class_names)))
    md.append("- Settled by rules: %d (high %d, medium %d, low %d). Open: %d." % (
        len(settled), conf["high"], conf["medium"], conf["low"], len(open_rows)))
    md.append("- Archetypes used: %d of 30." % len({r["final"] for r in results if r["final"]}))
    if report["found"]:
        md.append("- Report rows open on the archetype: %d. Report rows open only on something else (prop, moving "
                  "while casting, clip build): %d; these are not counted as differences." % (
                      len(arch_open_report), len(other_q)))
        md.append("- Rows that differ from the report (archetype or open/settled status, after the report's own "
                  "canon-data resolutions): %d. Archetype differs on a settled row: %d. Provisional archetype differs: %d. "
                  "Opened by data: %d. Settled by data: %d. Held open by the report guard: %d." % (
                      len(diffs), len(arch_diffs), len(prov_diffs), len(opened), len(settled_by), len(held_rows)))
        md.append("- Against the report's full-map rows alone (before its canon-data resolutions): %d rows differ in "
                  "archetype = %d where the generator differs from the report (%d settled, %d provisional) + %d that the "
                  "report's own canon-data table changes (%s), where the generator agrees with that change + %d where both "
                  "differ." % (
                      len(vs_full), len(vs_full_gen),
                      sum(1 for r in vs_full_gen if r["res"]["status"] == "SETTLED"),
                      sum(1 for r in vs_full_gen if r["res"]["status"] == "OPEN"),
                      len(vs_full_rep), ", ".join(r["ab"]["name"] for r in vs_full_rep) or "none", len(vs_full_both)))
    else:
        md.append("- Report not found: no comparison made.")
    md.append("- The rules were written and tuned against these same %d rows with the report in view. Agreement with "
              "the report is expected, not independent evidence. The useful part is the differences and the open rows." % total)
    md.append("")
    md.append("## Needs Tyler")
    md.append("")
    prov_rows = [r for r in open_rows if r["res"]["provisional"]]
    for ref in sorted({r["res"]["provisional"]["ref"] for r in prov_rows}):
        group = [r for r in prov_rows if r["res"]["provisional"]["ref"] == ref]
        shown = sorted({r["final"] for r in group})
        levels = sorted({r["ab"]["level"] for r in group})
        reach_vals = sorted({r["ab"]["reach"] for r in group}, key=float)
        md.append("- **%s:** %d rows at level %s (%s) are OPEN and shown as %s (%s), labelled PROVISIONAL (%s). "
                  "Canon reach on these rows: %s m." % (
                      ref, len(group), "/".join(str(v) for v in levels),
                      ", ".join(r["ab"]["name"] for r in group), "/".join(shown),
                      "; ".join(arch_name[c] for c in shown), ref, "/".join(reach_vals)))
    other_open = [r for r in open_rows if not r["res"]["provisional"]]
    md.append("- **%s:** accept the %d settled rows, or name rows to reopen. %d of them are low confidence (settled by a "
              "rule that decides only that row): %s. Spot-check those first. The other %d open rows keep the report's "
              "shown archetype, labelled PROVISIONAL (%s). The differences section lists where the rules disagree "
              "with the report." % (guard["ref"], len(settled), len(fitted_rows),
                                   ", ".join(r["ab"]["name"] for r in fitted_rows) or "none",
                                   len(other_open), guard["ref"]))
    if conflict_rows:
        targ_ok = all(ok for c, _, ok in checks if c.startswith("cross-file: targeting mode"))
        md.append("- **Canon data gap (new, no OQ yet):** %d rows (%s) have targeting mode %s%s but target_shape %s "
                  "(reach %s m). They are OPEN (rule %s) and show the report's archetype, labelled PROVISIONAL. "
                  "They are not in the settled count. Which field is right is for Tyler or the canon owner; this gap "
                  "needs its own entry in `OPEN-QUESTIONS.md`." % (
                      len(conflict_rows), ", ".join(r["ab"]["name"] for r in conflict_rows),
                      "/".join("`%s`" % m for m in sorted({r["ab"]["mode"] for r in conflict_rows})),
                      " (the same in all three files)" if targ_ok else " (see Data checks)",
                      "/".join("`%s`" % sh for sh in sorted({r["ab"]["shape"] for r in conflict_rows})),
                      "/".join(sorted({r["ab"]["reach"] for r in conflict_rows}, key=float)),
                      "/".join(sorted({rid for r in conflict_rows for rid in r["res"]["rules"]}))))
    if other_q:
        md.append("- **Report questions that are not about the archetype** (still open; the archetype itself is not "
                  "in question): %s." % "; ".join(
                      "%s (%s; %s)" % (r["ab"]["name"], r["rep"]["other"]["topic"], r["rep"]["other"]["ref"]) for r in other_q))
    md.append("")
    md.append("## How the rules work")
    md.append("")
    md.append("- Inputs: `class_abilities.csv` (activation mode, kind, combat kind, target shape, coefficient, effect text), "
              "`ability_targeting.csv` (targeting mode), `ability_execution_contracts.csv` (cross-checked: level, cost, cooldown, "
              "targeting, status and combo ids), plus `classes.csv` for class names and `weapon_profiles.csv` for each class's "
              "weapon forms. The JSON twins were not read.")
    fam_classes = OrderedDict()
    for cname in class_names.values():
        fam_classes.setdefault(family_of[cname], []).append(cname)
    offhand = [f for f, fam in rules["form_family"].items() if fam == "offhand"]
    md.append("- Class family comes from each class's weapon forms: %s. Off-hand forms (%s) are ignored." % (
        "; ".join("%s (%s)" % (f, ", ".join(cs)) for f, cs in fam_classes.items()), ", ".join(offhand) or "none"))
    reach_by_fam = OrderedDict((f, Counter()) for f in fam_classes)
    for r in results:
        reach_by_fam[r["ab"]["family"]][r["ab"]["reach"]] += 1
    md.append("- No rule reads `base_reach_m`. Canon values by family: %s. The ground-area fallback rules split by "
              "family, and family lines up with each class's main reach (%s), so in those rules family stands in for reach." % (
                  "; ".join("%s %s" % (f, ", ".join("%s m on %d rows" % (v, n)
                                                     for v, n in sorted(c.items(), key=lambda kv: float(kv[0]))))
                            for f, c in reach_by_fam.items()),
                  ", ".join("%s %s m" % (f, c.most_common(1)[0][0]) for f, c in reach_by_fam.items() if c)))
    md.append("- Effective mode: %s" % rules["effective_mode"]["why"])
    tier_parts = []
    for tier in sorted({rule["tier"] for rule in rules["rules"]}):
        in_tier = [rule for rule in rules["rules"] if rule["tier"] == tier]
        keys = sorted({k for rule in in_tier for k in rule["when"]})
        tier_parts.append("tier %d (%d rules) reads %s" % (tier, len(in_tier), ", ".join(keys)))
    md.append("- Tiers, from the rules file: %s. Tier 1 is meant for canon structure, tier 2 for effect-text and name "
              "keywords, tier 3 for the fallback by targeting mode and class family. The lowest tier with a match decides. "
              "Rules in that tier that disagree, or an 'open' rule, make the row OPEN." % "; ".join(tier_parts))
    md.append("- Report guard (tiers %s): %s" % ("/".join(str(t) for t in guard["tiers"]), guard["why"]))
    md.append("- Confidence: high = a structural canon field alone; medium = a structural field plus an effect-text "
              "keyword, or a family fallback; low = set by the script when every rule that settles the row reads effect "
              "or name text and settles no other row (the rule was in effect written for that row).")
    md.append("- An OPEN row shows a default so work is not blocked: the rule's own provisional value (OQ 16 rows), otherwise "
              "the report's shown archetype (%s), otherwise the first candidate." % guard["ref"])
    md.append("")
    md.append("### Rules used")
    md.append("")
    rrows = []
    for rule in rules["rules"]:
        gives = rule.get("archetype") or ("OPEN: " + "/".join(
            rule["open"].get("candidates") or sorted({c for v in rule["open"]["candidates_by_family"].values() for c in v})))
        rrows.append([rule["id"], rule["tier"], gives, rule.get("confidence", "open"), rule_hits[rule["id"]], rule["why"]])
    md += md_table(["Rule", "Tier", "Gives", "Confidence", "Rows", "Why"], rrows)
    unused = [rule["id"] for rule in rules["rules"] if rule_hits[rule["id"]] == 0]
    single = [rule["id"] for rule in rules["rules"] if rule_hits[rule["id"]] == 1]
    md.append("")
    md.append("Rules that matched no row: %s." % (", ".join(unused) if unused else "none"))
    md.append("")
    md.append("Rules that decide exactly one row (%d): %s. Most key on a phrase only that row's effect has." % (
        len(single), ", ".join(single) or "none"))
    md.append("")
    md.append("## Counts per archetype")
    md.append("")
    md.append("Generated = settled rows plus open rows at their provisional default. Report full map = the hand-made table; "
              "report after canon data = the same with its %d 'alternative applies' resolutions (%s)." % (
                  len(internal), ", ".join(r["ab"]["name"] for r in internal) or "none"))
    md.append("")
    gen_settled = Counter(r["final"] for r in settled)
    gen_open = Counter(r["final"] for r in open_rows)
    rep_full = Counter(r["rep"]["full"] for r in results if r["rep"])
    rep_eff = Counter(r["rep"]["effective"] for r in results if r["rep"])
    crow = []
    for code in codes:
        crow.append([code, arch_name[code], gen_settled[code], gen_open[code], gen_settled[code] + gen_open[code],
                     rep_full[code], rep_eff[code], report["stated_counts"].get(code, "")])
    crow.append(["", "Total", sum(gen_settled.values()), sum(gen_open.values()), total,
                 sum(rep_full.values()), sum(rep_eff.values()), sum(report["stated_counts"].values())])
    md += md_table(["Code", "Archetype", "Settled", "Open (provisional)", "Generated total",
                    "Report full map", "Report after canon data", "Report stated count"], crow)
    md.append("")
    md.append("## Open rows (%d)" % len(open_rows))
    md.append("")
    orows = []
    for r in open_rows:
        ab, res = r["ab"], r["res"]
        orows.append([ab["id"], ab["class_name"], ab["name"], ab["level"], "/".join(res["candidates"]) or "-",
                      r["final"] or "-", r["label"], "+".join(res["rules"]) or "-", res["why"]])
    md += md_table(["Ability", "Class", "Name", "Lvl", "Candidates", "Shown", "Label", "Rules", "Why open"], orows)
    md.append("")
    md.append("## Differences vs the report")
    md.append("")
    if not report["found"]:
        md.append("Report not found; no comparison.")
    else:
        md.append("Compared with the full map in `docs/research/2026-10-19-weapon-skill-tool-handling-data.md`, parsed by "
                  "heading, after applying that report's own canon-data resolutions. Report status: settled, resolved, "
                  "consistent, open (the archetype is open: its Open, Narrowed, contradicted, or Consistent-but-still-open "
                  "rows), or open_other (open only on something else: the note names no other archetype code and matches a "
                  "`report_non_archetype_questions` pattern in the rules file). A difference is not a decision; Tyler rules (%s)." % guard["ref"])
        md.append("")
        md.append("The rules were fitted to these same rows with the report in view, so the rows that agree are not "
                  "independent confirmation. Read this section for where canon fields point somewhere else.")
        md.append("")
        md.append("### Archetype differs on a settled row (%d)" % len(arch_diffs))
        md.append("")
        if arch_diffs:
            md += md_table(["Ability", "Class", "Name", "Report", "Generated", "Rules", "Why"],
                           [[r["ab"]["id"], r["ab"]["class_name"], r["ab"]["name"], r["rep"]["effective"], r["final"],
                             "+".join(r["res"]["rules"]), r["res"]["why"]] for r in arch_diffs])
        else:
            md.append("None.")
        md.append("")
        md.append("### Provisional archetype differs (%d)" % len(prov_diffs))
        md.append("")
        if prov_diffs:
            md += md_table(["Ability", "Class", "Name", "Report", "Shown", "Label"],
                           [[r["ab"]["id"], r["ab"]["class_name"], r["ab"]["name"], r["rep"]["effective"], r["final"],
                             r["label"]] for r in prov_diffs])
        else:
            md.append("None.")
        md.append("")
        md.append("### Opened by data: report treats as settled, rules leave open (%d)" % len(opened))
        md.append("")
        if opened:
            md += md_table(["Ability", "Class", "Name", "Report", "Candidates", "Why open"],
                           [[r["ab"]["id"], r["ab"]["class_name"], r["ab"]["name"], r["rep"]["effective"],
                             "/".join(r["res"]["candidates"]), r["res"]["why"]] for r in opened])
        else:
            md.append("None.")
        md.append("")
        md.append("### Settled by data: report leaves open, rules settle (%d)" % len(settled_by))
        md.append("")
        if settled_by:
            md += md_table(["Ability", "Class", "Name", "Report", "Generated", "Confidence", "Rules", "Report note"],
                           [[r["ab"]["id"], r["ab"]["class_name"], r["ab"]["name"], r["rep"]["effective"], r["final"],
                             r["res"]["confidence"], "+".join(r["res"]["rules"]), r["rep"]["note"]]
                            for r in settled_by])
        else:
            md.append("None.")
        md.append("")
        md.append("### Held open by the report guard (%d)" % len(held_rows))
        md.append("")
        md.append("A tier %s rule settled the row, but the report holds its archetype open, so it stays OPEN (%s)." % (
            "/".join(str(t) for t in guard["tiers"]), guard["ref"]))
        md.append("")
        if held_rows:
            md += md_table(["Ability", "Class", "Name", "Report", "Candidates", "Rules", "Report note"],
                           [[r["ab"]["id"], r["ab"]["class_name"], r["ab"]["name"], r["rep"]["effective"],
                             "/".join(r["res"]["candidates"]), "+".join(r["res"]["rules"]), r["rep"]["note"]]
                            for r in held_rows])
        else:
            md.append("None.")
        md.append("")
        md.append("### Report questions that are not about the archetype (%d)" % len(other_q))
        md.append("")
        md.append("Not counted as differences. The archetype matches; the named question stays open.")
        md.append("")
        if other_q:
            md += md_table(["Ability", "Class", "Name", "Report", "Generated", "Status", "Question", "Ref", "Report note"],
                           [[r["ab"]["id"], r["ab"]["class_name"], r["ab"]["name"], r["rep"]["effective"], r["final"],
                             r["res"]["status"], r["rep"]["other"]["topic"], r["rep"]["other"]["ref"], r["rep"]["note"]]
                            for r in other_q])
        else:
            md.append("None.")
        md.append("")
        md.append("### Report's full-map rows changed by its own canon-data table (%d)" % len(internal))
        md.append("")
        if internal:
            md += md_table(["Ability", "Name", "Full map", "After canon data", "Generated"],
                           [[r["ab"]["id"], r["ab"]["name"], r["rep"]["full"], r["rep"]["effective"], r["final"]]
                            for r in internal])
        else:
            md.append("None.")
        md.append("")
        md.append("### Matching problems")
        md.append("")
        md.append("- Canon rows with no report row: %s." % (", ".join(r["ab"]["name"] for r in unmatched_canon) or "none"))
        md.append("- Report rows with no canon row: %s." % (", ".join("%s / %s" % k for k in unmatched_report) or "none"))
        md.append("- Parse problems: %s." % ("; ".join(report["problems"]) or "none"))
        md.append("- Report rows parsed: %d full map, %d canon-data names, %d stated archetype counts." % (
            len(report["full_map"]), len(report["canon_data"]), len(report["stated_counts"])))
    md.append("")
    md.append("## Data checks")
    md.append("")
    md += md_table(["Check", "Result", "OK"], [[c, r, "yes" if ok else "NO"] for c, r, ok in checks])
    md.append("")
    md.append("## Inputs (sha256, first 12 characters)")
    md.append("")
    md += md_table(["Input", "Path", "sha256"], hashes)
    md.append("")
    md.append("## Full table (%d rows)" % total)
    md.append("")
    md.append("Settled rows show the rule result. Open rows show their provisional default and label. "
              "'Report' is the report's archetype after its canon-data resolutions. The CSV has more columns "
              "(targeting mode, shape, family, forms, candidates, report's other question, clip notes, data flags).")
    md.append("")
    frows = []
    for r in results:
        ab, res, rep = r["ab"], r["res"], r["rep"]
        frows.append([ab["id"], ab["class_name"], ab["name"], ab["level"], r["final"] or "-",
                      "+".join(res["rules"]) or "-", res["confidence"],
                      res["status"] + (" " + r["label"] if r["label"] else ""),
                      (rep["effective"] if rep else "-") + (" (" + "; ".join(r["diff"]) + ")" if r["diff"] else "")])
    md += md_table(["Ability", "Class", "Name", "Lvl", "Archetype", "Rule", "Confidence", "Status", "Report"], frows)
    md.append("")
    md_text = "\n".join(md)

    summary = {"total": total, "settled": len(settled), "open": len(open_rows), "differences": len(diffs),
               "archetype_diffs": len(arch_diffs), "provisional_diffs": len(prov_diffs),
               "opened_by_data": len(opened), "settled_by_data": len(settled_by), "vs_full_map": len(vs_full),
               "held_by_report": len(held_rows), "low": len(fitted_rows), "report_other_questions": len(other_q),
               "per_archetype": {c: gen_settled[c] + gen_open[c] for c in codes}}
    outputs = {root / rules["outputs"]["csv"]: csv_text, root / rules["outputs"]["markdown"]: md_text}
    return outputs, summary


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--rules", default=str(SCRIPT_DIR / "archetype_rules.json"),
                        help="rules JSON (default: archetype_rules.json next to this script)")
    parser.add_argument("--check", action="store_true",
                        help="rebuild in memory; exit 1 if the files on disk differ")
    args = parser.parse_args(argv)
    try:
        root = find_repo_root(SCRIPT_DIR)
        outputs, summary = build(root, Path(args.rules).resolve())
    except BuildError as err:
        print("ERROR: " + str(err), file=sys.stderr)
        return 2
    status = 0
    if args.check:
        stale = []
        for path, text in outputs.items():
            if not path.is_file() or path.read_text(encoding="utf-8") != text:
                stale.append(path.relative_to(root).as_posix())
        if stale:
            print("STALE: " + ", ".join(stale))
            status = 1
        else:
            print("CURRENT: outputs match the rules and canon data")
    else:
        for path, text in outputs.items():
            path.parent.mkdir(parents=True, exist_ok=True)
            with open(path, "w", encoding="utf-8", newline="\n") as handle:
                handle.write(text)
            print("wrote " + path.relative_to(root).as_posix())
    print("%s total=%d settled=%d low=%d open=%d differences=%d archetype_diffs=%d provisional_diffs=%d "
          "opened_by_data=%d settled_by_data=%d held_by_report=%d report_other_questions=%d vs_full_map=%d" % (
              DONE_MARKER, summary["total"], summary["settled"], summary["low"], summary["open"],
              summary["differences"], summary["archetype_diffs"], summary["provisional_diffs"],
              summary["opened_by_data"], summary["settled_by_data"], summary["held_by_report"],
              summary["report_other_questions"], summary["vs_full_map"]))
    print("per_archetype " + " ".join("%s=%d" % (c, n) for c, n in summary["per_archetype"].items()))
    return status


if __name__ == "__main__":
    sys.exit(main())
