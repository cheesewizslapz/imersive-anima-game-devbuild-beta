# Idea: void glass, and a material library for random variety (Oct 12, 2026)

**From Tyler (11:56 am):** "a texture like a glass black, almost portal, dimension look... the glass pillars you look into and get sucked in... you see a galaxy inside. Would be cool for trees." Then: "it's just a texture, so I'll decide where to generate it; it will be random. I would like more random flora and fauna everywhere, and mobs; it'll be fun to have different materials. When the skills come in and the loot from mobs is implemented, there's lots to do, but one step at a time."

**Reference (feeling only):** the pylons in the TV series *Land of the Lost* are mirror-polished outside with a boundless black void inside, bigger than the outside, with crystals that open doorways ([Land of the Lost wiki: Pylons](https://landofthelost.fandom.com/wiki/Pylons?oldid=6573)). Nothing is copied: only the black-glass-with-a-galaxy-inside feeling.

**Status:** test approved (Tyler picked "test shader first"). A helper builds `void_glass` as a reusable material with a test scene and pictures; nothing is placed in the world. Placement is Tyler's call later, and random.

**How it works (plain English):** glossy black glass with a glowing edge; inside, layers of stars and a drifting nebula drawn at different depths, so it looks far deeper than the object (parallax); as you walk close, the galaxy zooms in and swirls (the "pull"). It is one shader, cheap on the graphics card, and works on any mesh.

**Next step (not started): a material library.** A small set of reusable materials (void glass first; later ideas: crystal, obsidian, glowing moss, molten rock, ice) that flora, creatures and monsters can roll at random when they spawn, by biome and rarity. Later it can tie into skills and monster loot (a void-glass monster drops void shards). Lock-in to plan for: keep materials as data (a list with rarity and biome), so new ones are added without code.

*Neutrality and leak check: no other-project words; no keys, addresses or secrets.*
