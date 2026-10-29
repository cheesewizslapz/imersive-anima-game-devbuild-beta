extends RefCounted
## Canon creature adapter (first-playable S3, 2026-10-29). Cut down from v4.3 scripts/campaign/canon_creature_adapter.gd:
## it only turns the canon opening encounter record (data/campaign/opening_build_encounters.json, a copy of canon
## opening_build_encounters.csv) into the numbers creature.gd needs. No catalog specimens, no waypoints (stubbed).
## OPEN_ENCOUNTER_SCAVENGERS (44:97): CR001 Ruvashi at authored level 3, 89 HP, 10 damage, 2.8 s between attacks,
## 0.95 s tell, 2 m lunge, 1.2 s recovery, pursuit stops 20 m beyond the fight pocket, retreat at <= 20 % HP.

const ENCOUNTERS := "res://data/campaign/opening_build_encounters.json"
const LUNGE_M := 2.0          ## canon behavior text: a two-metre lunge
const RECOVER_S := 1.2        ## canon behavior text: recover for 1.2 seconds after the lunge
const LEASH_M := 20.0         ## canon leash text: stop pursuit twenty metres beyond the fight pocket
const RETREAT_FRACTION := 0.20
const REGROUP_S := 3.0        ## canon spawn_trigger: a three-second readable regroup interval


static func encounter(id: String) -> Dictionary:
	var rows: Variant = JSON.parse_string(FileAccess.get_file_as_string(ENCOUNTERS))
	if rows is Array:
		for r: Variant in rows:
			if str(r.id) == id:
				return r
	return {}


## Health from the canon formula text round((100+24*(L-1))*0.60) at the encounter level.
static func health_for(level: int) -> int:
	return int(round((100 + 24 * (level - 1)) * 0.60))


## The creature config for one scavenger individual.
static func scavenger(individual: String) -> Dictionary:
	var e := encounter("OPEN_ENCOUNTER_SCAVENGERS")
	var lv := int(e.get("level", 3))
	return {
		"id": individual, "species": str(e.get("species", "CR001")), "level": lv, "max_hp": health_for(lv),
		"damage": int(e.get("basic_hit_damage", 10)), "interval_s": float(e.get("attack_interval_seconds", 2.8)),
		"tell_s": float(e.get("tell_seconds", 0.95)), "lunge_m": LUNGE_M, "recover_s": RECOVER_S, "leash_m": LEASH_M,
		"retreat_fraction": RETREAT_FRACTION,
	}


static func waves() -> Array:
	var w: Variant = encounter("OPEN_ENCOUNTER_SCAVENGERS").get("waves", [])
	return w if w is Array else []
