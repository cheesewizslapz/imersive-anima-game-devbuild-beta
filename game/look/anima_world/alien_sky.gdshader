// Anima alien sky (Claude, Oct 11, 2026): a painted anime sky for the home planet.
// Day: vivid blue with a soft bright horizon, big puffy cel-shaded clouds (flat tones, crisp edges),
// a large ringed planet (ring shadow, lit crescent, violet-teal bands), two small moons and the sun disc.
// Night (shared global night_amount): deep violet-blue, twinkling stars, a soft aurora band,
// and the planet and moons glow brighter (above 1.0, so the anime environment's glow picks them up).
// Everything moves on our own clock (global anima_time), never Godot's TIME, which resets every hour.
//
// Cost: the radiance cubemap pass (AT_CUBEMAP_PASS) only draws the gradient. The soft aurora is drawn in
// the half-resolution pass (AT_HALF_RES_PASS) and read back with HALF_RES_COLOR. Clouds, planet, moons and
// stars are drawn at full resolution because their edges must stay crisp; each skips work early when the
// pixel is far from it (clouds only test the 3 nearest cloud cells, the planet only its own patch of sky).
shader_type sky;
render_mode use_half_res_pass;

#include "anima_world_noise.gdshaderinc"

global uniform float anima_time;
global uniform float night_amount;

group_uniforms day_sky;
uniform vec3 day_zenith : source_color = vec3(0.07, 0.38, 0.86);
uniform vec3 day_mid : source_color = vec3(0.16, 0.60, 0.98);
uniform vec3 day_horizon : source_color = vec3(0.72, 0.91, 1.0);
uniform vec3 day_below : source_color = vec3(0.70, 0.87, 1.0);       // under the horizon: match the distance haze (fog) colour
uniform float horizon_reach : hint_range(0.02, 0.8) = 0.26;           // how high the bright horizon climbs
uniform float zenith_curve : hint_range(0.2, 3.0) = 1.1;              // bigger = deep blue only near the top

group_uniforms night_sky;
uniform vec3 night_zenith : source_color = vec3(0.03, 0.03, 0.13);
uniform vec3 night_mid : source_color = vec3(0.08, 0.07, 0.27);
uniform vec3 night_horizon : source_color = vec3(0.27, 0.17, 0.46);
uniform vec3 night_below : source_color = vec3(0.13, 0.11, 0.28);      // match the night haze colour

group_uniforms sun;
uniform vec3 sun_color : source_color = vec3(1.0, 0.98, 0.90);
uniform float sun_size_deg : hint_range(0.2, 10.0) = 2.2;             // angular radius of the disc
uniform float sun_energy : hint_range(0.0, 16.0) = 5.0;               // above 1 the disc blooms
uniform float sun_halo : hint_range(0.0, 2.0) = 0.5;
uniform float sun_halo_size_deg : hint_range(1.0, 60.0) = 16.0;

group_uniforms clouds;
uniform float cloud_coverage : hint_range(0.0, 1.0) = 0.62;           // share of cloud cells near the horizon that hold a cloud
uniform float cloud_size : hint_range(0.3, 1.3) = 1.15;              // above ~1.3 big clouds get clipped at cell edges
uniform float cloud_tower : hint_range(0.2, 3.0) = 1.3;              // how tall the cumulus towers grow
uniform float cloud_drift : hint_range(-0.05, 0.05) = 0.004;          // radians of sky per second (slow)
uniform float cloud_seed = 3.0;                                       // change to reshuffle the clouds
uniform float cloud_high_coverage : hint_range(0.0, 1.0) = 0.42;      // small clouds higher up
uniform vec3 cloud_lit : source_color = vec3(1.0, 1.0, 1.0);
uniform vec3 cloud_mid : source_color = vec3(0.82, 0.87, 0.98);
uniform vec3 cloud_shadow : source_color = vec3(0.64, 0.70, 0.92);
uniform vec3 cloud_night_lit : source_color = vec3(0.30, 0.27, 0.54);
uniform vec3 cloud_night_mid : source_color = vec3(0.19, 0.17, 0.40);
uniform vec3 cloud_night_rim : source_color = vec3(0.62, 0.56, 0.92);   // moonlit edge at night
uniform vec3 cloud_night_shadow : source_color = vec3(0.13, 0.11, 0.29);
uniform float cloud_band_lit : hint_range(-1.0, 1.0) = 0.02;          // light level above which a puff is fully lit
uniform float cloud_band_shadow : hint_range(-1.0, 1.0) = -0.38;      // below this it is in shadow
uniform float cloud_base_shade : hint_range(0.0, 0.5) = 0.12;
uniform float cloud_puff_shade : hint_range(0.0, 1.0) = 0.45;        // shade the underside of every puff (classic cumulus)         // flat shaded strip along each cloud's bottom
uniform float cloud_haze : hint_range(0.0, 1.0) = 0.35;               // low clouds fade into the horizon haze

group_uniforms planet;
uniform vec3 planet_direction = vec3(-0.58, 0.41, -0.70);             // where it hangs (normalised for you)
uniform float planet_size_deg : hint_range(0.5, 30.0) = 7.0;          // angular radius of the ball
uniform vec3 planet_color_a : source_color = vec3(0.52, 0.88, 0.90);  // teal bands
uniform vec3 planet_color_b : source_color = vec3(0.70, 0.60, 0.98);  // violet bands
uniform vec3 planet_color_c : source_color = vec3(0.93, 0.96, 1.00);  // pale bands
uniform vec3 planet_dark_color : source_color = vec3(0.26, 0.23, 0.52);
uniform float planet_band_freq : hint_range(1.0, 20.0) = 6.0;
uniform float planet_light_angle_deg : hint_range(-180.0, 180.0) = 35.0; // which side the lit crescent faces (0 = right, 90 = up)
uniform float planet_phase : hint_range(-0.95, 0.95) = -0.12;         // -1 thin crescent .. 0 half .. 1 full
uniform float planet_day_fade : hint_range(0.0, 1.0) = 0.18;          // daylight washes the lit side a little (it is behind the air)
uniform float planet_day_dark_fade : hint_range(0.0, 1.0) = 0.62;     // ...and the unlit side a lot, like a daytime moon
uniform float planet_night_glow : hint_range(1.0, 6.0) = 2.0;         // brightness at night (above 1 blooms)
uniform vec3 planet_halo_color : source_color = vec3(0.55, 0.95, 0.95);
uniform float planet_halo : hint_range(0.0, 2.0) = 0.45;
uniform vec3 ring_color_a : source_color = vec3(0.98, 0.88, 0.72);
uniform vec3 ring_color_b : source_color = vec3(0.74, 0.64, 0.96);
uniform float ring_inner : hint_range(1.05, 3.0) = 1.4;               // in planet radii
uniform float ring_outer : hint_range(1.1, 4.0) = 2.3;
uniform float ring_open_deg : hint_range(2.0, 89.0) = 17.0;           // 0 = seen edge-on, 90 = seen face-on
uniform float ring_roll_deg : hint_range(-90.0, 90.0) = -20.0;        // tilt of the ring on screen

group_uniforms moons;
uniform vec3 moon1_direction = vec3(-0.81, 0.50, -0.30);
uniform float moon1_size_deg : hint_range(0.2, 10.0) = 1.8;
uniform vec3 moon1_color : source_color = vec3(0.98, 0.84, 0.90);     // pale pink-lilac
uniform vec3 moon2_direction = vec3(-0.25, 0.21, -0.94);
uniform float moon2_size_deg : hint_range(0.2, 10.0) = 1.1;
uniform vec3 moon2_color : source_color = vec3(0.80, 0.98, 0.90);     // pale mint
uniform vec3 moon_dark_color : source_color = vec3(0.30, 0.28, 0.54);

group_uniforms stars;
uniform float star_density : hint_range(0.0, 3.0) = 1.0;
uniform float star_brightness : hint_range(0.0, 8.0) = 2.0;
uniform float star_twinkle_speed : hint_range(0.0, 10.0) = 2.2;
uniform vec3 star_tint_a : source_color = vec3(0.72, 1.0, 0.95);
uniform vec3 star_tint_b : source_color = vec3(0.92, 0.76, 1.0);

group_uniforms aurora;
uniform vec3 aurora_color_low : source_color = vec3(0.30, 1.0, 0.78);
uniform vec3 aurora_color_high : source_color = vec3(0.66, 0.36, 1.0);
uniform float aurora_strength : hint_range(0.0, 4.0) = 0.55;
uniform float aurora_azimuth_deg : hint_range(-180.0, 180.0) = 170.0; // compass direction it hangs in
uniform float aurora_span_deg : hint_range(10.0, 360.0) = 110.0;
uniform float aurora_elevation_deg : hint_range(0.0, 80.0) = 24.0;
uniform float aurora_height_deg : hint_range(2.0, 60.0) = 12.0;
group_uniforms;

const int CLOUD_PUFFS = 9;

// ---------- background gradient ----------
vec3 sky_gradient(float h, vec3 zen, vec3 mid, vec3 hor, vec3 below) {
	if (h < 0.0) {
		return mix(hor, below, smoothstep(0.0, 0.1, -h));
	}
	float a = smoothstep(0.0, horizon_reach, h);
	float b = pow(smoothstep(horizon_reach * 0.4, 1.0, h), zenith_curve);
	return mix(mix(hor, mid, a), zen, b);
}

// ---------- clouds ----------
// One ring of cloud cells around the sky (azimuth = compass angle, el = height angle, both radians).
// Each cloud is a union of round puffs on a flat base: the anime cumulus. Finds the puff in front at this
// pixel. Outputs: n = its normal in the cloud's frame (x along the sky, y up, z toward the viewer),
// sd = distance to the nearest cloud edge (negative inside), caz = that cloud's centre angle,
// ybase = height above its flat base.
void cloud_layer(float az, float el, float cells, float base_min, float base_max, float hw_min, float hw_max,
		float tall, float coverage, float seed, inout float sd, inout vec3 n, inout float caz, inout float ybase,
		inout float bestz, inout float hwo) {
	float cell_w = TAU / cells;
	float ci = floor(az / cell_w);
	float cos_el = cos(el);
	for (int k = -1; k <= 1; k++) {
		float c = ci + float(k);
		float cw = mod(c, cells);
		vec3 r1 = aw_hash31(cw * 7.31 + seed * 13.7);
		if (r1.x > coverage) {
			continue;
		}
		vec3 r2 = aw_hash31(cw * 3.17 + seed * 5.3 + 11.0);
		float cx = (c + 0.5 + (r1.y - 0.5) * 0.4) * cell_w;
		float hw = mix(hw_min, hw_max, r1.z) * cell_w * cloud_size;
		float base = mix(base_min, base_max, r2.x);
		float tower = hw * tall * cloud_tower * mix(0.45, 1.0, r2.y);
		vec2 p = vec2((az - cx) * cos_el, el - base);
		if (p.y < -hw * 0.6 || abs(p.x) > hw * 1.6 || p.y > tower + hw * 1.2) {
			continue;   // far from this cloud
		}
		float csd = 1e3;
		for (int i = 0; i < CLOUD_PUFFS; i++) {
			vec3 h = aw_hash31(cw * 19.1 + float(i) * 3.7 + seed * 2.9);
			float fi;
			float rad;
			float py;
			float prof;
			if (i < 6) {   // bottom row: wide, sitting on the base
				fi = (float(i) + 0.5) / 6.0 * 2.0 - 1.0;
				prof = 1.0 - fi * fi;
				rad = hw * (0.20 + 0.20 * prof) * mix(0.8, 1.2, h.x);
				py = rad * 0.5 + prof * tower * 0.35 * h.z;
			} else {       // top row: smaller puffs stacked in the middle
				fi = ((float(i) - 6.0) + 0.5) / 3.0 * 2.0 - 1.0;
				fi *= 0.5;
				prof = 1.0 - fi * fi;
				rad = hw * (0.16 + 0.12 * prof) * mix(0.8, 1.25, h.x);
				py = tower * mix(0.55, 0.95, h.z) * prof;
			}
			float px = fi * hw * 0.82 + (h.y - 0.5) * hw * 0.22;
			vec2 d = p - vec2(px, py);
			float dl = length(d);
			csd = min(csd, dl - rad);
			if (dl < rad && p.y >= 0.0) {
				float z = sqrt(rad * rad - dl * dl);
				float zz = z + prof * hw * 0.3 + (i < 6 ? 0.0 : hw * 0.05);
				if (zz > bestz) {
					bestz = zz;
					n = vec3(d / rad, z / rad);
					caz = cx;
					ybase = p.y;
					hwo = hw;
				}
			}
		}
		csd = max(csd, -p.y);   // flat bottom
		sd = min(sd, csd);
	}
}

// Flat-toned colour of the visible puff. caz is the cloud's centre in drifted sky angle.
vec3 cloud_colour(vec3 n, float caz_world, float ybase, float hw, vec3 L, float night, float fw) {
	vec3 f = vec3(sin(caz_world), 0.0, cos(caz_world));     // toward the cloud
	vec3 r = vec3(cos(caz_world), 0.0, -sin(caz_world));    // along the sky
	vec3 nw = r * n.x + vec3(0.0, 1.0, 0.0) * n.y - f * n.z;
	// sun light, mixed with "light from above" so every puff gets a lit top and a shaded underside
	float lam = mix(dot(nw, L), n.y * 0.9 + 0.1, cloud_puff_shade);
	// back-lit clouds get a bright rim (silver lining)
	float back = smoothstep(0.2, 0.9, dot(f, L));
	float edge = smoothstep(0.55, 0.85, 1.0 - n.z);
	lam = max(lam, mix(-1.0, 0.6, back * edge));
	float t_lit = aw_aastep(cloud_band_lit, lam, fw);
	float t_mid = aw_aastep(cloud_band_shadow, lam, fw);
	// flat shaded strip along the base
	float base_strip = 1.0 - aw_aastep(hw * cloud_base_shade, ybase, fw * 0.02);
	t_lit *= 1.0 - base_strip;
	vec3 lit = mix(cloud_lit, cloud_night_lit, night);
	vec3 mid = mix(cloud_mid, cloud_night_mid, night);
	vec3 shd = mix(cloud_shadow, cloud_night_shadow, night);
	vec3 c = mix(mix(shd, mid, t_mid), lit, t_lit);
	// at night the upper edges of each puff catch the moon and planet light
	float rim = aw_aastep(0.72, 1.0 - n.z, fw * 0.6) * step(0.0, n.y + 0.2) * night;
	return mix(c, cloud_night_rim, rim);
}

// ---------- planet and moons ----------
// Local frame looking at a sky object: q = position on its disc in units of its radius.
vec2 disc_coords(vec3 dir, vec3 f, float size_rad, out float facing) {
	facing = dot(dir, f);
	vec3 right = normalize(cross(f, vec3(0.0, 1.0, 0.0)));
	vec3 up = cross(right, f);
	return vec2(dot(dir, right), dot(dir, up)) / (max(facing, 0.0001) * tan(size_rad));
}

vec3 art_light(float angle_deg, float phase) {
	float a = radians(angle_deg);
	float s = sqrt(max(1.0 - phase * phase, 0.0));
	return normalize(vec3(cos(a) * s, sin(a) * s, phase));
}

float ring_density(float rl) {
	float u = (rl - ring_inner) / max(ring_outer - ring_inner, 0.001);
	if (u < 0.0 || u > 1.0) {
		return 0.0;
	}
	if (u < 0.16) {
		return 0.35;   // faint inner ring
	}
	if (u < 0.60) {
		return 0.95;   // main bright ring
	}
	if (u < 0.67) {
		return 0.08;   // the gap
	}
	return 0.78;       // outer ring
}

// Returns colour (rgb) and coverage (a). bg = sky behind it, used for the daylight wash.
vec4 planet_layer(vec3 dir, float night, vec3 bg, out vec3 halo) {
	halo = vec3(0.0);
	vec3 f = normalize(planet_direction);
	float facing;
	vec2 q = disc_coords(dir, f, radians(planet_size_deg), facing);
	if (facing <= 0.0) {
		return vec4(0.0);
	}
	float ql = length(q);
	float fw = fwidth(ql);
	if (ql > max(ring_outer, 1.0) * 1.1 + 2.0) {
		return vec4(0.0);
	}
	halo = planet_halo_color * planet_halo * exp(-max(ql - 1.0, 0.0) * 5.0) * step(1.0, ql) * mix(0.35, 1.0, night);
	vec3 Ll = art_light(planet_light_angle_deg, planet_phase);
	float ro = radians(ring_open_deg);
	float rr = radians(ring_roll_deg);
	vec3 rn = normalize(vec3(-sin(rr) * cos(ro), cos(rr) * cos(ro), sin(ro)));   // ring plane normal = planet's north
	float glow = mix(1.0, planet_night_glow, night);

	vec4 col = vec4(0.0);
	float zs = sqrt(max(1.0 - ql * ql, 0.0));
	float disc = 1.0 - aw_aastep(1.0, ql, fw);
	// everything that needs a screen derivative is worked out before any branch
	vec3 P = vec3(q, zs);
	float lam = dot(P, Ll);
	float fwl = fwidth(lam);
	float lat = dot(P, rn);   // bands follow the planet's equator (the ring plane), with a painted wobble
	float w = lat * planet_band_freq;
	float s1 = sin(w * PI + 0.9 * sin(w * 1.7 + 1.0) + 0.25 * sin(dot(P, vec3(4.0, 1.0, 2.0))));
	float fws = fwidth(s1);
	vec2 eye = (P.xy - vec2(0.32, -0.30)) * vec2(1.0, 2.2);
	float eye_l = length(eye);
	float fwe = fwidth(eye_l);
	if (disc > 0.0) {
		// ring shadow falling across the ball
		float rshadow = 0.0;
		float den = dot(Ll, rn);
		if (abs(den) > 0.0001) {
			float s = -dot(P, rn) / den;
			if (s > 0.0) {
				rshadow = step(0.3, ring_density(length(P + Ll * s)));
			}
		}
		vec3 band = mix(planet_color_a, planet_color_b, aw_aastep(0.3, -s1, fws));
		band = mix(band, planet_color_c, aw_aastep(0.55, s1, fws));
		// a small storm eye on the lit side
		band = mix(band, planet_color_b * 0.8, 1.0 - aw_aastep(0.13, eye_l, fwe));
		// toon light: lit, a thin terminator band, dark side
		float lit = aw_aastep(0.06, lam, fwl) * (1.0 - rshadow);
		float term = aw_aastep(-0.06, lam, fwl) * (1.0 - rshadow);
		vec3 dark = mix(planet_dark_color, band * 0.42, 0.25);
		dark = mix(dark * mix(1.0, glow * 0.5, night), bg, planet_day_dark_fade * (1.0 - night));
		vec3 c_lit = band;
		// bright atmosphere rim on the lit limb
		c_lit = mix(c_lit, planet_color_c * 1.08, aw_aastep(0.93, ql, fw));
		c_lit = mix(c_lit * glow, bg, planet_day_fade * (1.0 - night));
		vec3 c_term = mix(mix(band * 0.72, planet_color_b * 0.9, 0.3) * glow, bg, mix(planet_day_fade, planet_day_dark_fade, 0.5) * (1.0 - night));
		vec3 c = mix(mix(dark, c_term, term), c_lit, lit);
		col = vec4(c, disc);
	}
	// rings: the view ray through q meets the ring plane at depth t (toward the viewer = +z)
	float t = -(q.x * rn.x + q.y * rn.y) / rn.z;
	vec3 R = vec3(q, t);
	float rl = length(R);
	float fwr = fwidth(rl);
	float dens = ring_density(rl);
	if (dens > 0.0) {
		float edge = aw_aastep(ring_inner, rl, fwr) * (1.0 - aw_aastep(ring_outer, rl, fwr));
		float in_front = (disc > 0.0) ? aw_aastep(zs, t, 0.02) : 1.0;
		float a = dens * edge * mix(1.0 - disc, 1.0, in_front);
		// planet's shadow on the rings
		float b = dot(R, Ll);
		float c2 = dot(R, R) - 1.0;
		float pshadow = (b < 0.0 && b * b - c2 > 0.0) ? 1.0 : 0.0;
		float u = (rl - ring_inner) / max(ring_outer - ring_inner, 0.001);
		vec3 rc = mix(ring_color_a, ring_color_b, step(0.62, u) * 0.7 + step(u, 0.16));
		rc *= dot(Ll, rn) > 0.0 ? 1.0 : 0.62;   // we see the unlit face
		rc = mix(rc, planet_dark_color * 0.8, pshadow * 0.75);
		rc *= mix(1.0, glow * 0.8, night);
		rc = mix(rc, bg, planet_day_fade * (1.0 - night));
		col.rgb = mix(col.rgb, rc, a);
		col.a = max(col.a, a);
	}
	return col;
}

vec4 moon_layer(vec3 dir, vec3 mdir, float size_deg, vec3 mcol, float phase, float seed, float night, vec3 bg) {
	float facing;
	vec2 q = disc_coords(dir, normalize(mdir), radians(size_deg), facing);
	if (facing <= 0.0) {
		return vec4(0.0);
	}
	float ql = length(q);
	if (ql > 1.6) {
		return vec4(0.0);
	}
	float fw = fwidth(ql);
	float disc = 1.0 - aw_aastep(1.0, ql, fw);
	vec3 P = vec3(q, sqrt(max(1.0 - ql * ql, 0.0)));
	float lam = dot(P, art_light(planet_light_angle_deg, phase));
	vec3 c = mcol;
	// three craters as flat darker spots
	for (int i = 0; i < 3; i++) {
		vec3 h = aw_hash31(seed + float(i) * 7.7);
		vec2 cc = (h.xy - 0.5) * 1.2;
		float cr = mix(0.14, 0.3, h.z);
		float cd = length(q - cc);
		c = mix(c, mcol * 0.78, 1.0 - aw_aastep(cr, cd, fwidth(cd)));
	}
	float lit = aw_aastep(0.0, lam, fwidth(lam));
	c = mix(mix(moon_dark_color, mcol * 0.4, 0.25), c, lit);
	c *= mix(1.0, planet_night_glow * 1.1, night * (lit * 0.8 + 0.2));
	c = mix(c, bg, planet_day_fade * 0.8 * (1.0 - night));
	vec3 halo = mcol * 0.25 * exp(-max(ql - 1.0, 0.0) * 8.0) * step(1.0, ql) * night;
	return vec4(c * disc + halo, max(disc, 0.0));
}

// ---------- stars ----------
vec3 star_layer(vec3 dir, float scale, float chance, float size, float seed, float t, float pix) {
	vec3 p = dir * scale;
	vec3 cell = floor(p);
	vec3 h = aw_hash33(cell + seed);
	if (h.x > chance) {
		return vec3(0.0);
	}
	vec3 sp = normalize(cell + 0.3 + aw_hash33(cell + seed + 7.0) * 0.4);   // star direction
	float ang = length(dir - sp);                                         // ~ angle in radians
	float rad = size * mix(0.6, 1.4, h.y);
	float core = (1.0 - smoothstep(0.0, rad + pix * 0.7, ang)) * clamp(rad / (rad + pix * 0.5), 0.3, 1.0);
	float bright = h.y;
	// the brightest few get a four-point sparkle
	float sparkle = 0.0;
	if (bright > 0.86) {
		vec3 t1 = normalize(cross(sp, vec3(0.0, 1.0, 0.0)));
		vec3 t2 = cross(sp, t1);
		vec2 o = vec2(dot(dir - sp, t1), dot(dir - sp, t2));
		float arm = rad * 5.0;
		float w = pix * 0.8;
		sparkle = (1.0 - smoothstep(0.0, w, abs(o.x))) * (1.0 - smoothstep(0.0, arm, abs(o.y)))
				+ (1.0 - smoothstep(0.0, w, abs(o.y))) * (1.0 - smoothstep(0.0, arm, abs(o.x)));
		sparkle *= 0.7;
	}
	float twinkle = 0.55 + 0.45 * sin(t * star_twinkle_speed * (0.6 + h.z) + h.x * 60.0);
	vec3 tint = mix(vec3(1.0), h.z > 0.5 ? star_tint_a : star_tint_b, step(0.6, fract(h.z * 7.0)));
	return tint * (core + sparkle) * twinkle * mix(0.5, 1.0, bright);
}

// ---------- aurora (soft, drawn at half resolution) ----------
vec3 aurora(vec3 dir, float t) {
	if (dir.y <= 0.0) {
		return vec3(0.0);
	}
	float az = atan(dir.x, dir.z);
	float daz = mod(az - radians(aurora_azimuth_deg) + PI, TAU) - PI;
	float half_span = radians(aurora_span_deg) * 0.5;
	float span = 1.0 - smoothstep(half_span * 0.55, half_span, abs(daz));
	if (span <= 0.0) {
		return vec3(0.0);
	}
	float el = asin(clamp(dir.y, -1.0, 1.0));
	float hgt = radians(aurora_height_deg);
	vec3 col = vec3(0.0);
	for (int i = 0; i < 2; i++) {
		float fi = float(i);
		float base = radians(aurora_elevation_deg) + fi * hgt * 0.45
				+ (aw_vnoise1(daz * 2.2 + t * 0.035 + fi * 9.0) - 0.5) * 0.2
				+ sin(daz * 3.3 + t * 0.06 + fi * 2.0) * 0.045;
		float y = el - base;
		float bottom = smoothstep(-0.025, 0.0, y);
		float fade_up = exp(-max(y, 0.0) / (hgt * 0.45));
		float rays = 0.5 + 0.5 * aw_vnoise1(daz * 34.0 + t * 0.22 + fi * 31.0);
		float a = bottom * fade_up * rays * (1.0 - fi * 0.45);
		col += mix(aurora_color_low, aurora_color_high, smoothstep(0.0, hgt * 0.9, y)) * a;
	}
	return col * span * aurora_strength * smoothstep(0.0, 0.08, dir.y);
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float night = clamp(night_amount, 0.0, 1.0);
	// No TIME fallback on purpose: reading TIME makes Godot redraw the sky's lighting cubemap every frame.
	// In the editor (no ShaderGlobalsDriver running) the clouds simply hold still.
	float t = anima_time;
	vec3 col = mix(sky_gradient(dir.y, day_zenith, day_mid, day_horizon, day_below),
			sky_gradient(dir.y, night_zenith, night_mid, night_horizon, night_below), night);

	if (AT_CUBEMAP_PASS) {
		COLOR = col;   // reflections / ambient only need the colours, not the details
	} else if (AT_HALF_RES_PASS) {
		COLOR = night > 0.001 ? aurora(dir, t) * night : vec3(0.0);
		ALPHA = 1.0;
	} else {
		vec3 L = LIGHT0_ENABLED ? LIGHT0_DIRECTION : normalize(vec3(0.5, 0.65, 0.55));
		float pix = length(fwidth(dir));
		float above = smoothstep(-0.01, 0.01, dir.y);

		// sun
		float sun_ang = acos(clamp(dot(dir, L), -1.0, 1.0));
		float day_vis = (1.0 - night) * above;
		col += sun_color * sun_halo * exp(-sun_ang / radians(sun_halo_size_deg)) * day_vis * 0.6;
		col = mix(col, sun_color * sun_energy, (1.0 - aw_aastep(radians(sun_size_deg), sun_ang, pix)) * day_vis);

		// night: aurora (from the half-res pass) and stars
		if (night > 0.001) {
			col += HALF_RES_COLOR.rgb;
			vec3 stars = star_layer(dir, 60.0, 0.05 * star_density, 0.0022, 0.0, t, pix)
					+ star_layer(dir, 150.0, 0.035 * star_density, 0.0011, 31.0, t, pix) * 0.55;
			col += stars * star_brightness * night * smoothstep(0.02, 0.25, dir.y);
		}

		// planet and moons (behind the clouds)
		vec3 halo;
		vec3 bg = col;
		vec4 pl = planet_layer(dir, night, bg, halo);
		col += halo * above;
		col = mix(col, pl.rgb, pl.a * above);
		vec4 m1 = moon_layer(dir, moon1_direction, moon1_size_deg, moon1_color, -0.1, 3.0, night, bg);
		col = mix(col, m1.rgb, m1.a * above);
		col += m1.rgb * (1.0 - m1.a) * above;
		vec4 m2 = moon_layer(dir, moon2_direction, moon2_size_deg, moon2_color, 0.25, 9.0, night, bg);
		col = mix(col, m2.rgb, m2.a * above);
		col += m2.rgb * (1.0 - m2.a) * above;

		// clouds: a big ring of cumulus near the horizon and small puffs higher up
		float el = asin(clamp(dir.y, -1.0, 1.0));
		if (el > -0.02 && el < 1.2) {
			float drift = mod(t * cloud_drift, TAU);
			float az = atan(dir.x, dir.z) + drift;
			float sd = 1e3;
			vec3 n = vec3(0.0, 0.0, 1.0);
			float caz = 0.0;
			float yb = 1.0;
			float bestz = -1e3;
			float hw = 0.1;
			cloud_layer(az, el, 16.0, 0.015, 0.16, 0.45, 0.78, 1.0, cloud_coverage, cloud_seed, sd, n, caz, yb, bestz, hw);
			float sd_low = sd;
			if (el > 0.2) {
				bestz = -1e3;   // high clouds are separate: draw them over the low ring
				float sd2 = 1e3;
				vec3 n2 = n;
				float caz2 = caz;
				float yb2 = yb;
				float hw2 = hw;
				cloud_layer(az * 1.0, el, 24.0, 0.36, 0.62, 0.26, 0.42, 0.9, cloud_high_coverage, cloud_seed + 17.0, sd2, n2, caz2, yb2, bestz, hw2);
				if (sd2 < 0.0) {
					sd = sd2;
					n = n2;
					caz = caz2;
					yb = yb2;
					hw = hw2;
				} else {
					sd = min(sd, sd2);
				}
			}
			float cov = 1.0 - aw_aastep(0.0, sd, pix);
			if (cov > 0.0) {
				vec3 cc = cloud_colour(n, caz - drift, yb, hw, L, night, max(pix * 40.0, 0.02));
				vec3 hz = mix(day_horizon, night_horizon, night);
				cc = mix(cc, hz, cloud_haze * (1.0 - smoothstep(0.0, 0.3, el)));
				col = mix(col, cc, cov);
			}
		}
		COLOR = col;
	}
}
