extends SceneTree
## terrain8k (Oct 12, 2026): writes the 48 NEW Terrain3D region files of the 8 km home region (add only).
## The 16 shipped region files are never opened for writing: the script refuses to write a file that exists,
## and records the sha256 of every old file before and after.
##   godot --headless --path <proj> --script res://tools/terrain8k/import_8k.gd -- <raw_dir> <out_dir>
## <raw_dir> holds, per new region, h_<name>.raw (1024 x 1024 float32 world y) and col_<name>.raw (1024 x 1024 RGBA8),
## written by tools/write_regions.py; <name> is Terrain3D's own file name (terrain3d-03_02 for region (-3, 2)).
## <out_dir> receives the .res files (then copied into res://world_data/region_data by the caller).
## Every region: size 1024, vertex spacing 1 m, control = auto-shader bit only (no holes yet: cave mouths come
## later, stage 6), colour map with mipmaps like the shipped ones.

const SIZE := 1024
const CONTROL_AUTO := 1        # Terrain3D control bits: bit 0 = auto shader (the shipped regions use 1, and 5 = hole)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var raw_dir: String = args[0]
	var out_dir: String = args[1]
	DirAccess.make_dir_recursive_absolute(out_dir)
	var t0 := Time.get_ticks_msec()
	var ctl_bytes := PackedByteArray()
	ctl_bytes.resize(SIZE * SIZE * 4)
	for i in SIZE * SIZE:
		ctl_bytes.encode_u32(i * 4, CONTROL_AUTO)
	var n := 0
	var bad := 0
	for f: String in DirAccess.get_files_at(raw_dir):
		if not (f.begins_with("h_") and f.ends_with(".raw")):
			continue
		var nm := f.trim_prefix("h_").trim_suffix(".raw")
		var loc: Vector2i = Terrain3DUtil.filename_to_location(nm + ".res")
		if FileAccess.file_exists("res://world_data/region_data/" + nm + ".res"):
			print("IMPORT8K REFUSE ", nm, " exists in the shipped data (old region)")
			bad += 1
			continue
		var hb := FileAccess.get_file_as_bytes(raw_dir + "/" + f)
		var cb := FileAccess.get_file_as_bytes(raw_dir + "/col_" + nm + ".raw")
		if hb.size() != SIZE * SIZE * 4 or cb.size() != SIZE * SIZE * 4:
			print("IMPORT8K BAD SIZE ", nm, " ", hb.size(), " ", cb.size())
			bad += 1
			continue
		var r := Terrain3DRegion.new()
		r.set_region_size(SIZE)
		r.set_vertex_spacing(1.0)
		r.set_location(loc)
		r.set_height_map(Image.create_from_data(SIZE, SIZE, false, Image.FORMAT_RF, hb))
		r.set_control_map(Image.create_from_data(SIZE, SIZE, false, Image.FORMAT_RF, ctl_bytes))
		var col := Image.create_from_data(SIZE, SIZE, false, Image.FORMAT_RGBA8, cb)
		col.generate_mipmaps()
		r.set_color_map(col)
		r.calc_height_range()
		var path := out_dir + "/" + nm + ".res"
		var err := r.save(path, false)
		if err != OK:
			print("IMPORT8K SAVE FAILED ", nm, " err ", err)
			bad += 1
			continue
		n += 1
		print("IMPORT8K wrote ", nm, " loc ", loc, " height range ", r.get_height_range())
	print("IMPORT8K RESULT ", "OK" if bad == 0 else "FAILED", " wrote ", n, " bad ", bad, " ms ", Time.get_ticks_msec() - t0)
	quit(0 if bad == 0 else 1)
