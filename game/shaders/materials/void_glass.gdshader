// Void glass (voidglass, Oct 12, 2026): smoked black glass you look *into*. Three layers, each with its own strength:
//   1. surface: near-black glossy obsidian, sharp sky reflection, fresnel rim glow, faint scuffs, dust, micro-scratches;
//   2. core:    a matte black angular lattice seen through the glass (parallax), its edges traced by thin conduit lines
//               with small glowing crystal nodes;
//   3. galaxy:  a drifting nebula and stars at "infinite" depth, plus 3 star layers at finite depths that slowly flow.
// Pull (instance uniform 0..1, set per object by scripts/materials/void_pull.gd; 0 when no script): the galaxy swirls
// faster around the object's centre, zooms in and the star layers stream toward you; the surface ripples faintly.
// Works on any mesh with no UVs: everything is in object space (`pattern_scale` metres per pattern unit).
// ROOM MODE (space_mode = 1, voidroom round 2, Oct 12, 2026): for the surfaces of one hall that must read as ONE space.
//   The deep layers (nebula, far stars, galaxy, swirl, eye) are looked up from the world-space view ray, like a sky seen
//   through a window, so every surface that looks the same way shows the same stars and the seams between wall, floor
//   and ceiling disappear; the near core uses world coordinates, so its lattice continues across edges; `seed` and
//   `vortex_centre` are ignored; the pull is the material's own `room_pull` around one `room_vortex` for the whole room.
//   space_mode = 0 (the default) is the look every other use has always had.
// Keeps the anima toon look: toon bands, rim and a hard highlight from toon_light; put toon_outline in Next Pass.
// Cost and how to tune: shaders/materials/README_void_glass.md.
shader_type spatial;
render_mode cull_back;

#include "res://look/anima_toon/toon_light.gdshaderinc"

global uniform float anima_time;   // the game's own clock (TIME jumps every hour); fed by look/anima_toon/shader_globals_driver.gd
global uniform float night_amount; // 0 day .. 1 night, from the DayNight (dims the painted sky reflection)

// Set per object by void_pull.gd (set_instance_shader_parameter), so one material serves every instance.
instance uniform float pull : hint_range(0.0, 1.0) = 0.0;
// Where the vortex sits, in the mesh's own space; void_pull.gd sets it to the mesh's bounds centre.
instance uniform vec3 vortex_centre = vec3(0.0, 0.0, 0.0);
// Shifts the pattern so copies of one mesh differ; void_pull.gd sets one per object (0 = none).
instance uniform float seed = 0.0;

uniform float pattern_scale : hint_range(0.1, 20.0) = 1.0; // metres per pattern unit: ~0.5 small rocks, 1-2 trunks and pillars

group_uniforms room;
uniform int space_mode : hint_range(0, 1) = 0;                      // 0 = object space (default); 1 = room space (one continuous space)
uniform float room_parallax : hint_range(0.0, 0.3) = 0.08;          // room mode: how much the fragment's world position shifts the deep layers (0 = a perfectly flat sky)
uniform vec3 room_vortex = vec3(0.0, 4.0, 0.0);                     // room mode: the one centre the whole room's space swirls around (world space)
uniform float room_pull : hint_range(0.0, 1.0) = 0.0;               // room mode: the pull for every surface that wears this material
uniform float room_eye_cap : hint_range(0.0, 1.0) = 0.6;            // room mode: the eye is a soft glow, never brighter than this
uniform float room_flat : hint_range(0.0, 1.0) = 0.85;              // room mode: how much the glass's angle (Fresnel, mirror) is kept from dimming the space inside, so a floor seen at a slant is as bright as the wall (1 = never dims)
uniform float room_star_depth : hint_range(0.5, 20.0) = 4.0;       // room mode: multiplies the star layers' distances (bigger = smaller, finer stars)
uniform float eye_soft : hint_range(0.0, 1.0) = 0.0;                // 1 = an object-space surface also gets room mode's soft, capped eye (the hall's pillars and doors); 0 = the original small bright eye
uniform float room_spin : hint_range(0.0, 6.2832) = 0.0;            // room mode: the pull's spin angle, added up on the CPU (void_room.gd) so it never jumps when the pull changes

uniform float floor_lattice : hint_range(0.0, 1.0) = 0.35;         // room mode: brightness of a faint world-space lattice under the glass floor across the fight area (0 = none)
uniform float floor_radius = 12.0;                                  // room mode: the fight area's radius, metres, about the room's origin
uniform vec3 floor_lattice_color : source_color = vec3(0.35, 0.6, 1.0);

group_uniforms surface;
uniform vec3 glass_tint : source_color = vec3(0.028, 0.026, 0.036); // near-black, so the toon light bands still read
uniform float reflection : hint_range(0.0, 1.0) = 0.8;            // sky reflection strength (real sky + painted mirror line)
uniform float gloss : hint_range(0.0, 1.0) = 0.94;                // 1 = mirror sharp
uniform vec3 sky_top : source_color = vec3(0.25, 0.5, 0.95);      // the painted reflection: a crisp sky/ground split,
uniform vec3 sky_horizon : source_color = vec3(0.75, 0.88, 1.0);  // the anime way to say "mirror polished"
uniform vec3 sky_ground : source_color = vec3(0.04, 0.05, 0.06);
uniform vec3 rim_color : source_color = vec3(0.55, 0.62, 1.0);
uniform float rim_glow : hint_range(0.0, 4.0) = 0.65;              // fresnel rim glow (above ~1 blooms)
uniform float rim_power : hint_range(1.0, 8.0) = 4.0;
uniform float scuff_amount : hint_range(0.0, 1.0) = 0.45;         // scuffs and micro-scratches
uniform float dust_amount : hint_range(0.0, 1.0) = 0.35;          // dust on up-facing faces

group_uniforms core;
uniform float core_amount : hint_range(0.0, 1.0) = 1.0;           // 0 = no core
uniform float core_depth : hint_range(0.05, 4.0) = 0.55;          // pattern units behind the surface
uniform float core_cell : hint_range(0.05, 4.0) = 0.17;           // one lattice step (blocks are 3 steps wide)
uniform float core_fill : hint_range(0.0, 1.0) = 0.2;             // how much of the inside is solid block
uniform vec3 core_line_color : source_color = vec3(0.35, 0.45, 0.7);
uniform float line_glow : hint_range(0.0, 4.0) = 0.6;             // conduit lines along the block edges
uniform vec3 node_color : source_color = vec3(0.45, 0.95, 1.0);
uniform float node_glow : hint_range(0.0, 8.0) = 2.6;             // crystal nodes (above 1 blooms)

group_uniforms galaxy;
uniform float galaxy_amount : hint_range(0.0, 3.0) = 1.0;
uniform vec3 nebula_a : source_color = vec3(0.16, 0.08, 0.42);
uniform vec3 nebula_b : source_color = vec3(0.05, 0.30, 0.55);
uniform float nebula_amount : hint_range(0.0, 3.0) = 1.0;
uniform vec3 star_tint : source_color = vec3(0.75, 0.85, 1.0);
uniform float star_amount : hint_range(0.0, 4.0) = 1.6;
uniform float star_density : hint_range(0.0, 1.0) = 0.7;
uniform float galaxy_depth : hint_range(0.2, 6.0) = 1.0;          // stretches the star layers' virtual depths
uniform float drift : hint_range(0.0, 1.0) = 0.15;                // nebula drift and slow swirl at rest
uniform float twinkle : hint_range(0.0, 1.0) = 0.35;

group_uniforms pull_feel;
uniform float pull_swirl : hint_range(0.0, 4.0) = 1.4;
uniform float pull_zoom : hint_range(0.0, 2.0) = 0.6;
uniform float pull_flow : hint_range(0.0, 1.0) = 0.25;            // star layers stream toward the surface
uniform float ripple_amount : hint_range(0.0, 0.5) = 0.08;

group_uniforms lod;
uniform float detail_far = 45.0;                                  // metres: past this only nebula + deep stars

varying vec3 v_obj;
varying vec3 v_nobj;
varying vec3 v_cam_obj;
varying float v_up;
varying vec3 v_world;
varying vec3 v_nworld;
varying vec3 v_cam_world;

const mat3 CORE_ROT = mat3(vec3(0.62921, 0.69053, -0.35675), vec3(-0.24405, 0.61131, 0.75282), vec3(0.73793, -0.38661, 0.55316));

// Hashes without sine (stable on every GPU).
float hash13(vec3 p3) {
	p3 = fract(p3 * 0.1031);
	p3 += dot(p3, p3.zyx + 31.32);
	return fract((p3.x + p3.y) * p3.z);
}

vec4 hash43(vec3 p) {
	vec4 p4 = fract(vec4(p.xyzx) * vec4(0.1031, 0.1030, 0.0973, 0.1099));
	p4 += dot(p4, p4.wzxy + 33.33);
	return fract((p4.xxyz + p4.yzzw) * p4.zywx);
}

float vnoise(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash13(i), hash13(i + vec3(1, 0, 0)), f.x),
				mix(hash13(i + vec3(0, 1, 0)), hash13(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(hash13(i + vec3(0, 0, 1)), hash13(i + vec3(1, 0, 1)), f.x),
				mix(hash13(i + vec3(0, 1, 1)), hash13(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

// Stars in a 3D cell field, read where the layer's surface cuts it: one star per cell at most, so one hash per call.
// fp = pixel footprint in cell units: stars smaller than a pixel fade instead of sparkling.
vec3 stars(vec3 x, float density, float fp, float t) {
	vec3 c = floor(x);
	vec4 h = hash43(c);
	vec3 d = fract(x) - (0.3 + 0.4 * h.xyz);
	float r = 0.1 + 0.18 * h.w * h.w;
	float on = step(1.0 - density, fract(h.w * 7.13));
	float core = 1.0 - smoothstep(0.0, r, length(d));
	float tw = 1.0 - twinkle * 0.5 * (1.0 + sin(t * (1.5 + 3.0 * h.x) + h.y * 6.283));
	float vis = 1.0 - smoothstep(0.7, 1.6, fp / r);
	vec3 col = mix(vec3(1.0), star_tint, h.z) * (0.6 + 1.8 * h.w);
	return col * core * sqrt(core) * on * tw * vis;
}

// Rotate v around unit axis k by angle a (Rodrigues).
vec3 rot_axis(vec3 v, vec3 k, float a) {
	float c = cos(a);
	float s = sin(a);
	return v * c + cross(k, v) * s + k * dot(k, v) * (1.0 - c);
}

// Core solidity: solid blocks 3 lattice steps wide, so the slice shows big angular shapes.
float core_solid(vec3 id) {
	return step(hash13(floor(id / 3.0) + 11.7), core_fill);
}

void vertex() {
	v_obj = VERTEX;
	v_nobj = NORMAL;
	v_cam_obj = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	v_up = normalize(mat3(MODEL_MATRIX) * NORMAL).y;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_nworld = normalize(mat3(MODEL_MATRIX) * NORMAL);
	v_cam_world = CAMERA_POSITION_WORLD;
}

void fragment() {
	bool room = space_mode == 1;                       // room mode: world space, one centre, one pattern for every surface
	float t = anima_time;
	float pl = clamp(room ? room_pull : pull, 0.0, 1.0);
	vec3 pos = room ? v_world : v_obj;                 // the fragment, in the space the patterns live in
	vec3 cam = room ? v_cam_world : v_cam_obj;
	vec3 vcen = room ? room_vortex : vortex_centre;
	vec3 p = pos / pattern_scale + (room ? vec3(0.0) : (fract(seed * vec3(0.1031, 0.1137, 0.1279)) - 0.5) * 190.0 * step(0.5, seed));  // kept under ~100 units: float precision
	vec3 n_obj = room ? v_nworld : normalize(v_nobj);
	vec3 rd = normalize(pos - cam);                    // view ray pointing into the glass (object space; world space in room mode)
	float dist = length(VERTEX);
	float fpw = length(fwidth(pos)) / pattern_scale;   // one pixel, in pattern units, on the surface
	float fpa = room ? length(fwidth(rd)) : 0.0;       // room mode: one pixel as an angle

	// --- pull: faint surface ripple, rings out from the vortex centre ---
	vec3 from_c = pos - vcen;
	float rr = length(from_c) / pattern_scale;
	float wave = sin(rr * 9.0 - t * 4.0) * ripple_amount * pl;
	vec3 tang = normalize(from_c + vec3(1e-4)) - n_obj * dot(normalize(from_c + vec3(1e-4)), n_obj);
	vec3 n_rip = normalize(n_obj + tang * wave);
	NORMAL = normalize(NORMAL + (room ? (VIEW_MATRIX * vec4(tang * wave, 0.0)).xyz : (VIEW_MATRIX * MODEL_MATRIX * vec4(tang * wave, 0.0)).xyz));

	// --- layer 1: the surface ---
	float n_lo = vnoise(p * 1.7 + 4.1);                 // dust patches + scuff placement
	float n_hi = vnoise(p * 6.0);                       // small scuffs + where scratches run
	float dust = smoothstep(0.45, 0.85, n_lo) * smoothstep(-0.2, 0.8, v_up) * dust_amount;
	float scratch = 0.0;
	{
		// two sets of fine straight scratches, each line kept or dropped by a hash, masked into patches
		vec3 dirs[2] = vec3[](vec3(0.83, 0.31, 0.46), vec3(-0.27, 0.88, 0.39));
		for (int k = 0; k < 2; k++) {
			float u = dot(p, dirs[k]) * 38.0 + float(k) * 0.37;
			float w = fwidth(u);
			float keep = step(0.9, hash13(vec3(floor(u), float(k), 2.0)));
			float line = 1.0 - smoothstep(0.0, 0.06 + w, abs(fract(u) - 0.5));
			scratch += line * keep * (1.0 - smoothstep(0.3, 0.9, w));
		}
		scratch *= smoothstep(0.55, 0.75, n_hi) * smoothstep(0.3, 0.6, n_lo) * scuff_amount * 0.6;
	}
	float scuff = clamp(scratch + scuff_amount * 0.25 * smoothstep(0.6, 0.9, n_hi), 0.0, 1.0);
	ALBEDO = glass_tint + vec3(0.05, 0.048, 0.045) * scuff + vec3(0.10, 0.09, 0.08) * dust;
	ROUGHNESS = mix(1.0 - gloss, 0.45, clamp(scuff * 0.6 + dust, 0.0, 1.0));
	METALLIC = 0.0;
	SPECULAR = reflection * 0.5 * (1.0 - dust * 0.7);  // the real sky reflection (Forward+), kept modest

	float ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float fres = pow(1.0 - ndv, rim_power);
	vec3 rim = rim_color * fres * rim_glow;

	// --- the inside: ray bends slightly entering the glass ---
	vec3 ri = rd;
	float cosv = 1.0;
	if (!room) {                                      // (room mode: no bend and no cos, so the same ray sees the same thing on every surface)
		ri = refract(rd, n_rip, 0.82);
		if (dot(ri, ri) < 0.01) {
			ri = rd;
		}
		cosv = max(dot(ri, -n_obj), 0.22);            // grazing rays clamp, so layers don't stretch to infinity
	}

	// --- layer 3: the galaxy (direction only = infinitely far) ---
	vec3 axis = normalize(vcen - cam + vec3(1e-4));    // the vortex sits on the object's centre as seen by the viewer (room mode: on the room's one centre)
	float eye = max(dot(rd, axis), 0.0);                // unbent ray: the eye stays a round spot, even behind a curved face
	vec3 gpar = room ? pos * (room_parallax / 20.0) : vec3(0.0);   // room mode: a little shift by where the fragment is, so the sky is not perfectly flat
	vec3 g = normalize(ri + axis * pl * pull_zoom + gpar);          // zoom toward the centre
	float vc = max(dot(g, axis), 0.0);
	float swirl = (room ? room_spin : t * (0.02 * drift + 0.25 * pull_swirl * pl)) + pl * pull_swirl * 1.8 * vc * vc;
	g = rot_axis(g, axis, swirl);
	if (room) {
		g = rot_axis(g, vec3(0.0, 1.0, 0.0), t * 0.02 * drift);     // the slow drift at rest turns the whole sky about the room's up axis
	}
	vec3 gn = room ? g : g + p * 0.22;                 // nebula a few units deep, so even a pebble shows cloud structure
	float n1 = vnoise(gn * 3.1 + vec3(t * 0.01 * drift));
	float n2 = vnoise(gn * 7.3 - vec3(t * 0.015 * drift));
	float wisp = 1.0 - abs(2.0 * n2 - 1.0);           // ridges: thin filaments inside the clouds
	float neb = smoothstep(0.42, 0.8, n1) * (0.35 + 0.9 * wisp * wisp);
	float band = exp(-pow(dot(g, normalize(vec3(0.3, 1.0, 0.2))) * 2.2, 2.0));  // a faint milky band
	vec3 col = mix(nebula_a, nebula_b, smoothstep(0.3, 0.7, n2)) * (0.05 + 1.1 * neb) * (0.4 + 0.6 * band) * nebula_amount;
	if (room || eye_soft > 0.5) {
		// a soft wide glow with a ceiling on its brightness (never white): the one eye of the whole room
		float eg = exp(-(1.0 - eye) * (170.0 - 80.0 * pl));
		col += mix(nebula_b, vec3(0.8, 0.86, 1.0), 0.45) * room_eye_cap * (1.0 - exp(-1.6 * eg)) * pl * nebula_amount;
	} else {
		float eye_glow = exp(-(1.0 - eye) * (900.0 - 500.0 * pl));  // a small bright eye where the vortex sits
		col += mix(nebula_b, vec3(1.0), 0.6) * (eye_glow * 1.1 + eye_glow * eye_glow * 1.7) * pl * nebula_amount;
	}
	float fpg = length(fwidth(g)) * 40.0;
	col += stars(g * 40.0, star_density, fpg, t) * (0.6 + 0.6 * band) * star_amount;
	if (pl > 0.05) {
		// pulled in: each deep star leaves two fainter copies further toward the centre, a streak into the eye
		for (int k = 1; k < 3; k++) {
			vec3 gk = rot_axis(normalize(ri + axis * pl * pull_zoom * (1.0 + 0.22 * float(k)) + gpar), axis, swirl);
			if (room) {
				gk = rot_axis(gk, vec3(0.0, 1.0, 0.0), t * 0.02 * drift);
			}
			col += stars(gk * 40.0, star_density, fpg, t) * (0.6 + 0.6 * band) * star_amount * pl * (0.55 - 0.15 * float(k));
		}
	}

	float lod = smoothstep(detail_far * 0.7, detail_far, dist);
	vec3 core_col = vec3(0.0);
	float solid_here = 0.0;
	if (lod < 0.999) {
		// --- layer 2: the core, a lattice slice at a fixed depth behind the surface ---
		if (core_amount > 0.001) {
			vec3 x = p + ri * (core_depth / cosv);
			vec3 c = CORE_ROT * x / core_cell;
			vec3 id = floor(c);
			vec3 f = fract(c) - 0.5;
			vec3 af = abs(f);
			float m = max(af.x, max(af.y, af.z));
			vec3 ax = step(vec3(m), af);
			float s0 = core_solid(id);
			float s1 = core_solid(id + ax * sign(f));
			float fpc = fpw / core_cell / cosv;
			float e = 0.5 - m;                             // distance to the nearest face of this block
			float lw = 0.035 + fpc * 0.8;
			float outline = (1.0 - smoothstep(lw * 0.5, lw, e)) * abs(s0 - s1);
			// conduit: one mid line through some solid blocks
			float k = hash13(id + 7.7);
			float mid = k < 0.33 ? af.x : (k < 0.66 ? af.y : af.z);
			float conduit = s0 * step(0.6, fract(k * 9.1)) * (1.0 - smoothstep(lw * 0.3, lw * 0.6, mid));
			// crystal nodes where the slice passes near a block corner on an edge
			float cd = length(vec3(0.5) - af);
			float node_on = abs(s0 - s1) * step(0.35, hash13(id + sign(f) * 0.5 + 21.0));
			float nr = 0.13;
			float node = (1.0 - smoothstep(nr * 0.4, nr, cd)) * node_on;
			// and small studs along the edge lines, one per lattice step, where the line crosses a step's mid-plane
			vec3 o = af + ax * 10.0;
			float mo = min(o.x, min(o.y, o.z));
			node += outline * (1.0 - smoothstep(0.03 + fpc, 0.07 + fpc, mo)) * step(0.5, hash13(id + 5.3));
			float halo = exp(-cd * 9.0) * node_on * 0.35;
			float pulse = 0.75 + 0.25 * sin(t * 1.3 + hash13(id) * 6.283 + pl * t * 3.0);
			solid_here = max(s0, outline * 0.6) * core_amount;
			core_col = (core_line_color * (outline + conduit * 0.6) * line_glow
					+ node_color * (node + halo) * node_glow * pulse) * core_amount;
			core_col += vec3(0.012, 0.012, 0.018) * s0 * core_amount;  // matte black sheen of the blocks
		}
		// finite-depth star layers: each drifts from far to near and fades at both ends (flow speeds up with pull)
		vec3 near_col = vec3(0.0);
		vec3 far_col = vec3(0.0);
		float flow = 0.004 * drift + pull_flow * pl * 0.35;
		for (int i = 0; i < 3; i++) {
			float ph = t * flow + float(i) / 3.0;
			float cyc = floor(ph);
			float fr = ph - cyc;
			float d = mix(5.0, 0.25, fr) * galaxy_depth;
			vec3 x = (room ? p * room_parallax : p) + ri * (d * (room ? room_star_depth : 1.0) / cosv) + vec3(cyc * 17.3, float(i) * 31.1, cyc * 7.9);
			float cell = 0.22;
			float fps = room ? fpa * d * room_star_depth / cell : fpw * (1.0 + d) / cell;  // pixel size at the layer, in cells
			vec3 s = stars(x / cell, star_density, fps, t + float(i) * 2.0);
			s *= sin(3.14159 * fr) * (0.5 + 0.5 * fr) * star_amount;
			if (d > core_depth) {
				far_col += s;
			} else {
				near_col += s;
			}
		}
		vec3 detail = (col + far_col) * (1.0 - solid_here) + core_col + near_col;
		col = mix(detail, col * (1.0 - 0.6 * core_amount * core_fill), lod);
	} else {
		col *= 1.0 - 0.6 * core_amount * core_fill;      // far away: the core reads as a darker inside
	}

	float see_in = (1.0 - fres * 0.85) * (1.0 - dust * 0.7) * (1.0 - scuff * 0.35);

	// painted mirror: a crisp sky/ground split in the reflected direction, strongest at grazing angles
	vec3 rw = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	vec3 sky = mix(sky_horizon, sky_top, smoothstep(0.0, 0.6, rw.y));
	sky = mix(sky_ground, sky, smoothstep(-0.015, 0.015, rw.y));
	sky *= mix(1.0, 0.12, clamp(night_amount, 0.0, 1.0));
	float schlick = 0.1 + 0.9 * pow(1.0 - ndv, 5.0);
	float shine = reflection * schlick * (1.0 - clamp(scuff * 0.5 + dust, 0.0, 0.8));

	float through = see_in * (1.0 - shine);
	if (room) {
		// the angle of the glass must not change how bright the space behind it is (it would draw a horizon where floor meets wall)
		through = mix(through, 1.0 - 0.35 * (dust + scuff * 0.5), room_flat);
	}
	vec3 floor_col = vec3(0.0);
	if (room && floor_lattice > 0.001 && v_nworld.y > 0.9) {
		// the fight area's footing: a faint lattice (a 2 m grid and rings every 3 m) a little under the glass, in world space,
		// fading out at the area's edge; lines thinner than a pixel fade instead of shimmering
		float rf = length(pos.xz);
		float area = 1.0 - smoothstep(floor_radius - 2.2, floor_radius - 0.5, rf);
		if (area > 0.001) {
			vec3 q = pos + rd * (0.25 / max(-rd.y, 0.08));
			vec2 u = q.xz / 2.0;
			vec2 fu = fwidth(u);
			vec2 gd = abs(fract(u - 0.5) - 0.5);
			vec2 lw = vec2(0.02) + fu;
			vec2 gl = 1.0 - smoothstep(lw * 0.5, lw, gd);
			float ur = length(q.xz) / 3.0;
			float fr = fwidth(ur);
			float rl = 1.0 - smoothstep(0.01 + fr * 0.5, 0.02 + fr, abs(fract(ur - 0.5) - 0.5));
			float fade = 1.0 - smoothstep(0.25, 0.6, max(max(fu.x, fu.y), fr));
			floor_col = floor_lattice_color * floor_lattice * 0.6 * max(max(gl.x, gl.y), rl * 0.8) * area * fade;
		}
	}
	EMISSION = col * galaxy_amount * through + sky * shine + rim * (1.0 + pl * 0.5) + floor_col;
}

void light() {
	DIFFUSE_LIGHT += toon_diffuse(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR, LIGHT_IS_DIRECTIONAL);
	SPECULAR_LIGHT += toon_spec(NORMAL, VIEW, LIGHT, ATTENUATION, LIGHT_COLOR) + toon_rim(NORMAL, VIEW, LIGHT, ATTENUATION, LIGHT_COLOR);
}
