"""Pack a finished run into one JSON file for the viewer, and build the self-contained viewer page.

Usage from code: export(sim, snaps, years, out_json, picture_png=None); build_html(out_json, out_html).
The map background is the Land v2 map picture (land/render.py), embedded as a JPEG.
"""
import base64
import io
import json
import os
import tempfile

import numpy as np
from PIL import Image

from sim import YEAR, TASKS, POS_UNIT
from knowledge import NAMES
from simulation_mode import mode_note

TEMPLATE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "viewer_template.html")


def _picture_data_url(sim, picture_png, size_px):
    """The map picture as a data URL. Renders it with land/render.py unless a PNG is given."""
    if picture_png is None:
        picture_png = os.path.join(tempfile.gettempdir(), f"land_map_{sim.seed}_{sim.N}.png")
        sim.world.picture(picture_png, size_px=size_px)
    img = Image.open(picture_png).convert("RGB")
    buf = io.BytesIO()
    img.save(buf, "JPEG", quality=85)
    legend = []
    side = os.path.splitext(picture_png)[0] + ".legend.json"
    if os.path.exists(side):
        import json as _json
        with open(side, encoding="utf-8") as f:
            legend = _json.load(f)["legend"]
    return "data:image/jpeg;base64," + base64.b64encode(buf.getvalue()).decode(), legend


def export(s, snaps, years, out, picture_png=None, size_px=2048, log=None):
    """Write the run `s` (a finished Sim) to `out` as viewer JSON."""
    status = mode_note(getattr(s, "mode", None))
    terrain, land_key = _picture_data_url(s, picture_png, size_px)
    offs, chunks, pos = [], [], 0
    for day, pts, _ in s.frames:
        a = np.array(pts, dtype=np.int16).reshape(-1, 5) if pts else np.zeros((0, 5), np.int16)
        chunks.append(a.tobytes())
        offs.append([pos, len(a)])
        pos += len(a)
    people = base64.b64encode(b"".join(chunks)).decode()
    # herds: per frame, rows of (x, z) in POS_UNIT steps, animal count (capped to fit 16 bits) and kind
    hoffs, hchunks, hpos = [], [], 0
    for _day, rows in getattr(s, "herd_frames", []):
        a = np.zeros((len(rows), 4), np.int16)
        if len(rows):
            a[:, 0] = np.round(rows[:, 0] / POS_UNIT)
            a[:, 1] = np.round(rows[:, 1] / POS_UNIT)
            a[:, 2] = np.minimum(rows[:, 2], 32767)
            a[:, 3] = rows[:, 3]
        hchunks.append(a.tobytes())
        hoffs.append([hpos, len(a)])
        hpos += len(a)
    herds_b64 = base64.b64encode(b"".join(hchunks)).decode()
    H = s.herds
    from herds import GROUPS, KIND
    herd_meta = dict(start=H.start_animals, now=H.totals(), killed=dict(zip(H.sp_info.names, H.killed.tolist())),
                     kind={nm: KIND[GROUPS[g]] for nm, g in zip(H.sp_info.names, H.sp_info.group.tolist())},
                     bins=s.cfg.get("herd_bins", 40))
    bands = [dict(id=b.id, name=b.name, hue=b.hue, parent=b.parent, founded=b.founded,
                  ended=(None if b.alive else max((d for d, bid, k, _ in s.events if bid == b.id), default=None)))
             for b in s.bands]
    land = s.world.land
    data = dict(
        meta=dict(mode=s.mode, autonomy_status=status,
                  world_m=s.N * s.CELL, pos_unit=POS_UNIT, seed=s.seed, years=years, year_days=YEAR,
                  frame_every=s.cfg["frame_every"], tasks=TASKS, knowledge=NAMES, know_order=list(NAMES),
                  deaths=dict(s.deaths), first=dict((k, [v[0], v[1]]) for k, v in s.first_disc.items()),
                  lat=round(float(land.lat_deg), 1), place=getattr(s, "place_note", ""),
                  yearly=log or [], start_day=getattr(s, "start_day", 0), land_key=land_key, herds=herd_meta),
        terrain=terrain, bands=bands,
        frames=[dict(day=day, b=bs) for day, _, bs in s.frames],
        offs=offs, people=people, hoffs=hoffs, herds=herds_b64,
        events=[[d, bid, k, txt] for d, bid, k, txt in s.events],
        snaps={int(k): v for k, v in snaps.items()},
    )
    with open(out, "w", encoding="utf-8") as f:
        json.dump(data, f, separators=(",", ":"))
    return out


def build_html(json_path, html_path):
    """Inject the run JSON into the viewer template: one self-contained HTML file."""
    tpl = open(TEMPLATE, encoding="utf-8").read()
    data = open(json_path, encoding="utf-8").read()
    out = tpl.replace("/*DATA*/null", data.replace("</", "<\\/"))
    with open(html_path, "w", encoding="utf-8") as f:
        f.write(out)
    return html_path
