local _, ns = ...

-- Items the game gives no flag for, listed by hand for the default categories. One item per line: id, then its name.
-- To add one, put a line in the right list, add it to CHANGELOG.md and raise the patch version in Songbook.toc.
ns.Lists = {
    -- Camp: the Hearthstone, and camp pieces (from EllesmereUI Bags' camp list).
    camp = {
        6948,   -- Hearthstone
        279956, -- Mana Well
        279970, -- Fermenter
        279990, -- Alchemy Laboratory
        279944, -- Sharpening Wheel
        279988, -- Anvil
        279955, -- Master Forge
        279976, -- Enchanted Lute
        279985, -- Arcane Salvager
        279987, -- Arcane Forge
        279950, -- Reagent Bot
        279949, -- Repair Bot
        279989, -- Anarchist's Workbench
        279962, -- Incense Candle
        279964, -- Greenhouse
        279947, -- Seed Hybridizer
        279978, -- Camp Tent
        279941, -- Tanning Rack
        279945, -- Sewing Machine
        279960, -- Lodestone
        279948, -- Rock Garden
        279952, -- Molten Foundry
        279979, -- Camp Chair
        279969, -- Field Guide
        279938, -- Trapper's Workbench
        279973, -- Faction Banner
        279943, -- Spinning Wheel
        279959, -- Loom
        279981, -- Basic Campfire Kit
        279961, -- Journeyman Campfire Kit
        279957, -- Cookie's Feast
        279974, -- Expert Campfire Kit
        279982, -- Iron Oven
        279968, -- First Aid Kit
        279940, -- Toxin Study
        279951, -- Plague Doctor's Laboratory
        279967, -- Fish Bowl
        279965, -- Fishing Rack
        279966, -- Fishing Hut
    },

    -- Tackle: fishing gear that is not a pole (poles are found by their weapon type). From The Fishing Log.
    tackle = {
        259846, -- Wide-Brimmed Fishing Hat
        19972,  -- Lucky Fishing Hat
        19969,  -- Nat Pagle's Extreme Anglin' Boots
        19979,  -- Hook of the Master Angler
        19971,  -- High Test Eternium Fishing Line
        276272, -- Master Angler's Fishing Hat
    },

    -- Lures: the game files them under ordinary consumable types. From The Fishing Log (Forever tooltip scan).
    lures = {
        6529,   -- Shiny Bauble
        6530,   -- Nightcrawlers
        6532,   -- Bright Baubles
        6533,   -- Aquadynamic Fish Attractor
        6811,   -- Aquadynamic Fish Lens
        7307,   -- Flesh Eating Worm
        268880, -- "Secret" Bait
        291005, -- Camper's Lure
        286732, -- Shiny Silver Coin
    },

    -- Tools: profession tools that are not filed as profession gear.
    tools = {
        2901, -- Mining Pick
        7005, -- Skinning Knife
        5956, -- Blacksmith Hammer
        6219, -- Arclight Spanner
        4471, -- Flint and Tinder
        6218, -- Runed Copper Rod
        6339, -- Runed Silver Rod
        11130, -- Runed Golden Rod
        11145, -- Runed Truesilver Rod
        16207, -- Runed Arcanite Rod
    },

    -- Imbues: oils and stones for weapons. The game files some of them as plain "Other" consumables.
    imbues = {
        20744, -- Minor Wizard Oil
        20746, -- Lesser Wizard Oil
        20750, -- Wizard Oil
        20749, -- Brilliant Wizard Oil
        23123, -- Blessed Wizard Oil
        20745, -- Minor Mana Oil
        20747, -- Lesser Mana Oil
        20748, -- Brilliant Mana Oil
        3824,  -- Shadow Oil
        3829,  -- Frost Oil
        2862,  -- Rough Sharpening Stone
        2863,  -- Coarse Sharpening Stone
        2871,  -- Heavy Sharpening Stone
        7964,  -- Solid Sharpening Stone
        12404, -- Dense Sharpening Stone
        18262, -- Elemental Sharpening Stone
        3239,  -- Rough Weightstone
        3240,  -- Coarse Weightstone
        3241,  -- Heavy Weightstone
        7965,  -- Solid Weightstone
        12643, -- Dense Weightstone
    },

    -- Food: food and drink the game files as plain "Other" consumables.
    food = {
        21241, -- Winter Veil Eggnog
    },

    -- Completed: items with nothing left to do but hand them in, that the game files as something else.
    completed = {
    },

    -- Books: the 40 library books, handed in to Garion Wendell (Stormwind) or Owen Thadd (Undercity).
    books = {
        203754, -- Archmage Antonidas: The Unabridged Autobiography
        203755, -- Archmage Theocritus' Research Journal
        207972, -- The Lessons of Ta'zo
        208185, -- The Apothecary's Metaphysical Primer
        208800, -- Baxtan: On Destructive Magics
        208860, -- Rumi of Gnomeregan: The Collected Works
        209843, -- Nar'thalas Almanac, Vol. 74
        209844, -- The Dalaran Digest, Vol. 23
        209845, -- Bewitchments and Glamours
        209846, -- Secrets of the Dreamers
        209847, -- Arcanic Systems Manual
        209848, -- Goaz Scrolls
        209849, -- Crimes Against Anatomy
        209850, -- Runes of the Sorcerer-Kings
        209851, -- Fury of the Land
        210177, -- Ataeric: On Arcane Curiosities
        213165, -- Basilisks: Should Petrification be Feared?
        215683, -- Geomancy: The Stone-Cold Truth
        215815, -- Defensive Magics 101
        215816, -- A Web of Lies: Debunking Myths and Legends
        215817, -- Demons and You
        215820, -- Mummies: A Guide to the Unsavory Undead
        215822, -- RwlRwlRwlRwl!
        215824, -- A Luddite's Guide to Caring for Your Demonic Pet
        220345, -- Sanguine Sorcery
        220346, -- Legends of the Tidesages
        220347, -- The Liminal and the Arcane
        220348, -- Everyday Etiquette
        220349, -- Stonewrought Design
        220350, -- Venomous Journeys
        220352, -- A Mind of Metal
        220353, -- Conjurer's Codex
        228132, -- Undead Potatoes
        228133, -- Magma or Lava?
        228134, -- Northern Kalimdor - A Comprehensive Guide
        228135, -- A Study of the Light
        228136, -- Ka-Boom!
        228138, -- The Knight and the Lady
        228140, -- Scourge: Undead Menace or Misunderstood?
        228141, -- Necromancy 101
    },

    -- Work Orders: Sealed writs, opened into a Craftsman's Writ. The Craftsman's Writs themselves are added below.
    work_orders = {
        22568,  -- Sealed Craftsman's Writ
        248206, -- Sealed Craftsman's Writ
        262887, -- Sealed Apprentice's Writ
        262888, -- Sealed Journeyman's Writ
        262889, -- Sealed Expert's Writ
        262890, -- Sealed Artisan's Writ
    },

    -- Reputation: items handed in for reputation.
    -- Quest steps the game files as Miscellaneous, with no quest flag on the item or its bag slot.
    quest_chain = {
        282337, -- Befouled Water Globe (Dawn Waker secret weapon chain)
        271745, -- Bloody Map
        281040, -- Prepared Incense
    },

    -- Holiday items the game files under another Miscellaneous subclass (Other, Junk) rather than Holiday.
    seasonal = {
        21171, -- Filled Festive Mug (Winter Veil)
        21314, -- Metzen's Letters and Notes (Winter Veil)
        21328, -- Wand of Holiday Cheer (Winter Veil)
    },

    reputation = {
        254432, -- Carved Centaur Totem (Gelkis and Magram Clan Centaur)
        263439, -- Deadwood Tribal Beads (Barkskin Burrow)
        226404, -- Tarnished Undermine Real
        258771, -- Al'Aketh Cultist's Ear
    },
}

-- The 150 Craftsman's Writs (one per recipe, e.g. Craftsman's Writ: Fine Leather Pants) have ids 264011 to 264160
-- with no gaps, so a loop beats 150 lines.
for id = 264011, 264160 do table.insert(ns.Lists.work_orders, id) end
