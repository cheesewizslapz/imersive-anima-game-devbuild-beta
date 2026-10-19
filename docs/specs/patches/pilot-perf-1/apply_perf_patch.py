"""Pilot performance patch 1: test-only measurement switches + low-poly plant switch.

Run from the pilot folder (the one with project.godot):
    python -I apply_perf_patch.py            # dry run: checks every anchor, writes nothing
    python -I apply_perf_patch.py --write    # backs up both scripts, then patches

Default game behaviour is unchanged: every new behaviour needs a command-line switch.
All anchors are checked in both files before anything is written; any mismatch aborts.
Prints PERF_PATCH_DONE on success (require this marker, not just the exit code).
"""
import shutil
import sys
from pathlib import Path

MARK = "## PERF-PATCH-1"

PILOT_EDITS = [
    ("vars", "var finishing=false\n",
     "var finishing=false\n" + MARK + " (test-only switches; defaults change nothing)\n"
     "var perf_lowpoly=false\nvar perf_label=\"\"\nvar perf_hide=[]\nvar perf_no_msaa=false\n"
     "var perf_no_omni_shadows=false\nvar perf_shadow_distance=0.0\nvar perf_at=[]\n"
     "var perf_gpu: Array[float]=[]\nvar perf_cpu: Array[float]=[]\n"),
    ("parse call", "\trng.seed=412803\n", "\trng.seed=412803\n\t_parse_perf_flags()\n"),
    ("apply call",
     "\tstarter_resources=load(\"res://scripts/starter_resources.gd\").new();add_child(starter_resources);starter_resources.setup(self)\n",
     "\tstarter_resources=load(\"res://scripts/starter_resources.gd\").new();add_child(starter_resources);starter_resources.setup(self)\n\t_apply_perf_flags()\n"),
    ("rosette rows",
     "\t\tfor i in 33:\n\t\t\tvar t=float(i)/32;var width=pow(maxf(sin(PI*t),.001),.72)*.42\n\t\t\tfor j in 17:\n\t\t\t\tvar u=float(j)/16;var x=(u*2-1)*width\n",
     "\t\tvar rr=13 if perf_lowpoly else 33;var rc=7 if perf_lowpoly else 17\n\t\tfor i in rr:\n\t\t\tvar t=float(i)/(rr-1);var width=pow(maxf(sin(PI*t),.001),.72)*.42\n\t\t\tfor j in rc:\n\t\t\t\tvar u=float(j)/(rc-1);var x=(u*2-1)*width\n"),
    ("rosette index",
     "\t\tfor i in 32:\n\t\t\tfor j in 16:\n\t\t\t\tvar a=i*17+j\n\t\t\t\tfor k in [a,a+1,a+17,a+1,a+18,a+17]:st.add_index(k)\n",
     "\t\tfor i in rr-1:\n\t\t\tfor j in rc-1:\n\t\t\t\tvar a=i*rc+j\n\t\t\t\tfor k in [a,a+1,a+rc,a+1,a+rc+1,a+rc]:st.add_index(k)\n"),
    ("fan rows",
     "\tfor i in 25:\n\t\tvar t=float(i)/24\n\t\tfor j in 33:\n",
     "\tvar fr=9 if perf_lowpoly else 25\n\tfor i in fr:\n\t\tvar t=float(i)/(fr-1)\n\t\tfor j in 33:\n"),
    ("fan index",
     "\tfor i in 24:\n\t\tfor j in 32:\n\t\t\tvar a=i*33+j\n\t\t\tfor q in [a,a+1,a+33,a+1,a+34,a+33]:st.add_index(q)\n\tst.generate_normals();st.generate_tangents();fan_mesh=st.commit()\n",
     "\tfor i in fr-1:\n\t\tfor j in 32:\n\t\t\tvar a=i*33+j\n\t\t\tfor q in [a,a+1,a+33,a+1,a+34,a+33]:st.add_index(q)\n\tst.generate_normals();st.generate_tangents();fan_mesh=st.commit()\n"),
    ("cup rows",
     "\tfor i in 25:\n\t\tvar t=float(i)/24;var radius=.065+.51*pow(t,1.65)\n",
     "\tvar cr=9 if perf_lowpoly else 25\n\tfor i in cr:\n\t\tvar t=float(i)/(cr-1);var radius=.065+.51*pow(t,1.65)\n"),
    ("cup index",
     "\tfor i in 24:\n\t\tfor j in 32:\n\t\t\tvar a=i*33+j\n\t\t\tfor q in [a,a+1,a+33,a+1,a+34,a+33]:st.add_index(q)\n\tst.generate_normals();st.generate_tangents();var cup_mesh=st.commit()\n",
     "\tfor i in cr-1:\n\t\tfor j in 32:\n\t\t\tvar a=i*33+j\n\t\t\tfor q in [a,a+1,a+33,a+1,a+34,a+33]:st.add_index(q)\n\tst.generate_normals();st.generate_tangents();var cup_mesh=st.commit()\n"),
    ("tick call", "\telapsed+=delta;frame+=1\n", "\telapsed+=delta;frame+=1\n\t_perf_tick()\n"),
]

PILOT_APPEND = '''

''' + MARK + ''' helpers. Groups are matched by node-name fragments (Godot may prefix duplicates).
const PERF_GROUPS={"rosettes":["NativeCurvedBlade","NativeLeafStalk"],"fronds":["GreenMidstoryFrond","CyanRibbedCompoundFrond","ArchedMidstoryRachis","CompoundFrondLivingStem"],"carpet":["OverlappingUnderstory"],"ferns":["NativeUnderstory"],"background":["DistantNativeCanopy"]}

func _parse_perf_flags() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg=="--lowpoly-plants":perf_lowpoly=true
		elif arg=="--no-msaa":perf_no_msaa=true
		elif arg=="--no-omni-shadows":perf_no_omni_shadows=true
		elif arg.begins_with("--shadow-distance="):perf_shadow_distance=float(arg.split("=")[1])
		elif arg.begins_with("--hide="):perf_hide=Array(arg.split("=")[1].split(","))
		elif arg.begins_with("--perf-report="):perf_label=arg.split("=")[1]
		elif arg.begins_with("--perf-at="):perf_at=Array(arg.split("=")[1].split(","))

func _apply_perf_flags() -> void:
	for group in perf_hide:
		if not PERF_GROUPS.has(group):push_error("Unknown --hide group: "+str(group));continue
		for child in world.get_children():
			for fragment in PERF_GROUPS[group]:
				if child is Node3D and String(child.name).contains(fragment):child.visible=false;break
	if perf_no_msaa:get_viewport().msaa_3d=Viewport.MSAA_DISABLED
	if perf_no_omni_shadows:
		for light in world.find_children("*","OmniLight3D",true,false):light.shadow_enabled=false
	if perf_shadow_distance>0:scene_sun.directional_shadow_max_distance=perf_shadow_distance
	if perf_at.size()>=2:
		var x=float(perf_at[0]);var z=float(perf_at[1])
		player.position=Vector3(x,height_at(x,z)+.1,z);player.velocity=Vector3.ZERO
		if perf_at.size()>=3:player.yaw=float(perf_at[2])

func _perf_median(values: Array) -> float:
	if values.is_empty():return -1.0
	var sorted=values.duplicate();sorted.sort();return sorted[sorted.size()/2]

func _placement_hash() -> String:
	# Positions of every built node, to the millimetre. Must match between runs whose
	# flags only hide or simplify meshes; a change means the forest layout moved.
	var text=""
	for node in world.find_children("*","Node3D",true,false):
		var p=node.global_position;text+="%.3f,%.3f,%.3f;"%[p.x,p.y,p.z]
	return text.md5_text()

func _perf_tick() -> void:
	if perf_label=="" or finishing:return
	var vp=get_viewport().get_viewport_rid()
	if frame==1:
		RenderingServer.viewport_set_measure_render_time(vp,true)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED);Engine.max_fps=0
	if frame>120 and frame<=600:
		perf_gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
		perf_cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(vp))
	if frame==600:
		var data={"label":perf_label,"flags":OS.get_cmdline_user_args(),"adapter":RenderingServer.get_video_adapter_name(),
			"resolution":[get_viewport().size.x,get_viewport().size.y],"vsync":"disabled","frames_measured":perf_gpu.size(),
			"gpu_ms_median":_perf_median(perf_gpu),"cpu_render_ms_median":_perf_median(perf_cpu),
			"draw_calls":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			"objects":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),
			"primitives":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			"video_mem_bytes":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED),
			"placement_hash":_placement_hash(),"camera_xyz":[get_viewport().get_camera_3d().global_position.x,get_viewport().get_camera_3d().global_position.y,get_viewport().get_camera_3d().global_position.z],
			"boundary":"GPU timer, frames 121-600 after load, one camera; local observation, not acceptance."}
		var file=FileAccess.open("res://evidence/perf-"+perf_label+".json",FileAccess.WRITE);file.store_string(JSON.stringify(data,"  "));file.close()
		print("PERF_REPORT_DONE ",perf_label)
		_finish()
'''

ACCENT_EDITS = [
    ("frond begin",
     "\t\t\tvar begin=pair*2*63+(0 if sign_value<0 else 63)\n",
     "\t\t\tvar fq=5 if host.perf_lowpoly else 9;var fu=4 if host.perf_lowpoly else 7;var per=fq*fu " + MARK + "\n\t\t\tvar begin=pair*2*per+(0 if sign_value<0 else per)\n"),
    ("frond rows",
     "\t\t\tfor i in 9:\n\t\t\t\tvar q=float(i)/8\n\t\t\t\tfor j in 7:\n\t\t\t\t\tvar u=float(j)/6;var side=u*2-1\n",
     "\t\t\tfor i in fq:\n\t\t\t\tvar q=float(i)/(fq-1)\n\t\t\t\tfor j in fu:\n\t\t\t\t\tvar u=float(j)/(fu-1);var side=u*2-1\n"),
    ("frond index",
     "\t\t\tfor i in 8:\n\t\t\t\tfor j in 6:\n\t\t\t\t\tvar a=begin+i*7+j\n\t\t\t\t\tfor vertex in [a,a+1,a+7,a+1,a+8,a+7]:st.add_index(vertex)\n",
     "\t\t\tfor i in fq-1:\n\t\t\t\tfor j in fu-1:\n\t\t\t\t\tvar a=begin+i*fu+j\n\t\t\t\t\tfor vertex in [a,a+1,a+fu,a+1,a+fu+1,a+fu]:st.add_index(vertex)\n"),
    ("carpet rows",
     "\tfor i in 9:\n\t\tvar t=float(i)/8\n\t\tfor j in 7:\n\t\t\tvar u=float(j)/6;var side=u*2-1\n",
     "\tvar pr=5 if host.perf_lowpoly else 9;var pc=7\n\tfor i in pr:\n\t\tvar t=float(i)/(pr-1)\n\t\tfor j in pc:\n\t\t\tvar u=float(j)/(pc-1);var side=u*2-1\n"),
    ("carpet index",
     "\tfor i in 8:\n\t\tfor j in 6:\n\t\t\tvar a=i*7+j\n\t\t\tfor vertex in [a,a+1,a+7,a+1,a+8,a+7]:st.add_index(vertex)\n",
     "\tfor i in pr-1:\n\t\tfor j in pc-1:\n\t\t\tvar a=i*pc+j\n\t\t\tfor vertex in [a,a+1,a+pc,a+1,a+pc+1,a+pc]:st.add_index(vertex)\n"),
    ("carpet stat", "\"triangles_per_leaf\":96", "\"triangles_per_leaf\":(pr-1)*(pc-1)*2"),
]


def patch_text(raw: str, edits, label: str, append: str = "") -> str:
    crlf = "\r\n" in raw
    text = raw.replace("\r\n", "\n")
    if MARK in text:
        raise SystemExit(f"ABORT {label}: already patched ({MARK} found)")
    for name, old, new in edits:
        count = text.count(old)
        if count != 1:
            raise SystemExit(f"ABORT {label}: anchor '{name}' found {count} times (need exactly 1); nothing written")
        text = text.replace(old, new)
    text = text.rstrip("\n") + "\n" + append if append else text
    return text.replace("\n", "\r\n") if crlf else text


def main() -> None:
    root = Path.cwd()
    pilot = root / "scripts" / "pilot.gd"
    accents = root / "scripts" / "forest_accents.gd"
    if not (root / "project.godot").exists() or not pilot.exists() or not accents.exists():
        raise SystemExit("ABORT: run from the pilot folder (project.godot, scripts/pilot.gd, scripts/forest_accents.gd)")
    raw_p = pilot.read_bytes().decode("utf-8")
    raw_a = accents.read_bytes().decode("utf-8")
    new_p = patch_text(raw_p, PILOT_EDITS, "pilot.gd", PILOT_APPEND)
    new_a = patch_text(raw_a, ACCENT_EDITS, "forest_accents.gd")
    if "--write" not in sys.argv:
        print("DRY RUN OK: all anchors matched exactly once in both files. Re-run with --write.")
        print("PERF_PATCH_DONE dry-run")
        return
    for path in (pilot, accents):
        backup = path.with_name(path.name + ".pre-perf-patch")
        if backup.exists():
            raise SystemExit(f"ABORT: backup {backup.name} already exists; move it aside first")
        shutil.copy2(path, backup)
    pilot.write_bytes(new_p.encode("utf-8"))
    accents.write_bytes(new_a.encode("utf-8"))
    print("Patched scripts/pilot.gd and scripts/forest_accents.gd; backups *.pre-perf-patch beside them.")
    print("PERF_PATCH_DONE write")


if __name__ == "__main__":
    main()
