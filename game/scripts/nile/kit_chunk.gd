@tool
class_name KitChunk
extends FloraChunk
## One repeated piece of Sefarrun (a house, a wall, a lamp, a mastaba...) in one square of ground, drawn as one
## MultiMesh (nile assembly, Oct 11, 2026). The same idea as the plants (FloraChunk), with two differences:
##  - every placement is always built: the plant knobs (FloraChunk.density, max_radius) never thin a city out;
##  - the pieces show in the editor too (the whole city is about 3,000 pieces, light enough).
## Rows live in data/nile/kit/<piece>.json (written by tools/build_nile.gd): [x, y, z, turn_degrees, scale]
## relative to this node. Collision (walls, houses, stairs) is one shape per piece, added straight to the physics
## server like the plants' trunks.


func _rows() -> Array:
	if data_file == "" or chunk_key == "":
		return []
	var d: Dictionary = FloraChunk._load(data_file)
	var chunks: Dictionary = d.get("chunks", {})
	return chunks.get(chunk_key, [])
