"""Band palettes and shared band materials for the art track (levels 1-40 = material bands 1-4).
PROVISIONAL look choices (logged in the journal and OPEN-QUESTIONS): canon names the materials and the
timber forms; colours other than the Veyrite teal-grey seam study (pilot) are this track's proposals.
"""
import art_lib as A

TIMBER = {
    1: dict(name="Thaelun", bark=(0.76, 0.72, 0.62), node=(0.5, 0.48, 0.41), heart=(0.98, 0.9, 0.72), leaf=(0.8, 1.0, 0.65)),
    2: dict(name="Oruvai", bark=(0.62, 0.7, 0.44), node=(0.4, 0.47, 0.28), heart=(0.93, 0.9, 0.68), leaf=(0.6, 0.95, 0.7)),
    3: dict(name="Kharven", bark=(0.36, 0.29, 0.25), node=(0.22, 0.18, 0.16), heart=(0.6, 0.3, 0.2), leaf=(0.45, 0.75, 0.4)),
    4: dict(name="Lysari", bark=(0.8, 0.84, 0.9), node=(0.58, 0.66, 0.74), heart=(0.95, 0.94, 0.9), leaf=(0.7, 1.0, 1.0)),
}
METAL = {
    1: dict(name="Veyrite", metal=(0.42, 0.55, 0.55), rock=(0.62, 0.6, 0.57), glow=(0.1, 0.55, 0.5)),
    2: dict(name="Neralith", metal=(0.66, 0.64, 0.74), rock=(0.76, 0.74, 0.7), glow=(0.5, 0.45, 0.85)),
    3: dict(name="Kharzite", metal=(0.62, 0.3, 0.24), rock=(0.55, 0.45, 0.42), glow=(0.95, 0.4, 0.15)),
    4: dict(name="Osvyrite", metal=(0.34, 0.45, 0.8), rock=(0.5, 0.53, 0.62), glow=(0.3, 0.6, 1.0)),
}
# Crafted generics: Teral / Orushan / Kharvel / Lysovar (canon prefixes per band)
CRAFT = {
    1: dict(name="Teral", cloth=(0.86, 0.76, 0.58), accent=(0.35, 0.62, 0.55), leather=(0.62, 0.42, 0.26)),
    2: dict(name="Orushan", cloth=(0.62, 0.72, 0.55), accent=(0.75, 0.6, 0.3), leather=(0.45, 0.4, 0.3)),
    3: dict(name="Kharvel", cloth=(0.66, 0.3, 0.24), accent=(0.85, 0.55, 0.25), leather=(0.3, 0.2, 0.17)),
    4: dict(name="Lysovar", cloth=(0.52, 0.62, 0.82), accent=(0.75, 0.85, 1.0), leather=(0.35, 0.37, 0.48)),
}
STONE = {1: (0.7, 0.67, 0.62), 2: (0.82, 0.76, 0.64), 3: (0.6, 0.42, 0.36), 4: (0.52, 0.58, 0.68)}
CLAY = {1: (0.72, 0.4, 0.26), 2: (0.7, 0.62, 0.48), 3: (0.6, 0.32, 0.25), 4: (0.66, 0.66, 0.72)}
GEM = {1: dict(name="Aerul", col=(1.0, 0.5, 0.12), glow=(0.35, 0.12, 0.0)),
       2: dict(name="Senovar", col=(0.2, 0.7, 0.3), glow=(0.03, 0.2, 0.05)),
       3: dict(name="Vyrash", col=(0.95, 0.18, 0.08), glow=(0.4, 0.05, 0.0)),
       4: dict(name="Ilyss", col=(0.7, 0.78, 1.0), glow=(0.25, 0.2, 0.45))}
HERB = {1: (0.72, 1.0, 0.58), 2: (0.6, 0.9, 1.0), 3: (1.0, 0.72, 0.5), 4: (0.85, 0.66, 1.0)}
FISH = {1: dict(body=(0.55, 0.75, 0.95), belly=(0.92, 0.95, 1.0), fin=(0.3, 0.8, 0.85)),
        2: dict(body=(0.6, 0.78, 0.4), belly=(1.0, 0.92, 0.6), fin=(0.95, 0.75, 0.25)),
        3: dict(body=(0.9, 0.38, 0.25), belly=(1.0, 0.85, 0.6), fin=(1.0, 0.55, 0.2)),
        4: dict(body=(0.62, 0.55, 0.9), belly=(0.95, 0.9, 1.0), fin=(0.75, 0.95, 1.0))}
HIDE = {1: (0.78, 0.6, 0.42), 2: (0.55, 0.6, 0.5), 3: (0.42, 0.3, 0.24), 4: (0.82, 0.84, 0.9)}
ELEMENT = {"TIDE": (0.25, 0.6, 1.0), "CINDER": (1.0, 0.45, 0.12), "ROOT": (0.35, 0.95, 0.35), "STORM": (0.7, 0.45, 1.0)}

def m_bark(b, node=False):
    t = TIMBER[b]
    return A.mat(f"M_Bark_{t['name']}{'_Node' if node else ''}", "T_BarkLight_D", t["node"] if node else t["bark"], 0.85, normal="T_BarkLight_N", nstrength=0.7)
def m_end(b):
    t = TIMBER[b]; return A.mat(f"M_EndGrain_{t['name']}", "T_EndGrain_D", t["heart"], 0.8)
def m_grain(b):
    t = TIMBER[b]; return A.mat(f"M_WoodGrain_{t['name']}", "T_WoodGrain_D", t["heart"], 0.7, normal="T_WoodGrain_N", nstrength=0.4)
def m_leafb(b):
    t = TIMBER[b]; return A.mat(f"M_Leaf_{t['name']}", "T_Leaf2_Color", t["leaf"], 0.55, double=True)
def m_rock(b):
    mm = METAL[b]; return A.mat(f"M_OreRock_{mm['name']}", "T_Ore_D", mm["rock"], 0.9, normal="T_Ore_N", nstrength=0.8)
def m_metal(b):
    mm = METAL[b]; return A.mat(f"M_Metal_{mm['name']}", "T_Metal_D", mm["metal"], 0.42, metal=0.4, normal="T_Metal_N", nstrength=0.5)
def m_seam(b):
    mm = METAL[b]; br = tuple(min(1.0, c * 1.45) for c in mm["metal"])
    return A.mat(f"M_OreSeam_{mm['name']}", "T_Metal_D", br, 0.3, metal=0.5, emit=mm["glow"], emit_strength=1.2)
def m_stone(b):
    return A.mat(f"M_Stone_B{b}", "T_Stone_D", STONE[b], 0.88, normal="T_Stone_N", nstrength=0.7)
def m_clay(b, fired=False):
    c = CLAY[b] if not fired else tuple(x * 0.9 for x in CLAY[b])
    return A.mat(f"M_{'Ceramic' if fired else 'Clay'}_B{b}", "T_Ceramic_D", c, 0.75 if fired else 0.95, normal="T_Ceramic_N")
def m_cloth(b):
    c = CRAFT[b]; return A.mat(f"M_Cloth_{c['name']}", "T_Cloth_D", c["cloth"], 0.95, normal="T_Cloth_N", nstrength=0.5)
def m_accent(b):
    c = CRAFT[b]; return A.mat(f"M_ClothAccent_{c['name']}", "T_Cloth_D", c["accent"], 0.9, normal="T_Cloth_N", nstrength=0.5)
def m_leather(b):
    c = CRAFT[b]; return A.mat(f"M_Leather_{c['name']}", "T_Leather_D", c["leather"], 0.7, normal="T_Leather_N", nstrength=0.6)
def m_hide(b):
    return A.mat(f"M_Fur_B{b}", "T_Fur_D", HIDE[b], 0.95, normal="T_Fur_N", nstrength=0.8)
def m_gem(b, glow=0.6):
    g = GEM[b]; return A.mat(f"M_Gem_{g['name']}", "T_Crystal_D", g["col"], 0.1, metal=0.3, emit=g["glow"], emit_strength=glow)
def m_glass(tint=(0.75, 0.9, 1.0), name="M_Glass"):
    return A.mat(name, None, tint, 0.08, alpha=0.45)
def m_liquid(col, name, glow=0.4):
    return A.mat(name, None, col, 0.1, emit=tuple(c * 0.5 for c in col), emit_strength=glow)
def m_herb(b):
    return A.mat(f"M_Herb_B{b}", "T_Leaf2_Color", HERB[b], 0.55, double=True)
def m_organic(col, name):
    return A.mat(name, "T_Organic_D", col, 0.6)
def m_flat(col, name, rough=0.6, metal=0.0, emit=0.0):
    return A.mat(name, None, col, rough, metal=metal, emit=tuple(c for c in col) if emit else (0, 0, 0), emit_strength=emit)
