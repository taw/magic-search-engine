BanList.for_format("commander") do
  format_start(
    nil,
    "Advantageous Proclamation" => "banned",
    "Amulet of Quoz" => "banned",
    "Backup Plan" => "banned",
    "Brago's Favor" => "banned",
    "Bronze Tablet" => "banned",
    "Chaos Orb" => "banned",
    "Contract from Below" => "banned",
    "Darkpact" => "banned",
    "Demonic Attorney" => "banned",
    # Banned in Type I until 1999-10-01, mirrored here the same way Channel, Mind Twist,
    # Shahrazad and Time Vault are.
    "Divine Intervention" => "banned",
    "Double Stroke" => "banned",
    "Falling Star" => "banned",
    "Immediate Action" => "banned",
    "Iterative Analysis" => "banned",
    "Jeweled Bird" => "banned",
    "Muzzio's Preparations" => "banned",
    "Power Play" => "banned",
    "Rebirth" => "banned",
    "Secret Summoning" => "banned",
    "Secrets of Paradise" => "banned",
    "Sentinel Dispatch" => "banned",
    "Shahrazad" => "banned",
    "Tempest Efreet" => "banned",
    "Time Vault" => "banned",
    "Timmerian Fiends" => "banned",
    "Unexpected Potential" => "banned",
    "Worldknit" => "banned",
  )

  change(
    "1996-02-01",
    nil,
    "Channel" => "banned",
    "Mind Twist" => "banned",
  )

  change(
    "1996-04-01",
    "https://web.archive.org/web/19960510142729/http://www.wizards.com/DCI/ban_rest_letter.html",
    "Time Vault" => "legal",
  )

  change(
    "1999-10-01",
    "https://web.archive.org/web/20000305053359/http://www.wizards.com/DCI/announce.asp?dci19990901b",
    "Divine Intervention" => "legal",
    "Shahrazad" => "legal",
  )

  change(
    "2000-10-01",
    nil,
    "Channel" => "legal",
    "Mind Twist" => "legal",
  )

  change(
    "2002-10-02",
    nil,
    "Test of Endurance" => "banned",
  )

  change(
    "2003-05-02",
    nil,
    "Burning Wish" => "banned",
    "Cunning Wish" => "banned",
    "Death Wish" => "banned",
    "Enlightened Tutor" => "banned",
    "Living Wish" => "banned",
  )

  change(
    "2004-10-02",
    nil,
    "Burning Wish" => "legal",
    "Cunning Wish" => "legal",
    "Death Wish" => "legal",
    "Enlightened Tutor" => "legal",
    "Living Wish" => "legal",
  )

  change(
    "2005-04-02",
    nil,
    "Ancestral Recall" => "banned",
    "Balance" => "banned",
    "Biorhythm" => "banned",
    "Black Lotus" => "banned",
    "Library of Alexandria" => "banned",
    "Mox Emerald" => "banned",
    "Mox Jet" => "banned",
    "Mox Pearl" => "banned",
    "Mox Ruby" => "banned",
    "Mox Sapphire" => "banned",
    "Panoptic Mirror" => "banned",
    "Sway of the Stars" => "banned",
    "Time Walk" => "banned",
    "Upheaval" => "banned",
    "Worldgorger Dragon" => "banned",
  )

  change(
    "2005-12-02",
    nil,
    "Crucible of Worlds" => "banned",
    "Shahrazad" => "banned",
  )

  change(
    # Niv-Mizzet was only printed on 2006-02-03
    "2006-02-03",
    nil,
    "Heartless Hidetsugu" => "banned_as_commander",
    "Niv-Mizzet, the Firemind" => "banned_as_commander",
  )

  change(
    "2006-05-02",
    nil,
    "Yawgmoth's Bargain" => "banned",
  )

  change(
    "2006-11-02",
    nil,
    "Heartless Hidetsugu" => "legal",
    "Niv-Mizzet, the Firemind" => "legal",
  )

  # nothing before this point on the forum, would take more digging

  change(
    "2007-03-08",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=81", # posted 2007-03-08, "go into effect immediately"
    "Coalition Victory" => "banned",
    "Rofellos, Llanowar Emissary" => "banned_as_commander",
  )

  # When was it banned ?
  # change(
  #   "2007-11-26",
  #   "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=226",
  #   "Beacon of Immortaility" => "legal",
  # )

  change(
    "2008-03-01",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=320", # posted 2008-02-29, effective "as of tomorrow"
    "Kokusho, the Evening Star" => "banned",
    "Recurring Nightmare" => "banned",
  )

  change(
    "2008-06-04",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=517", # posted 2008-06-04, "getting the axe immediately."
    "Limited Resources" => "banned",
  )

  change(
    "2008-09-20",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=794", # posted 2008-09-01
    "Grindstone" => "banned",
    "Karakas" => "banned",
    "Lion's Eye Diamond" => "banned",
    "Protean Hulk" => "banned",
    "Riftsweeper" => "banned",
    "Test of Endurance" => "legal",
  )

  change(
    "2008-12-21",
    # posted 2008-12-21, effective 2008-12-01
    # yeah, sounds like it moves back in time
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=1165",
    "Time Vault" => "banned",
  )

  change(
    "2009-03-20",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=1499", # posted 2009-03-20, effective immediately
    "Metalworker" => "banned",
    "Tinker" => "banned",
    "Crucible of Worlds" => "legal",
    "Rofellos, Llanowar Emissary" => "legal",
  )

  change(
    "2009-06-20",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=2074", # posted 2009-06-18, effective 2009-06-20
    "Fastbond" => "banned",
    "Gifts Ungiven" => "banned",
    "Braids, Cabal Minion" => "banned_as_commander",
  )

  change(
    "2009-09-20",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=2768", # posted 2009-09-10, effective 2009-09-20
    "Riftsweeper" => "legal",
  )

  change(
    "2009-12-20",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=3231", # posted 2009-12-03, effective 2009-12-20
    "Painter's Servant" => "banned",
    "Grindstone" => "legal",
  )

  change(
    "2010-06-20",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=4124", # posted 2010-06-18, effective 2010-06-20
    "Channel" => "banned",
    "Staff of Domination" => "banned",
    "Tolarian Academy" => "banned",
    "Rofellos, Llanowar Emissary" => "banned_as_commander",
  )

  change(
    "2010-12-20",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=5200", # posted 2010-12-14, effective 2010-12-20
    "Emrakul, the Aeons Torn" => "banned",
  )

  change(
    "2011-06-17",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=9564", # posted 2011-Jun-14, effective 2011-06-17
    "Worldgorger Dragon" => "legal",
  )

  change(
    "2011-10-01",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=10749", # posted 2011-09-19
    "Lion's Eye Diamond" => "legal",
    "Erayo's Essence" => "banned_as_commander",
    "Erayo, Soratami Ascendant" => "banned_as_commander",
  )

  change(
    "2012-06-29",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=12073", # posted 2012-06-19
    "Griselbrand" => "banned",
    "Sundering Titan" => "banned",
  )

  change(
    "2012-10-01",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=12253", # posted 2012-09-18
    "Primeval Titan" => "banned",
    "Worldfire" => "banned",
    "Kokusho, the Evening Star" => "banned_as_commander",
  )

  change(
    "2013-04-02",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=15735", # posted 2013-04-21
    "Trade Secrets" => "banned",
    "Staff of Domination" => "legal",
  )

  change(
    "2014-02-07",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=16697", # Posted: 2014-02-02
    "Sylvan Primordial" => "banned",
  )

  change(
    "2014-09-26",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=17210", # posted 2014-09-12
    "Braids, Cabal Minion" => "banned",
    "Erayo's Essence" => "banned",
    "Erayo, Soratami Ascendant" => "banned",
    "Rofellos, Llanowar Emissary" => "banned",
    "Kokusho, the Evening Star" => "legal",
    "Metalworker" => "legal",
  )

  change(
    "2016-01-22",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=18057", # posted 2016-01-18
    "Prophet of Kruphix" => "banned",
  )

  change(
    "2017-04-24",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=18588", # posted 2017-04-24
    "Leovold, Emissary of Trest" => "banned",
    "Protean Hulk" => "legal",
  )

  change(
    "2019-07-08",
    "http://mtgcommander.net/Forum/viewtopic.php?f=1&t=19171", # posted 2019-07-08
    "Paradox Engine" => "banned",
    "Iona, Shield of Emeria" => "banned",
    "Painter's Servant" => "legal",
  )

  change(
    # Announcement was on 2020-04-20, but Lutri was only released on 2020-04-24
    "2020-04-24",
    "https://mtgcommander.net/index.php/2020/04/20/april-2020-rules-update/",
    "Lutri, the Spellchaser" => "prebanned",
    "Flash" => "banned",
  )

  # Not sure if it counts as "official" ban
  change(
    "2020-06-10",
    "https://mtgcommander.net/index.php/2020/06/14/rc-statement-on-wizards-removal-of-inappropriate-cards/",
    "Cleanse" => "banned",
    "Crusade" => "banned",
    "Imprison" => "banned",
    "Invoke Prejudice" => "banned",
    "Jihad" => "banned",
    "Pradesh Gypsies" => "banned",
    "Stone-Throwing Devils" => "banned",
  )

  change(
    "2021-07-12",
    "https://mtgcommander.net/index.php/2021/07/12/july-2021-update/",
    "Hullbreacher" => "banned",
  )

  change(
    "2021-09-13",
    "https://mtgcommander.net/index.php/2021/09/13/september-2021-quarterly-update/",
    "Worldfire" => "legal",
    "Golos, Tireless Pilgrim" => "banned",
  )

  change(
    "2024-09-23",
    "https://magic.wizards.com/en/news/announcements/commander-banned-and-restricted-announcement-september-23-2024",
    "Dockside Extortionist" => "banned",
    "Jeweled Lotus" => "banned",
    "Mana Crypt" => "banned",
    "Nadu, Winged Wisdom" => "banned",
  )

  change(
    "2025-04-22",
    "https://magic.wizards.com/en/news/announcements/commander-bans-and-restrictions-april-22-2025",
    "Gifts Ungiven" => "legal",
    "Sway of the Stars" => "legal",
    "Braids, Cabal Minion" => "legal",
    "Coalition Victory" => "legal",
    "Panoptic Mirror" => "legal",
  )

  change(
    "2026-02-09",
    "https://magic.wizards.com/en/news/announcements/commander-banned-and-restricted-february-9-2026",
    "Biorhythm" => "legal",
    "Lutri, the Spellchaser" => "banned_as_companion",
  )

  change(
    "2026-12-14",
    "https://magic.wizards.com/en/news/announcements/commander-banned-and-restricted-december-14-2026",
    "Griselbrand" => "legal",
    "Sylvan Primordial" => "legal",
  )
end
