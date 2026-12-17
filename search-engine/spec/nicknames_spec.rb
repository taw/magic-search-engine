describe "Card nicknames" do
  include_context "db"

  # The name is unique
  it "is:shockland" do
    assert_search_results "is:shockland",
      "Blood Crypt",
      "Breeding Pool",
      "Godless Shrine",
      "Hallowed Fountain",
      "Overgrown Tomb",
      "Sacred Foundry",
      "Steam Vents",
      "Stomping Ground",
      "Temple Garden",
      "Watery Grave"
    assert_search_equal "is:shockland", %[o:"As this land enters, you may pay 2 life. If you don't, it enters tapped."]
  end

  # The name is unique-ish
  # There are also Mirage fetchlands, panoramas, Evolving Wilds
  # but at best they're called "bad fetchlands" or some other adjectived form
  it "is:fetchland" do
    assert_search_results "is:fetchland",
      "Arid Mesa",
      "Marsh Flats",
      "Misty Rainforest",
      "Scalding Tarn",
      "Verdant Catacombs",
      "Bloodstained Mire",
      "Flooded Strand",
      "Polluted Delta",
      "Windswept Heath",
      "Wooded Foothills"
    assert_search_results "is:fetchland",
      *cards_matching{|c|
        c.text =~ %r[\{T\}, Pay 1 life, Sacrifice this land: Search your library for an? \S+ or \S+ card, put it onto the battlefield, then shuffle.] }
  end

  # The name is also used for all lands that produce 2 mana colors
  it "is:dual" do
    assert_search_results "is:dual",
      "Badlands",
      "Bayou",
      "Plateau",
      "Savannah",
      "Scrubland",
      "Taiga",
      "Tropical Island",
      "Tundra",
      "Underground Sea",
      "Volcanic Island"
    assert_search_results "is:dual",
      *cards_matching{|c|
        c.types.include?("land") &&
        !c.types.include?("basic") &&
        c.types.size == 3 &&
        c.text == "" }
  end

  # The name is unique
  it "is:bounceland" do
    assert_search_results "is:bounceland",
      "Azorius Chancery",
      "Boros Garrison",
      "Coral Atoll",
      "Dimir Aqueduct",
      "Dormant Volcano",
      "Everglades",
      "Golgari Rot Farm",
      "Gruul Turf",
      "Guildless Commons",
      "Izzet Boilerworks",
      "Jungle Basin",
      "Karoo",
      "Orzhov Basilica",
      "Rakdos Carnarium",
      "Selesnya Sanctuary",
      "Simic Growth Chamber"
    assert_search_results "is:bounceland",
      *cards_matching{|c|
        c.text =~ %r[This land enters tapped.\nWhen this land enters, return a land you control to its owner's hand.\n\{T\}: Add \{.\}\{.\}] or
        c.text =~ %r[This land enters tapped.\nWhen this land enters, sacrifice it unless you return an? untapped \S+ you control to its owner's hand.\n\{T\}: Add \{.\}\{.\}]
      }
    assert_search_equal "is:bounceland", "is:karoo"
  end

  # The name is unique
  it "is:fastland" do
    assert_search_results "is:fastland",
      "Blackcleave Cliffs",
      "Blooming Marsh",
      "Botanical Sanctum",
      "Concealed Courtyard",
      "Copperline Gorge",
      "Darkslick Shores",
      "Inspiring Vantage",
      "Razorverge Thicket",
      "Seachrome Coast",
      "Spirebluff Canal"
    assert_search_results "is:fastland",
      *cards_matching{|c|
        c.text =~ %r[This land enters tapped unless you control two or fewer other lands.\n\{T\}: Add \{.\} or \{.\}.]
      }
  end

  # Fastlands with the condition the other way round
  it "is:slowland" do
    assert_search_results "is:slowland",
      "Deathcap Glade",
      "Deserted Beach",
      "Dreamroot Cascade",
      "Haunted Ridge",
      "Overgrown Farmland",
      "Rockfall Vale",
      "Shattered Sanctum",
      "Shipwreck Marsh",
      "Stormcarved Coast",
      "Sundown Pass"
    assert_search_results "is:slowland",
      *cards_matching{|c|
        c.text =~ %r[This land enters tapped unless you control two or more other lands.\n\{T\}: Add \{.\} or \{.\}.]
      }
  end

  # The name is unique
  # Some cards are duplicated
  # There are some other lands that give you land when they etb
  # like Radiant Fountain or Glimmerpost
  # but nobody calls them gainlands
  it "is:gainland" do
    assert_search_results "is:gainland",
      "A.I.M. Labs",
      "Akoum Refuge",
      "Andoria",
      "Asgardian Citadel",
      "Avengers Hangar",
      "Bajor",
      "Birnin Zana Plaza",
      "Bloodfell Caves",
      "Blossoming Sands",
      "Cardassia Prime",
      "Dimension X",
      "Dismal Backwater",
      "Earth, Sector 001",
      "Ferenginar",
      "Fisk Tower",
      "Foot Headquarters",
      "Graypelt Refuge",
      "Hell's Kitchen",
      "Illegitimate Business",
      "Jungle Hollow",
      "Jwar Isle Refuge",
      "Kazandu Refuge",
      "Los Diablos Missile Base",
      "Mutant Town",
      "Orion",
      "Pym Technologies",
      "Qo'noS",
      "Risa",
      "Romulus",
      "Rugged Highlands",
      "Scoured Barrens",
      "Sejiri Refuge",
      "Stark Industries",
      "Subterranean Cavern",
      "Swiftwater Cliffs",
      "TCRI Building",
      "Thornwood Falls",
      "Tranquil Cove",
      "Vulcan",
      "Wind-Scarred Crag"
    assert_search_results "is:gainland",
      *cards_matching{|c|
        c.text =~ %r[(This land|#{Regexp.escape c.name}) enters tapped.\nWhen (this land|#{Regexp.escape c.name}) enters, you gain 1 life.\n\{T\}: Add \{.\} or \{.\}.]}
  end

  # The name is unique
  it "is:checkland" do
    assert_search_results "is:checkland",
      "Clifftop Retreat",
      "Dragonskull Summit",
      "Drowned Catacomb",
      "Glacial Fortress",
      "Hinterland Harbor",
      "Isolated Chapel",
      "Rootbound Crag",
      "Sulfur Falls",
      "Sunpetal Grove",
      "Woodland Cemetery"
    assert_search_results "is:checkland",
      *cards_matching{|c|
        c.text =~ %r[This land enters tapped unless you control an? \S+ or an? \S+.\n\{T\}: Add \{.\} or \{.\}.]}
  end

  # This is a bit dubious
  # It could mean 10 Shadowmoor/Eventide filter lands
  # or those plus 5 Odyssey filter lands
  # or those plus a few unique lands (scryfall includes Crystal Quarry)
  it "is:filterland" do
    assert_search_results "is:filterland",
      "Cascade Bluffs",
      "Cascading Cataracts",
      "Crystal Quarry",
      "Darkwater Catacombs",
      "Desolate Mire",
      "Ferrous Lake",
      "Fetid Heath",
      "Fire-Lit Thicket",
      "Flooded Grove",
      "Graven Cairns",
      "Mossfire Valley",
      "Mystic Gate",
      "Overflowing Basin",
      "Rugged Prairie",
      "Shadowblood Ridge",
      "Skycloud Expanse",
      "Sungrass Prairie",
      "Sunken Ruins",
      "Sunscorched Divide",
      "Twilight Mire",
      "Viridescent Bog",
      "Wooded Bastion"
    assert_search_results "is:filterland",
      *cards_matching{|c|
        c.types.include?("land") && (
          c.text =~ %r[\{\S+\}, \{T\}: Add \{.\}\{.\}(,| |\.)] or
          c.text.include?("{5}, {T}: Add")
        )
      }
  end

  # The name is unique
  it "is:manland" do
    assert_search_results "is:manland",
      "Blinkmoth Nexus",
      "Cactus Preserve",
      "Cave of the Frost Dragon",
      "Cavernous Maw",
      "Celestial Colonnade",
      "Creeping Tar Pit",
      "Den of the Bugbear",
      "Domesticated Watercourse",
      "Dread Statuary",
      "Faceless Haven",
      "Faerie Conclave",
      "Forbidding Watchtower",
      "Frostwalk Bastion",
      "Ghitu Encampment",
      "Great Hall of the Biblioplex",
      "Hall of Echoes",
      "Hall of Storm Giants",
      "Hissing Quagmire",
      "Hive of the Eye Tyrant",
      "Hostile Desert",
      "Inkmoth Nexus",
      "Lair of the Hydra",
      "Lavaclaw Reaches",
      "Lumbering Falls",
      "Mishra's Factory",
      "Mishra's Foundry",
      "Mobilized District",
      "Mutavault",
      "Nantuko Monastery",
      "Needle Spires",
      "Raging Ravine",
      "Restless Anchorage",
      "Restless Bivouac",
      "Restless Cottage",
      "Restless Fortress",
      "Restless Prairie",
      "Restless Reef",
      "Restless Ridgeline",
      "Restless Spire",
      "Restless Vents",
      "Restless Vinestalk",
      "Rising Chicane",
      "Shambling Vent",
      "Shore Leave Planet",
      "Soulstone Sanctuary",
      "Southport Keep",
      "Spawning Pool",
      "Stalking Stones",
      "Stirring Wildwood",
      "Svogthos, the Restless Tomb",
      "The Goblin Sparring Grounds",
      "The Magical City, New",
      "Treetop Village",
      "Urza's Hot Dog Stand",
      "Wandering Fumarole"
    assert_search_equal "is:manland", "t:land o:becomes o:creature -(Tyrite Sanctum) -(Sorrow's Path) -(Mech Hangar) -(_____) -(Skycoach Waypoint) -(Hexhaven Dueling Arena)"
    assert_search_equal "is:manland", "is:creatureland"
  end

  # There are other lands with scry (New Benalia, Soldevi Excavations),
  # but this name is used only for these
  it "is:scryland" do
    assert_search_results "is:scryland",
      "Temple of Abandon",
      "Temple of Deceit",
      "Temple of Enlightenment",
      "Temple of Epiphany",
      "Temple of Malady",
      "Temple of Malice",
      "Temple of Mystery",
      "Temple of Plenty",
      "Temple of Silence",
      "Temple of Triumph"
    assert_search_equal "is:scryland",
      '(o:"~ enters tapped." or o:"This land enters tapped") (o:"When ~ enters, scry 1." or o:"When this land enters, scry 1")  o:"} or {"'
  end

  # The name is unique
  it "is:battleland" do
    assert_search_results "is:battleland",
      "Canopy Vista",
      "Cinder Glade",
      "Eclipsed Steppe",
      "Prairie Stream",
      "Radiant Summit",
      "Scorched Geyser",
      "Smoldering Marsh",
      "Sodden Verdure",
      "Sunken Hollow",
      "Vernal Fen"
      assert_search_equal "is:battleland",
      'o:"This land enters tapped unless you control two or more basic lands."'
    assert_search_equal "is:battleland", "is:tangoland"
  end

  # There are other Gates (only one as of GRN), Guildgate specifically refers to the original double-cycle
  it "is:guildgate" do
    assert_search_results "is:guildgate",
      "Azorius Guildgate",
      "Dimir Guildgate",
      "Rakdos Guildgate",
      "Gruul Guildgate",
      "Selesnya Guildgate",
      "Orzhov Guildgate",
      "Izzet Guildgate",
      "Golgari Guildgate",
      "Boros Guildgate",
      "Simic Guildgate"
    assert_search_equal "is:guildgate",
      "t:Gate ci=2"
  end

  it "is:painland" do
    assert_search_results "is:painland",
      "Adarkar Wastes",
      "Battlefield Forge",
      "Brushland",
      "Caves of Koilos",
      "Karplusan Forest",
      "Llanowar Wastes",
      "Shivan Reef",
      "Sulfurous Springs",
      "Underground River",
      "Yavimaya Coast"
    assert_search_equal "is:painland",
      't:land -o:tapped o:/\{T\}: Add \{.\} or \{.\}. (.*?) deals 1 damage to you./'
  end

  it "is:triland" do
    assert_search_results "is:triland",
      "Arcane Sanctum",
      "Crumbling Necropolis",
      "Frontier Bivouac",
      "Jungle Shrine",
      "Mystic Monastery",
      "Nomad Outpost",
      "Opulent Palace",
      "Sandsteppe Citadel",
      "Savage Lands",
      "Seaside Citadel"
    assert_search_equal "is:triland",
      't:land o:/\{T\}: Add \{.\}, \{.\}, or \{.\}/ -o:sacrifice o:tapped -o:cycling -(The Magical City, New) -(Urban Retreat) -o:graveyard'
  end

  it "is:triome" do
    assert_search_results "is:triome",
      "Indatha Triome",
      "Jetmir's Garden",
      "Ketria Triome",
      "Raffine's Tower",
      "Raugrin Triome",
      "Savai Triome",
      "Spara's Headquarters",
      "Xander's Lounge",
      "Zagoth Triome",
      "Ziatora's Proving Ground"
    assert_search_equal "is:triome",
      't:land o:tapped o:"cycling {3}" -(Night Market)'
    assert_search_equal "is:tricycleland", "is:triome"
  end

  # Both faces are lands, which no other modal double-faced card does
  it "is:pathway" do
    assert_search_results "is:pathway",
      "Barkchannel Pathway",
      "Tidechannel Pathway",
      "Blightstep Pathway",
      "Searstep Pathway",
      "Branchloft Pathway",
      "Boulderloft Pathway",
      "Brightclimb Pathway",
      "Grimclimb Pathway",
      "Clearwater Pathway",
      "Murkwater Pathway",
      "Cragcrown Pathway",
      "Timbercrown Pathway",
      "Darkbore Pathway",
      "Slitherbore Pathway",
      "Hengegate Pathway",
      "Mistgate Pathway",
      "Needleverge Pathway",
      "Pillarverge Pathway",
      "Riverglide Pathway",
      "Lavaglide Pathway"
    assert_search_equal "is:pathway", "layout:modaldfc t:land other:t:land"
  end

  it "is:canopyland" do
    assert_search_results "is:canopyland",
      "Fiery Islet",
      "Horizon Canopy",
      "Nurturing Peatland",
      "Silent Clearing",
      "Sunbaked Canyon",
      "Waterlogged Grove"
    assert_search_equal "is:canopyland",
      't:land o:"pay 1 life" o:"{1}, {T}, Sacrifice this land: Draw a card." o:/\{T\}, Pay 1 life: Add \{.\} or \{.\}/'
    assert_search_equal "is:canland", "is:canopyland"
  end

  # 5 from Battlebond, 5 from Commander Legends, so they're named after either set or the crowd
  it "is:bondland" do
    assert_search_results "is:bondland",
      "Bountiful Promenade",
      "Luxury Suite",
      "Morphic Pool",
      "Rejuvenating Springs",
      "Sea of Clouds",
      "Spectator Seating",
      "Spire Garden",
      "Training Center",
      "Undergrowth Stadium",
      "Vault of Champions"
    assert_search_equal "is:bondland",
      't:land o:"This land enters tapped unless you have two or more opponents." o:/\{T\}: Add \{.\} or \{.\}/'
    assert_search_equal "is:battlebondland", "is:bondland"
    assert_search_equal "is:bbdland", "is:bondland"
    assert_search_equal "is:crowdland", "is:bondland"
  end

  it "is:shadowland" do
    assert_search_results "is:shadowland",
      "Choked Estuary",
      "Foreboding Ruins",
      "Fortified Village",
      "Frostboil Snarl",
      "Furycalm Snarl",
      "Game Trail",
      "Necroblossom Snarl",
      "Port Town",
      "Shineshadow Snarl",
      "Vineglimmer Snarl"
    assert_search_equal "is:shadowland",
      %q[t:land o:/As this land enters, you may reveal an? \S+ or \S+/ o:"If you don't, this land enters tapped"]
    # Scryfall's is:snarl returns the Innistrad shadowlands as well, so it's the same cycle
    assert_search_equal "is:snarl", "is:shadowland"
  end

  # Only the Karlov Manor cycle, other lands which surveil do it for a price
  it "is:surveilland" do
    assert_search_results "is:surveilland",
      "Commercial District",
      "Elegant Parlor",
      "Hedge Maze",
      "Lush Portico",
      "Meticulous Archive",
      "Raucous Theater",
      "Shadowy Backstreet",
      "Thundering Falls",
      "Undercity Sewers",
      "Underground Mortuary"
    assert_search_equal "is:surveilland",
      %[t:land o:"This land enters tapped." o:"When this land enters, surveil 1."]
  end

  # Other lands gated on controlling a land type only ever name one, not a pair
  # Krosan Verge and Sandstorm Verge are named Verge but aren't part of the cycle
  it "is:vergeland" do
    assert_search_results "is:vergeland",
      "Blazemire Verge",
      "Bleachbone Verge",
      "Floodfarm Verge",
      "Gloomlake Verge",
      "Hushwood Verge",
      "Riverpyre Verge",
      "Sunbillow Verge",
      "Thornspire Verge",
      "Wastewood Verge",
      "Willowrush Verge"
    assert_search_equal "is:vergeland",
      %q[t:land o:/Activate only if you control an? \w+ or an? \w+\./]
  end

  # A curated list, not a functional cycle - Vintage Masters is the only set that printed
  # exactly these nine and nothing else at its "special" rarity
  it "is:power9" do
    assert_search_results "is:power9",
      "Ancestral Recall",
      "Black Lotus",
      "Mox Emerald",
      "Mox Jet",
      "Mox Pearl",
      "Mox Ruby",
      "Mox Sapphire",
      "Time Walk",
      "Timetwister"
    assert_search_equal_cards "is:power9", "e:vma r:special"
    assert_search_equal "is:p9", "is:power9"
  end

  # This is quite questionable
  it "is:storageland" do
    assert_search_results "is:storageland",
      "Calciform Pools",
      "Crucible of the Spirit Dragon",
      "Dreadship Reef",
      "Fountain of Cho",
      "Fungal Reaches",
      "Mage-Ring Network",
      "Mercadian Bazaar",
      "Molten Slagheap",
      "Rushwood Grove",
      "Saltcrusted Steppe",
      "Saprazzan Cove",
      "Subterranean Hangar"
    assert_search_equal "is:storageland",
      't:land o:"Remove" o:"storage counters from" -o:"you may"'
  end

  # 2/2 for 2 mana, and there's no type check, so a few Vehicles and a Spacecraft qualify
  it "is:bear" do
    assert_search_equal "is:bear", "pow=2 tou=2 mv=2"
    assert_search_include "is:bear",
      "Balduvian Bears",
      "Grizzly Bears",
      "Runeclaw Bear"
    assert_search_results "is:bear -t:creature",
      "High-Speed Hoverbike",
      "Oberth-Class Starship",
      "Shadowed Caravel",
      "Soul Shredder",
      "Wurmwall Sweeper"
    assert_search_exclude "is:bear",
      "Ambush Viper",
      "Sengir Vampire",
      "Tarmogoyf"
  end

  # The ability, not the frame effect - the 3 funny cards which have it never got the companion frame
  # The Companion of the Wilds spells its keyword "Old Companion —"
  it "is:companion" do
    assert_search_results "is:companion",
      "Gyruda, Doom of Depths",
      "Jegantha, the Wellspring",
      "Kaheera, the Orphanguard",
      "Keruga, the Macrosage",
      "Lurrus of the Dream-Den",
      "Lutri, Pauper Otter",
      "Lutri, the Spellchaser",
      "Obosh, the Preypiercer",
      "The Companion of the Wilds",
      "The Mystery Booster",
      "Treizeci, Sun of Serra",
      "Umori, the Collector",
      "Yorion, Sky Nomad",
      "Zirda, the Dawnwaker"
    assert_search_equal "is:companion", %[o:"Companion —"]
    # frame:companion is the per-printing frame effect, so it misses the 3 funny cards
    # (and the Ikoria cards' own Multiverse Legends etc. printings)
    assert_search_exclude "frame:companion",
      "Lutri, Pauper Otter",
      "The Companion of the Wilds",
      "Treizeci, Sun of Serra"
  end

  # A card that lists a lot of keywords in a single list, in an order that's different from the canonical keyword order
  # This definition is more strict than some people use the term “keyword soup”, but it is useful for figuring out relative order of keywords by filtering these cards out
  it "is:keywordsoup" do
    assert_search_results "is:keywordsoup",
      "Akroma, Vision of Ixidor",
      "Animus of Predation",
      "Bleeding Effect",
      "Cairn Wanderer",
      "Concerted Effort",
      "Crystalline Giant",
      "D00-DL, Caricaturist",
      "Death-Mask Duplicant",
      "Eater of Virtue",
      "Greater Morphling",
      "Indominus Rex, Alpha",
      "Kathril, Aspect Warper",
      "Majestic Myriarch",
      "Mutable Pupa",
      "Odric, Blood-Cursed",
      "Odric, Lunarch Marshal",
      "Priest of Possibility",
      "Rayami, First of the Fallen",
      "Selective Adaptation",
      "Soulflayer",
      "Sproutwatch Dryad",
      "Super-Adaptoid",
      "Thunderous Orator",
      "Urborg Scavengers",
      "Wretched Bonemass"
    assert_search_results "is:keywordsoup",
      *cards_matching{|c|
        c.name != "Urza, Academy Headmaster" and
        ["deathtouch", "defender", "double strike", "enchant", "equip", "first strike", "flash", "flying", "haste", "hexproof", "indestructible", "intimidate", "landwalk", "lifelink", "protection", "reach", "shroud", "trample", "vigilance"].count {
          |keyword| c.text.downcase.include? keyword
        } > 6
      }
  end

  it "is:ante" do
    assert_search_results "is:ante",
      "Amulet of Quoz",
      "Bronze Tablet",
      "Contract from Below",
      "Darkpact",
      "Demonic Attorney",
      "Jeweled Bird",
      "Rebirth",
      "Tempest Efreet",
      "Timmerian Fiends"

    assert_search_equal "is:ante", 'o:/\bante\b/'
  end

  it "is:racist" do
    assert_search_results "is:racist",
      "Cleanse",
      "Crusade",
      "Imprison",
      "Invoke Prejudice",
      "Jihad",
      "Pradesh Gypsies",
      "Stone-Throwing Devils"
  end

  # Both faces of Nightmare Moon are listed, as we treat card faces separately
  it "is:mylittlepony" do
    assert_search_results "is:mylittlepony",
      "Applejack",
      "Discord, Lord of Disharmony",
      "Fluttershy",
      "Nightmare Moon",
      "Pinkie Pie",
      "Princess Luna",
      "Princess Twilight Sparkle",
      "Rainbow Dash",
      "Rarity"
    assert_search_equal "is:mlp", "is:mylittlepony"
  end

  it "is:masterpiece" do
    assert_search_equal "is:masterpiece", "st:masterpiece"
  end

  it "is:cycleland" do
    assert_search_results "is:cycleland",
      "Canyon Slough",
      "Coastal Peak",
      "Festering Thicket",
      "Fetid Pools",
      "Glittering Massif",
      "Irrigated Farmland",
      "Rain-Slicked Copse",
      "Scattered Groves",
      "Sheltered Thicket",
      "Umbral Expanse"

    assert_search_equal "is:cycleland", 't:land o:"cycling {2}" (t:plains or t:island or t:swamp or t:mountain or t:forest)'
    assert_search_equal "is:cycleland", "is:bicycleland"
    assert_search_equal "is:cycleland", "is:bikeland"
  end

  it "is:attraction" do
    assert_search_results "is:attraction",
      # https://magic.wizards.com/en/news/announcements/may-13-2024-banned-and-restricted-announcement
      "Coming Attraction",
      "Complaints Clerk",
      "Deadbeat Attendant",
      "Dee Kay, Finder of the Lost",
      "Discourtesy Clerk",
      "Draconian Gate-Bot",
      "\"Lifetime\" Pass Holder",
      "Line Cutter",
      "Monitor Monitor",
      "Myra the Magnificent",
      "Petting Zookeeper",
      "Quick Fixer",
      "Rad Rascal",
      "Ride Guide",
      "Seasoned Buttoneer",
      "Soul Swindler",
      "Spinnerette, Arachnobat",
      "Squirrel Squatters",
      "Step Right Up",
      "The Most Dangerous Gamer",
      # t:attraction
      "Balloon Stand",
      "Bounce Chamber",
      "Bumper Cars",
      "Centrifuge",
      "Clown Extruder",
      "Concession Stand",
      "Costume Shop",
      "Cover the Spot",
      "Dart Throw",
      "Drop Tower",
      "Ferris Wheel",
      "Foam Weapons Kiosk",
      "Fortune Teller",
      "Gallery of Legends",
      "Gift Shop",
      "Guess Your Fate",
      "Hall of Mirrors",
      "Haunted House",
      "Information Booth",
      "Kiddie Coaster",
      "Log Flume",
      "Memory Test",
      "Merry-Go-Round",
      "Pick-a-Beeble",
      "Push Your Luck",
      "Roller Coaster",
      "Scavenger Hunt (a)",
      "Scavenger Hunt (b)",
      "Scavenger Hunt (c)",
      "Scavenger Hunt (d)",
      "Scavenger Hunt (e)",
      "Scavenger Hunt (f)",
      "Spinny Ride",
      "Squirrel Stack",
      "Storybook Ride",
      "Swinging Ship",
      "The Superlatorium (a)",
      "The Superlatorium (b)",
      "The Superlatorium (c)",
      "The Superlatorium (d)",
      "The Superlatorium (e)",
      "The Superlatorium (f)",
      "Trash Bin",
      "Trivia Contest (a)",
      "Trivia Contest (b)",
      "Trivia Contest (c)",
      "Trivia Contest (d)",
      "Trivia Contest (e)",
      "Trivia Contest (f)",
      "Tunnel of Love",
      # on both stickers list and attraction list
      "Command Performance",
      # acorn
      "Goblin Blastronauts"

    assert_search_equal "is:attraction", 't:attraction or o:"open an attraction" or o:"open two attractions" or o:"visit your attractions"'
  end

  it "is:stickers" do
    assert_search_results "is:stickers",
      # https://magic.wizards.com/en/news/announcements/may-13-2024-banned-and-restricted-announcement
      "Aerialephant",
      "Ambassador Blorpityblorpboop",
      "Baaallerina",
      "_____ Balls of Fire",
      "Bioluminary",
      "_____ Bird Gets the Worm",
      "Carnival Carnivore",
      "Chicken Troupe",
      "Clandestine Chameleon",
      "Command Performance",
      "Done for the Day",
      "Fight the _____ Fight",
      "Finishing Move",
      "Glitterflitter",
      "_____ Goblin",
      '"Name Sticker" Goblin', # not explicitly, it's just MTGO variant
      "Last Voyage of the _____",
      "Lineprancers",
      "Make a _____ Splash",
      "Minotaur de Force",
      "_____-o-saurus",
      "Park Bleater",
      "Pin Collection",
      "Prize Wall",
      "Proficient Pyrodancer",
      "Robo-Piñata",
      "_____ _____ Rocketship",
      "Roxi, Publicist to the Stars",
      "Scampire",
      "Stiltstrider",
      "Sword-Swallowing Seraph",
      "Ticketomaton",
      "_____ _____ _____ Trespasser",
      "Tusk and Whiskers",
      "Wicker Picker",
      "Wizards of the _____",
      "Wolf in _____ Clothing",
      # t:stickers
      "Ancestral Hot Dog Minotaur",
      "Carnival Elephant Meteor",
      "Contortionist Otter Storm",
      "Cool Fluffy Loxodon",
      "Cursed Firebreathing Yogurt",
      "Deep-Fried Plague Myr",
      "Demonic Tourist Laser",
      "Eldrazi Guacamole Tightrope",
      "Elemental Time Flamingo",
      "Eternal Acrobat Toast",
      "Familiar Beeble Mascot",
      "Geek Lotus Warrior",
      "Giant Mana Cake",
      "Goblin Coward Parade",
      "Happy Dead Squirrel",
      "Jetpack Death Seltzer",
      "Misunderstood Trapeze Elf",
      "Mystic Doom Sandwich",
      "Narrow-Minded Baloney Fireworks",
      "Night Brushwagg Ringmaster",
      "Notorious Sliver War",
      "Phyrexian Midway Bamboozle",
      "Playable Delusionary Hydra",
      "Primal Elder Kitty",
      "Sassy Gremlin Blood",
      "Slimy Burrito Illusion",
      "Snazzy Aether Homunculus",
      "Space Fungus Snickerdoodle",
      "Spooky Clown Mox",
      "Squid Fire Knight",
      "Squishy Sphinx Ninja",
      "Sticky Kavu Daredevil",
      "Trained Blessed Mind",
      "Trendy Circus Pirate",
      "Unassuming Gelatinous Serpent",
      "Unglued Pea-Brained Dinosaur",
      "Unhinged Beast Hunt",
      "Unique Charmed Pants",
      "Unsanctioned Ancient Juggler",
      "Unstable Robot Dragon",
      "Urza's Dark Cannonball",
      "Vampire Champion Fury",
      "Weird Angel Flame",
      "Werewolf Lightning Mage",
      "Wild Ogre Bupkis",
      "Wrinkly Monkey Shenanigans",
      "Yawgmoth Merfolk Soul",
      "Zombie Cheese Magician",
      # also attraction
      "Costume Shop",
      # acorn and also attraction
      "Cover the Spot",
      "Gift Shop",
      "Scavenger Hunt (a)",
      "Scavenger Hunt (b)",
      "Scavenger Hunt (c)",
      "Scavenger Hunt (d)",
      "Scavenger Hunt (e)",
      "Scavenger Hunt (f)",
      "Trivia Contest (a)",
      "Trivia Contest (b)",
      "Trivia Contest (c)",
      "Trivia Contest (d)",
      "Trivia Contest (e)",
      "Trivia Contest (f)",
      # acorn
      "Angelic Harold",
      "Animate Object",
      "Art Appreciation",
      "Astroquarium",
      "Focused Funambulist",
      "Juggletron",
      "Knight in _____ Armor",
      # SLD
      "Sticker sheet"

    # remove a few false positives due to "whenever you put ..."
    assert_search_equal "is:stickers", '(t:stickers or o:"put a sticker" or o:"put a name sticker" or o:"put an ability sticker" or o:"put a power and toughness sticker" or o:"put up to two name stickers" or o:"sticker kicker" or o:"put an art sticker" or o:"distribute up to two art stickers" or (Name Sticker Goblin)) -(Unlawful Entry) -(A Good Day to Pie)'
  end

  it "is:pregame" do
    assert_search_results "is:pregame",
      # you may reveal this card from your opening hand, then get a delayed pregame effect
      "Chancellor of the Annex",
      "Chancellor of the Dross",
      "Chancellor of the Forge",
      "Chancellor of the Mulligan",
      "Chancellor of the Spires",
      "Chancellor of the Tangle",
      "Devourer of Destiny",
      "Providence",
      "Sphinx of Foresight",
      # if this card is in your opening hand, you may begin the game with it on the battlefield
      "Gemstone Caverns",
      "Leyline Axe",
      "Leyline of Abundance",
      "Leyline of Anticipation",
      "Leyline of Combustion",
      "Leyline of Hope",
      "Leyline of Lifeforce",
      "Leyline of Lightning",
      "Leyline of Mutation",
      "Leyline of Punishment",
      "Leyline of Resonance",
      "Leyline of Sanctity",
      "Leyline of Singularity",
      "Leyline of the Guildpact",
      "Leyline of the Meek",
      "Leyline of the Void",
      "Leyline of Transformation",
      "Leyline of Vitality",
      "Quicksilver, Brash Blur",
      "Welcome to Australia",
      # if this card is in your opening hand, you may do something else with it
      "Impatient Iguana",
      "Time Sidewalk",
      # any time you could mulligan and this card is in your hand
      "No-Regrets Egret",
      "Serum Powder"

    # Emissary's Ploy is never actually in your hand (it's a conspiracy in the command zone)
    # Rift doesn't depend on already being in your opening hand - it lets you put itself there
    assert_search_equal "is:pregame",
      %{(o:"opening hand" or o:"any time you could mulligan") -(Emissary's Ploy) -(Rift)}
  end
end
