"""The discovery catalog: everything that CAN be learned in this world.

Nobody starts knowing any of it. Each entry is a latent possibility that a
person can stumble onto when three things line up:
  1. they already know the prerequisites,
  2. the materials exist around their camp,
  3. they feel the pressure the discovery answers (cold, hunger, thirst, sickness...).

The physics of each thing is baked into its effect numbers (a hut keeps you
warmer, a net catches more fish) instead of being simulated live.
Effects are read by the engine through `has(person_or_band, key)` checks.

To grow the catalog, add rows here: the engine only needs prereqs, materials,
pressure tag and a base chance. Effects for new rows go in sim.py.
"""

# key: (name, prereqs, materials, pressure, base_chance_per_day, what it does)
CATALOG = {
    "fire":        ("Making fire", (), ("wood",), "cold", 0.004,
                    "Warmth +10 C, cooking makes food go 10% further, needed to boil water and dry meat"),
    "stone_tools": ("Knapped stone tools", (), ("stone",), "hunger", 0.002,
                    "All gathering and cutting work +20%"),
    "spear":       ("Fire-hardened spear", ("fire", "stone_tools"), ("wood",), "hunger", 0.003,
                    "Hunting success x1.4, safer fights"),
    "cordage":     ("Twisted plant cord", (), ("forage",), "hunger", 0.002,
                    "Needed for nets, snares and sewing"),
    "snares":      ("Snares and traps", ("cordage",), (), "winter_hunger", 0.003,
                    "Hunting works in winter at 70% instead of 40%"),
    "fish_net":    ("Nets and hooks", ("cordage",), ("water",), "hunger", 0.003,
                    "Fishing x1.6"),
    "drying":      ("Drying and smoking meat", ("fire",), (), "winter_hunger", 0.003,
                    "Turns fresh meat and fish into stores that keep for months"),
    "pemmican":    ("Pemmican (dried meat pounded with fat and berries)", ("drying",), ("game", "forage"), "winter_hunger", 0.002,
                    "Preserved food rots 4x slower and goes 25% further"),
    "sewing":      ("Bone needle and hide clothing", ("stone_tools", "cordage"), ("game",), "cold", 0.003,
                    "Clothing gives +10 C protection"),
    "shelter":     ("Pole-and-hide huts", ("stone_tools",), ("wood",), "cold", 0.003,
                    "A hut gives +8 C protection and cuts sickness from damp and crowding"),
    "pottery":     ("Fired clay pots", ("fire",), ("clay",), "thirst", 0.002,
                    "Store water, collect rain, boil water clean"),
    "storage_pit": ("Lined storage pits", ("stone_tools",), (), "spoil", 0.002,
                    "Stored food rots half as fast, safe from pests"),
    "well":        ("Dug and lined well", ("stone_tools", "pottery"), ("well_ground",), "thirst", 0.0015,
                    "Clean water at camp where groundwater is shallow"),
    "herbs":       ("Healing herbs", (), ("forage",), "sickness", 0.003,
                    "A healer cuts sickness death by 40%"),
    "boat":        ("Dugout canoe", ("stone_tools", "fire"), ("wood", "water"), "hunger", 0.0012,
                    "Fishing x1.3 more and faster travel along water"),
    "planting":    ("Planting seeds", ("storage_pit",), ("fertile",), "hunger", 0.0008,
                    "Fields near camp give storable food; needs the band to stay put"),
    "latrine":     ("Latrines away from water", (), (), "outbreak", 0.004,
                    "Cuts crowding sickness by 60%"),
    "isolation":   ("Keep the sick apart", (), (), "outbreak", 0.03,
                    "Quarantine: sickness spreads 75% less"),
    "evacuation":  ("Send the young and old away during plague", ("isolation",), (), "outbreak", 0.02,
                    "Children and elders wait out an outbreak at a clean camp"),
}

NAMES = {k: v[0] for k, v in CATALOG.items()}

# Chance per person per day of thinking (before curiosity and pressure).
# Tuned so basics come in the first year or two, keeping food and shelter take a
# few years, pottery and pits a decade or so, and wells, boats and farming decades.
RATE = {"fire": 1.2e-4, "stone_tools": 8e-5, "spear": 1e-5, "cordage": 4e-5, "snares": 6e-6,
        "fish_net": 6e-6, "drying": 6e-6, "pemmican": 3e-6, "sewing": 2e-5, "shelter": 3e-5,
        "pottery": 6e-6, "storage_pit": 3e-6, "well": 1.5e-6, "herbs": 6e-6, "boat": 2e-6,
        "planting": 2.5e-6, "latrine": 2e-5, "isolation": 3e-4, "evacuation": 2e-4}
