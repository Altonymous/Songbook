local _, ns = ...

-- Items the game gives no flag for, listed by hand for the default categories. One item per line: id, then its name.
-- To add one, put a line in the right list, add it to CHANGELOG.md and raise the patch version in Categorizor.toc.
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
        215817, -- Demons and You (Undercity)
        215683, -- Geomancy: The Stone-Cold Truth (Undercity)
    },

    -- Reputation: items handed in for reputation.
    reputation = {
        254432, -- Carved Centaur Totem (Gelkis and Magram Clan Centaur)
        263439, -- Deadwood Tribal Beads (Barkskin Burrow)
        226404, -- Tarnished Undermine Real
        258771, -- Al'Aketh Cultist's Ear
    },
}
