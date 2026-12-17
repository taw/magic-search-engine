class QueryTokenizer
  # The game was only ever released for the Sega Dreamcast, so people call it either way
  GAME_ALIASES = {
    "sega" => "dreamcast",
  }.freeze

  # Nicknames for conditions we already have, keyed by the name as typed
  IS_ALIASES = {
    "battlebondland" => "bondland",
    "bbdland" => "bondland",
    "bicycleland" => "cycleland",
    "bikeland" => "cycleland",
    "canland" => "canopyland",
    "creatureland" => "manland",
    "crowdland" => "bondland",
    "full" => "fullart",
    "karoo" => "bounceland",
    "mlp" => "mylittlepony",
    "p9" => "power9",
    "snarl" => "shadowland",
    "story" => "spotlight",
    "tangoland" => "battleland",
    "tricycleland" => "triome",
    "trikeland" => "triome",
  }.freeze

  LAYOUT_ALIASES = {
    "mdfc" => "modaldfc",
    "modal-dfc" => "modaldfc",
    "tdfc" => "transform",
    # mtgjson v3 vs v4+ differences
    "phenomenon" => "planar",
    "plane" => "planar",
  }.freeze

  # No promo type contains punctuation, so we scan the whole word and match it against
  # this list. Accept aliases for compatibility with other search engines.
  PROMO_TYPE_QUERY = /(is|not|promo)\s*[:=]\s*([\p{L}\p{Digit}_]+|\*)/i
  PROMO_TYPE = /\A(?:alchemy|arenaleague|beginnerbox|boosterfun|boxtopper|brawldeck|bringafriend|bundle|buyabox|chocobotrackfoil|commanderparty|commanderpromo|concept|confettifoil|convention|cosmicfoil|datestamped|dazzlefoil|dossier|doubleexposure|doublerainbow|draculaseries|draftweekend|dragonscalefoil|duels|embossed|emeraldblue|emeraldcyan|emeraldgreen|emeraldpurple|emeraldred|emeraldwhite|emeraldyellow|event|facetfoil|ff[ivx]*|firstplacefoil|fnm|fracturefoil|galaxyfoil|gameday|giftbox|gilded|gleaminggold|glossy|godzillaseries|halofoil|headliner|imagine|instore|intropack|invisibleink|japanshowcase|jpwalker|judgegift|league|magnified|manafoil|mediainsert|metal|moonlitland|neonink|neonink\S+|oilslick|openhouse|planeswalkerstamped|playerrewards|playpromo|playtest|portrait|poster|premiereshop|prerelease|promopack|rainbowfoil|raisedfoil|ravnicacity|rebalanced|release|resale|reversibleback|reversiblefront|ripplefoil|schinesealtart|scroll|serialized|setextension|setpromo|silverfoil|silverscroll|singularityfoil|sldbonus|sourcematerial|stamped|standardshowdown|startercollection|starterdeck|stepandcompleat|storechampionship|surgefoil|textured|themepack|thick|tourney|ub|universesbeyond|upsidedown|upsidedownback|vault|wizardsplaynetwork)\z/i

  # These aren't color sets, they're color count queries, so they don't belong in Color::Names.
  # They also fix their own comparison operator - "at most multicolor" isn't a thing.
  SPECIAL_COLORS = {
    "colorless" => ["=", "0"],
    "multicolor" => [">=", "2"],
    "multicolored" => [">=", "2"],
  }.freeze

  def tokenize(str)
    # Undo Unicode substitutions phones and such make
    str = str.tr('“”', '""')

    tokens = []
    @warnings = []
    s = StringScanner.new(str)
    until s.eos?
      if s.scan(/[\s,]+/i)
        # pass
      elsif s.scan(/and\b/i)
        # and is default, skip it
      elsif s.scan(/or\b/i)
        tokens << [:or]
      elsif s.scan(%r[(R&D\b|\bDungeons\s*&|&\s*Dragons\b|\bMinsc\s*&|&\s*Boo\b)]i)
        # special cases with & in name, not split cards
        tokens << [:test, ConditionWord.new(s[1])]
      elsif s.scan(%r[[\/&]+]i)
        tokens << [:slash_slash]
      elsif s.scan(/-/i)
        tokens << [:not]
      elsif s.scan(/\(/i)
        tokens << [:open]
      elsif s.scan(/\)/i)
        tokens << [:close]
      elsif s.scan(%r[
        (a|art|artist|cn|flavor|fo|ft|fulloracle|n|name|number|o|oracle|rulings|t|type)
        \s*[:=]\s*
        /(
          (?:[^\\/]|\\.)*
        )/
        ]xi)
        begin
          cond = {
            "a" => ConditionArtistRegexp,
            "art" => ConditionArtistRegexp,
            "artist" => ConditionArtistRegexp,
            "flavor" => ConditionFlavorRegexp,
            "ft" => ConditionFlavorRegexp,
            "fo" => ConditionFullOracleRegexp,
            "fulloracle" => ConditionFullOracleRegexp,
            "n" => ConditionNameRegexp,
            "name" => ConditionNameRegexp,
            "cn" => ConditionNumberRegexp,
            "number" => ConditionNumberRegexp,
            "o" => ConditionOracleRegexp,
            "oracle" => ConditionOracleRegexp,
            "rulings" => ConditionRulingsRegexp,
            "t" => ConditionTypeRegexp,
            "type" => ConditionTypeRegexp,
          }[s[1].downcase] or raise "Internal Error: #{s[0]}"
          # Expand shortcuts
          # \+ and \k in gsub right side has special meaning
          rx = s[2]
          rx = rx.gsub('\spt', '(?:X|\d+)\/(?:X|\d+)')
          rx = rx.gsub('\spp', '(?:\\\\+(?:X|\d+)\/\\\\+(?:X|\d+))')
          rx = rx.gsub('\smm', '(?:-(?:X|\d+)\/-(?:X|\d+))')
          rx = rx.gsub('\smp', '(?:\{(?:[WUBRG]\/P|H)\})')
          rx = rx.gsub('\smh', '(?:\{(?:[WUBRGC2])\/(?:[WUBRGC])(?:\/P)?\})')
          # {P} is paw print, not a mana symbol - unlike scryfall we don't match it
          rx = rx.gsub('\smr', '(?:(?<smr>\{(?!P\})[WUBRGCXSPH0-9½∞\/]+\})\\\\k<smr>+)')
          rx = rx.gsub('\sm', '(?:\{(?!P\})[WUBRGCXSPH0-9½∞\/]+\})')
          rx = rx.gsub('\sc', '(?:\{[WUBRGP\/\d]*[WUBRG][WUBRGP\/\d]*\})')
          rx = rx.gsub('\ss', '(?:\{[^\}]+\})')

          rx = Regexp.new(rx, Regexp::IGNORECASE | Regexp::MULTILINE)
          tokens << [:test, cond.new(rx, s[2])]
        rescue RegexpError => e
          cond = {
            "a" => ConditionArtist,
            "art" => ConditionArtist,
            "artist" => ConditionArtist,
            "flavor" => ConditionFlavor,
            "ft" => ConditionFlavor,
            "fo" => ConditionFullOracle,
            "fulloracle" => ConditionFullOracle,
            "n" => ConditionWord,
            "name" => ConditionWord,
            "cn" => ConditionNumber,
            "number" => ConditionNumber,
            "o" => ConditionOracle,
            "oracle" => ConditionOracle,
            "rulings" => ConditionRulings,
            "t" => ConditionTypes,
            "type" => ConditionTypes,
          }[s[1].downcase] or raise "Internal Error: #{s[0]}"
          @warnings << "bad regular expression in #{s[0]} - #{e.message}"
          tokens << [:test, cond.new(s[2])]
        end
      elsif s.scan(/(?:cn|number)\s*[:=]\s*(?:"(.*?[\,\-].*?)"|([\p{L}\p{Digit}\,\-]*[\,\-][\p{L}\p{Digit}\,\-]*))/)
        ranges = s[1] || s[2]
        tokens << [:test, ConditionNumberRange.new(ranges)]
      elsif s.scan(%r[
        (cs|ct|de|foreign|fr|it|jp|kr|pt|ru|sp|tw|zhs|zht)
        \s*[:=]\s*
        /(
          (?:[^\\/]|\\.)*
        )/
        ]xi)
        begin
          # Foreign names are stored with their accents stripped, so the pattern
          # has to lose them too. Case is IGNORECASE's job - downcasing the
          # pattern also turned \A into \a, \P{...} into \p{...}, and every
          # other uppercase escape into a different one.
          rxstr = s[2].unicode_normalize(:nfd).gsub(/\p{Mn}/, "")
          rx = Regexp.new(rxstr, Regexp::IGNORECASE)
          tokens << [:test, ConditionForeignRegexp.new(s[1], rx, s[2])]
        rescue RegexpError => e
          @warnings << "bad regular expression in #{s[0]} - #{e.message}"
          tokens << [:test, ConditionForeign.new(s[1], s[2])]
        end
      elsif s.scan(/(?:t|type)\s*:\s*(?:"(.*?)"|([’'\-\u2212\p{L}\p{Digit}_\*]+))/i)
        tokens << [:test, ConditionTypes.new(s[1] || s[2])]
      elsif s.scan(/(?:t|type)\s*(>=|>|<=|<|=|≥|≤|:)\s*(?:"(.*?)"|([’'\-\u2212\p{L}\p{Digit}_\*]+))/i)
        op = s[1]
        op = ">=" if op == "≥"
        op = "<=" if op == "≤"
        tokens << [:test, ConditionTypeExpr.new(op, s[2] || s[3])]
      elsif s.scan(/(?:flavor|ft)\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_]+))/i)
        tokens << [:test, ConditionFlavor.new(s[1] || s[2])]
      elsif s.scan(/(?:fn)\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_]+|\*))/i)
        tokens << [:test, ConditionFlavorName.new(s[1] || s[2])]
      elsif s.scan(/(?:o|oracle)\s*[:=]\s*(?:"(.*?)"|([^\s\)]+))/i)
        tokens << [:test, ConditionOracle.new(s[1] || s[2])]
      elsif s.scan(/(?:fo|fulloracle)\s*[:=]\s*(?:"(.*?)"|([^\s\)]+))/i)
        tokens << [:test, ConditionFullOracle.new(s[1] || s[2])]
      elsif s.scan(/(?:keyword|kw)\s*[:=]\s*(?:"(.*?)"|([^\s\)]+))/i)
        tokens << [:test, ConditionKeyword.new(s[1] || s[2])]
      elsif s.scan(/(?:a|art|artist)\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_]+))/i)
        tokens << [:test, ConditionArtist.new(s[1] || s[2])]
      elsif s.scan(/(?:rulings)\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_]+))/i)
        tokens << [:test, ConditionRulings.new(s[1] || s[2])]
      # pt:* is "has a Portuguese name", which beats "power plus toughness is *" (use powtou:* for that)
      elsif s.scan(/(cs|ct|de|foreign|fr|it|jp|kr|pt|ru|sp|tw|zhs|zht)\s*[:=]\s*(?:\*|"\*")(?=$|[\s&\/()])/i)
        tokens << [:test, ConditionForeign.new(s[1], "*")]
      # Before the plain prints=N below, which would otherwise match the number and
      # leave the ":" and the subquery behind. The comparison operator has to be
      # spelled out - "prints:2:(...)" would be unreadable - and the ":" before the
      # subquery is what keeps "prints>=2 (r:c)" parsing the way it always did.
      elsif s.scan(/prints\s*(>=|>|<=|<|=|≥|≤)\s*(\d+)\s*:\s*/i)
        op = {"≥" => ">=", "≤" => "<="}[s[1]] || s[1]
        tokens << [:prints_count, op, s[2].to_i]
      # Before the foreign name search, as pt: is both "power plus toughness" and Portuguese.
      # Values here are numbers and such, so pt:goblin is still a Portuguese name search.
      elsif s.scan(/(cmc|decklimit|defen[cs]e|hand|life|loy|loyalty|manavalue|mv|paperprints|papersets|pow|power|powtou|prints|pt|sets|tou|toughness|year)\s*(>=|>|<=|<|=|≥|≤|:)\s*(any\b|cmc\b|decklimit\b|defen[cs]e\b|even\b|hand\b|life\b|loy\b|loyalty\b|manavalue\b|mv\b|odd\b|pow\b|power\b|powtou\b|pt\b|tou\b|toughness\b|year\b|[²\d\.\-\*\+½x∞\?]+|"[²\d\.\-\*\+½x∞\?]+")/i)
        aliases = {"cmc" => "mv", "loyalty" => "loy", "manavalue" => "mv", "power" => "pow", "powtou" => "pt", "toughness" => "tou"}
        a = s[1].downcase
        a = aliases[a] || a
        op = s[2]
        op = "=" if op == ":"
        op = ">=" if op == "≥"
        op = "<=" if op == "≤"
        b = s[3].downcase
        b = b[1..-2] if b =~ /\A"(.*)"\z/
        b = aliases[b] || b
        tokens << [:test, ConditionExpr.new(a, op, b)]
      elsif s.scan(/(cs|ct|de|foreign|fr|it|jp|kr|pt|ru|sp|tw|zhs|zht)\s*[:=]\s*(?:"(.*?)"|([^\s\)]+))/i)
        tokens << [:test, ConditionForeign.new(s[1], s[2] || s[3])]
      elsif s.scan(/any\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_]+))/i)
        tokens << [:test, ConditionAny.new(s[1] || s[2])]
      elsif s.scan(/(banned|legal|restricted)\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_\-\*]+))/i)
        klass = Kernel.const_get("Condition#{s[1].capitalize}")
        tokens << [:test, klass.new(s[2] || s[3])]
      elsif s.scan(/(?:f|format)\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_\-\*]+))/i)
        tokens << [:test, ConditionFormat.new(s[1] || s[2])]
      elsif s.scan(/(?:n|name)\s*(>=|>|<=|<|=|≥|≤|:)\s*(?:"(.*?)"|([\p{L}\p{Digit}_\-]+))/i)
        op = s[1]
        op = "=" if op == ":"
        op = ">=" if op == "≥"
        op = "<=" if op == "≤"
        tokens << [:test, ConditionNameComparison.new(op, s[2] || s[3])]
      elsif s.scan(/(?:e|edition|s|set)\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_]+))/i)
        sets = [s[1] || s[2]]
        sets << (s[1] || s[2]) while s.scan(/,(?:"(.*?)"|([\p{L}\p{Digit}_]+))/i)
        tokens << [:test, ConditionEdition.new(*sets)]
      elsif s.scan(/subset\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_]+))/i)
        sets = [s[1] || s[2]]
        sets << (s[1] || s[2]) while s.scan(/,(?:"(.*?)"|([\p{L}\p{Digit}_]+))/i)
        tokens << [:test, ConditionSubset.new(*sets)]
      elsif s.scan(/(?:cn|number)\s*(>=|>|<=|<|=|≥|≤|:)\s*(?:"(.*?)"|([\p{L}\p{Digit}_]+|\*))/i)
        op = s[1]
        op = ">=" if op == "≥"
        op = "<=" if op == "≤"
        tokens << [:test, ConditionNumber.new(s[2] || s[3], op)]
      elsif s.scan(/(?:w|watermark|wm)\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_]+|\*))/i)
        tokens << [:test, ConditionWatermark.new(s[1] || s[2])]
      elsif s.scan(/(?:sig|signature)\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_]+|\*))/i)
        tokens << [:test, ConditionSignature.new(s[1] || s[2])]
      elsif s.scan(/(?:lore)\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_]+|\*))/i)
        tokens << [:test, ConditionLore.new(s[1] || s[2])]
      elsif s.scan(/deck\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_\-]+|\*))/i)
        tokens << [:test, ConditionDeck.new(s[1] || s[2])]
      elsif s.scan(/(?:b|block)\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_]+))/i)
        blocks = [s[1] || s[2]]
        blocks << (s[1] || s[2]) while s.scan(/,(?:"(.*?)"|([\p{L}\p{Digit}_]+))/i)
        tokens << [:test, ConditionBlock.new(*blocks)]
      elsif s.scan(/(booster|booster-foil|booster-nonfoil)\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_\-\*]+))/i)
        booster_query = s[1].downcase
        booster = [s[2] || s[3]]
        booster << (s[2] || s[3]) while s.scan(/,(?:"(.*?)"|([\p{L}\p{Digit}_\-\*]+))/i)
        tokens << [:test, ConditionBooster.new(booster_query, *booster)]
      elsif s.scan(/st\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_]+))/i)
        tokens << [:test, ConditionSetType.new(s[1] || s[2])]
      elsif s.scan(/(c|ci|color|id|identity|ind|indicator)\s*(>=|>|<=|<|=|≥|≤|!|:)\s*(?:"(.*?)"|([\p{L}\p{Digit}_\*]+))/i)
        kind = s[1].downcase
        kind = "c" if kind == "color"
        kind = "ci" if kind == "id"
        kind = "ci" if kind == "identity"
        kind = "ind" if kind == "indicator"
        cmp = s[2]
        raw_color = s[3] || s[4]
        cmp = ">=" if cmp == "≥"
        cmp = "<=" if cmp == "≤"
        if (special = SPECIAL_COLORS[raw_color.downcase])
          # Only "is it colorless / is it multicolored" makes any sense here,
          # so anything but :, =, and ! gets a warning and the same treatment
          unless cmp == ":" or cmp == "=" or cmp == "!"
            @warnings << "Only = is supported for #{raw_color.downcase} queries, ignoring #{cmp}"
          end
          cmp, color = special
        else
          color = parse_color(raw_color)
          # This is for compatibility with MCI, which mtg.wtf and scryfall both follow
          # c:r means c>=r
          # c:2 means c=2
          # ci:r means ci<=r
          #
          # But also:
          # ind:r means ind=r - we never did anything else
          #
          # in general mtg.wtf does not advertise : syntax anywhere as it's confusing, and >= vs = is unambiguous
          if cmp == "!"
            cmp = "="
          elsif cmp == ":"
            if kind == "ind" or raw_color =~ /[^wubrgm]/i
              # all c:3, c:boros, c:ally, c:red etc. are treated as =
              # but so is c:c
              # tbh I'm leaning towards removing MCI style logic
              cmp = "="
            elsif kind == "ci"
              # MCI style queries only
              cmp = "<="
            else
              # MCI style queries only
              cmp = ">="
            end
          end
        end
        tokens << [:test, ConditionColorExpr.new(kind, cmp, color)]
      elsif s.scan(/(firstprint|lastprint|print)\s*(>=|>|<=|<|=|≥|≤|:)\s*(?:"(.*?)"|([\-[\p{L}\p{Digit}_]+]+))/i)
        op = s[2]
        op = "=" if op == ":"
        op = ">=" if op == "≥"
        op = "<=" if op == "≤"
        klass = Kernel.const_get("Condition#{s[1].capitalize}")
        tokens << [:test, klass.new(op, s[3] || s[4])]
      elsif s.scan(/(?:r|rarity)\s*(>=|>|<=|<|=|≥|≤|:)\s*(?:"(.*?)"|([\p{L}\p{Digit}_]+))/i)
        op = s[1]
        op = "=" if op == ":"
        op = ">=" if op == "≥"
        op = "<=" if op == "≤"
        rarity = s[2] || s[3]
        begin
          tokens << [:test, ConditionRarity.new(op, rarity)]
        rescue
          @warnings << "unknown rarity: #{rarity}"
        end
      elsif s.scan(/(devotion|m|mana|produces)\s*(>=|>|<=|<|=|:|≥|≤|!=)\s*((?:[\dwubrgxyzchmnos]|\{.*?\})*)/i)
        cond = {
          "devotion" => ConditionDevotion,
          "produces" => ConditionProduces,
        }[s[1].downcase] || ConditionMana
        op = s[2]
        op = "=" if op == ":"
        op = ">=" if op == "≥"
        op = "<=" if op == "≤"
        mana = s[3]
        tokens << [:test, cond.new(op, mana)]
      elsif s.scan(/(?:cast)\s*(?:=|:)\s*((?:[\dwubrgxyzchmnos]|\{.*?\})*)/i)
        tokens << [:test, ConditionCast.new(s[1])]
      elsif s.scan(/(is|not)\s*[:=]\s*(masterpiece|promo)\b/i)
        tokens << [:not] if s[1].downcase == "not"
        tokens << [:test, ConditionSetType.new(s[2].downcase)]
      elsif s.scan(/(is|not)\s*[:=]\s*(ante|attraction|augment|back|baseset|basictype|battlebondland|battleland|bbdland|bear|bigtype|bicycleland|bikeland|bondland|booster|bounceland|brawler|canland|canopyland|card|checkland|commander|companion|creatureland|crowdland|custom|cycleland|digital|draft|dual|etched|fastland|fetchland|filterland|foil|foilboth|foilonly|foreign|front|full|fullart|funny|gainland|gamechanger|guildgate|hero|historic|holofoil|horizontal|hybrid|karoo|keywordsoup|maindeck|mainfront|manland|meldpart|meldresult|mlp|modal|multipart|mylittlepony|nonfoil|nonfoilonly|outlaw|oversized|p9|painland|partner|party|pathway|permanent|phyrexian|power9|pregame|primary|productless|productlessetched|productlessfoil|productlessnonfoil|racist|reprint|reserved|scryland|secondary|shadowland|shockland|slowland|snarl|specialformat|specialized|spell|spellbook|spotlight|stickers|storageland|story|surveilland|tangoland|textless|timeshifted|token|tournament|traditional|tricycleland|trikeland|triland|triome|unique|vanilla|vergeland|vertical)\b/i)
        tokens << [:not] if s[1].downcase == "not"
        kind = s[2].downcase
        cond = IS_ALIASES.fetch(kind, kind).capitalize
        klass = Kernel.const_get("ConditionIs#{cond}")
        tokens << [:test, klass.new]
      elsif s.scan(/has:(flavor|indicator|partner|showcase|signature|specialized|spellbook|watermark)\b/)
        cond = s[1].capitalize
        klass = Kernel.const_get("ConditionHas#{cond}")
        tokens << [:test, klass.new]
      elsif s.scan(/new\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_]+))/i)
        property = (s[1]||s[2]).downcase
        property = ConditionNew::ALIASES.fetch(property, property)
        if ConditionNew::PROPERTIES.include?(property)
          tokens << [:test, ConditionNew.new(property)]
        else
          @warnings << "Unknown new: #{property}. Known options are: #{ConditionNew::PROPERTIES.join(", ")}."
        end
      elsif s.scan(/(is|not|layout)\s*[:=]\s*(adventure|aftermath|augment|case|class|dungeon|flip|host|leveler|mdfc|meld|modal-dfc|modaldfc|mutate|normal|phenomenon|planar|plane|prepare|prototype|saga|scheme|split|tdfc|token|transform|vanguard)\b/i)
        tokens << [:not] if s[1].downcase == "not"
        kind = s[2].downcase
        tokens << [:test, ConditionLayout.new(LAYOUT_ALIASES.fetch(kind, kind))]
      elsif s.scan(/(is|not|layout)\s*[:=]\s*(dfc|double-faced|sfc|single-faced)\b/i)
        tokens << [:not] if s[1].downcase == "not"
        kind = s[2].downcase
        kind = "dfc" if kind == "double-faced"
        kind = "sfc" if kind == "single-faced"
        klass = Kernel.const_get("ConditionIs#{kind.capitalize}")
        tokens << [:test, klass.new]
      elsif s.scan(/layout\s*[:=]\s*(?:"(.*?)"|([\.\p{L}\p{Digit}_]+))/i)
        layout = (s[1]||s[2]).downcase
        layouts = %W[adventure aftermath augment case class dfc double-faced dungeon flip host leveler mdfc meld modal-dfc modaldfc mutate normal phenomenon planar plane prepare prototype saga scheme sfc single-faced split tdfc token transform vanguard]
        @warnings << "Unknown layout: #{layout}. Known layout types are: #{layouts.join(", ")}."
      elsif s.scan(/stamp\s*[:=]\s*(?:"(.*?)"|([\.\*\p{L}\p{Digit}_]+))/i)
        kind = (s[1]||s[2]).downcase
        stamps = %W[acorn arena circle heart oval triangle *]
        if stamps.include?(kind)
          tokens << [:test, ConditionStamp.new(kind)]
        else
          @warnings << "Unknown stamp: #{kind}. Known stamp types are: #{stamps.join(", ")}."
        end
      elsif s.scan(/(is|not)\s*[:=]\s*(acorn|circle|heart|oval|triangle)/)
        tokens << [:not] if s[1].downcase == "not"
        kind = s[2].downcase
        tokens << [:test, ConditionStamp.new(kind)]
      elsif s.scan(/(is|not|game)\s*[:=]\s*(arena|dreamcast|mtgo|paper|sega|shandalar|xmage)\b/i)
        tokens << [:not] if s[1].downcase == "not"
        cond = GAME_ALIASES.fetch(s[2].downcase, s[2].downcase).capitalize
        klass = Kernel.const_get("ConditionIs#{cond}")
        tokens << [:test, klass.new]
      elsif s.scan(/in\s*[:=]\s*(cs|ct|de|fr|it|jp|kr|pt|ru|sp|tw|zhs|zht)\b/i)
        # cn used to alias cs, but it's number: now
        tokens << [:test, ConditionInForeign.new(s[1].downcase)]
      elsif s.scan(/in\s*[:=]\s*(arena|booster|dreamcast|foil|mtgo|nonfoil|paper|sega|shandalar|xmage)\b/i)
        cond = GAME_ALIASES.fetch(s[1].downcase, s[1].downcase).capitalize
        klass = Kernel.const_get("ConditionIn#{cond}")
        tokens << [:test, klass.new]
      elsif s.scan(/in\s*[:=]\s*(basic|common|uncommon|rare|mythic|special|bonus)\b/i)
        kind = s[1].downcase
        tokens << [:test, ConditionInRarity.new(kind)]
      elsif s.scan(/in\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_]+))/i)
        # This needs to be last after all other in:
        sets = [s[1] || s[2]]
        sets << (s[1] || s[2]) while s.scan(/,(?:"(.*?)"|([\p{L}\p{Digit}_]+))/i)
        sets = sets.map(&:downcase)

        # Does it look like a set type?
        # We have a list
        # Commented out things are also set codes so they take priority
        #
        # It's a bit awkward as both set lists and set types lists are in db
        # and we don't have access to it here
        set_types = [
          "2hg",
          # "arc",
          "archenemy",
          "booster",
          "box",
          # "cmd",
          # "cns",
          "commander",
          "conspiracy",
          "core",
          "dd",
          "deck",
          "duel deck",
          "duels",
          "eternal",
          "ex",
          "expansion",
          "fixed",
          # "fnm", # this one doesn't have longer alternative form :-/
          "from the vault",
          "ftv",
          "funny",
          "instore",
          "judge gift",
          "masterpiece",
          "masters",
          "me",
          "memorabilia",
          "modern",
          "multiplayer",
          "pc",
          "pds",
          "planechase",
          "player rewards",
          "portal",
          "premium deck",
          "promo",
          "spellbook",
          "st",
          "standard",
          "starter",
          "std",
          "token",
          "treasure chest",
          "two-headed giant",
          "un",
          "unset",
          "vanguard",
          "wpn",
        ]

        if sets.size == 1 and set_types.include?(sets[0].tr("_", " "))
          tokens << [:test, ConditionInSetType.new(sets[0])]
        else
          tokens << [:test, ConditionInEdition.new(*sets)]
        end
     # is:companion / not:companion mean the ability and are handled by the nickname branch above,
     # only frame:companion reaches the frame effect here
     elsif s.scan(/(is|not|frame)\s*[:=]\s*(colorshifted|companion|compasslanddfc|convertdfc|devoid|draft|enchantment|etched|extendedart|fandfc|fullart|inverted|legendary|lesson|miracle|mooneldrazidfc|originpwdfc|shatteredglass|showcase|snow|spree|sunmoondfc|tombstone|upsidedowndfc|wanted|waxingandwaningmoondfc|translucent)\b/i)
        tokens << [:not] if s[1].downcase == "not"
        tokens << [:test, ConditionFrameEffect.new(s[2].downcase)]
      elsif s.check(PROMO_TYPE_QUERY) and (promo_type = parse_promo_type(s[2]))
        s.scan(PROMO_TYPE_QUERY)
        tokens << [:not] if s[1].downcase == "not"
        tokens << [:test, ConditionPromoType.new(promo_type)]
      elsif s.scan(/(is|not|frame)\s*[:=]\s*(1993|1997|2003|2015|future|m15|modern|new|old)\b/i)
        tokens << [:not] if s[1].downcase == "not"
        tokens << [:test, ConditionFrame.new(s[2].downcase)]
      elsif s.scan(/light\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_]+|\*))/i)
        light = (s[1]||s[2])
        @warnings << "Attraction light only take values from 1 to 6 and *" unless ["1", "2", "3", "4", "5", "6", "*"].include?(light)
        tokens << [:test, ConditionLight.new(light)]
      elsif s.scan(/frame\s*[:=]\s*(?:"(.*?)"|([\.\p{L}\p{Digit}_]+))/i)
        frame = (s[1]||s[2]).downcase
        frame_types = %W[1993 1997 2003 2015 future m15 modern new old]
        frame_effects = %W[colorshifted companion compasslanddfc convertdfc devoid draft enchantment etched extendedart fandfc fullart inverted legendary lesson miracle mooneldrazidfc originpwdfc shatteredglass showcase snow spree sunmoondfc tombstone upsidedowndfc wanted waxingandwaningmoondfc translucent]
        @warnings << "Unknown frame: #{frame}. Known frame types are: #{frame_types.join(", ")}. Known frame effects are: #{frame_effects.join(", ")}."
      elsif s.scan(/(is|not)\s*[:=]\s*(black-bordered|gold-bordered|silver-bordered|white-bordered|yellow-bordered)\b/i)
        tokens << [:not] if s[1].downcase == "not"
        tokens << [:test, ConditionBorder.new(s[2].sub("-bordered", "").downcase)]
      elsif s.scan(/(is|not)\s*[:=]\s*borderless\b/i)
        tokens << [:not] if s[1].downcase == "not"
        tokens << [:test, ConditionBorder.new("borderless")]
      elsif s.scan(/border\s*[:=]\s*(black|borderless|gold|none|silver|white|yellow)\b/i)
        kind = s[1].downcase
        kind = "borderless" if kind == "none"
        tokens << [:test, ConditionBorder.new(kind)]
      elsif s.scan(/variant\s*[:=]\s*(arena|foreign|misprint)\b/)
        cond = s[1].capitalize
        klass = Kernel.const_get("ConditionVariant#{cond}")
        tokens << [:test, klass.new]
      elsif s.scan(/sheet\s*[:=]\s*(?:"(.*?)"|([\p{L}\p{Digit}_\/]+|\*))/i)
        code = s[1] || s[2]
        tokens << [:test, ConditionSheet.new(code)]
      elsif s.scan(/(?:order|sort)\s*[:=]\s*(?:"(.*?)"|([\-\,\.\p{L}\p{Digit}_]+))/i)
        # Warning will be generated by sorter
        tokens << [:metadata, {sort: (s[1]||s[2]).downcase}]
      elsif s.scan(/prefer\s*[:=]\s*(?:"(.*?)"|([\-\,\.\p{L}\p{Digit}_]+))/i)
        # Warning will be generated by sorter
        tokens << [:metadata, {prefer: (s[1]||s[2]).downcase}]
      elsif s.scan(/(?:direction)\s*[:=]\s*(asc|desc)/i)
        tokens << [:metadata, {direction: (s[1]).downcase}]
      elsif s.scan(/(?:display|view)\s*[:=]\s*(?:"(.*?)"|([\.\p{L}\p{Digit}_]+))/i)
        view = (s[1]||s[2]).downcase
        view = "images" if view == "grid"
        known_views = ["checklist", "default", "full", "images", "text"]
        unless known_views.include?(view)
          @warnings << "Unknown view: #{view}. Known options are: #{known_views.join(", ")}."
        end
        tokens << [:metadata, {view: view}]
      elsif s.scan(/\+\+|unique\s*:\s*prints\b/i)
        tokens << [:metadata, {ungrouped: true}]
      elsif s.scan(/unique\s*:\s*cards\b/i)
        # Grouping printings of the same card together is what we do anyway
      elsif s.scan(/time\s*[:=]\s*(?:"(.*?)"|([\.\p{L}\p{Digit}_\-]+))/i)
        # Parsing is downstream responsibility
        tokens << [:time, parse_time(s[1] || s[2])]
      elsif s.scan(/"(.*?)"/i)
        tokens << [:test, ConditionWord.new(s[1])]
      # We never hide extra cards the way scryfall does, so there's nothing to include
      elsif s.scan(/include\s*[:=]\s*extras\b/i)
        # pass
      elsif s.scan(/other\s*[:=]\s*/i)
        tokens << [:other]
      elsif s.scan(/part\s*[:=]\s*/i)
        tokens << [:part]
      elsif s.scan(/related\s*[:=]\s*/i)
        tokens << [:related]
      elsif s.scan(/alt\s*[:=]\s*/i)
        tokens << [:alt]
      # elsif s.scan(/not\b/i)
      #   tokens << [:not]
      elsif s.scan(/\*/i)
        # A quick hack, maybe add ConditionAll ?
        tokens << [:test, ConditionTypes.new("*")]
      elsif s.scan(/([^-!<>=:"\s&\/()][^<>=:"\s&\/()]*)(?=$|[\s&\/()])/i)
        # Veil-Cursed and similar silliness
        tokens << [:test, ConditionWord.new(s[1].tr("-", " "))]
      elsif s.scan(/!\s*(.*)/)
        name = s[1]
        # This doesn't do the extra preprocessing doing ! as complete query would do
        if name =~ %r[&|/] && name !~ /R&D|Dungeons\s*&\s*Dragons|Minsc\s*&|&\s*Boo/i
          cond = ConditionExactMultipart.new(name)
        else
          cond = ConditionExact.new(name)
        end

        tokens << [:test, cond]
      else
        # layout:fail, protection: etc.
        s.scan(/(\S+)/i)
        @warnings << "Unrecognized token: #{s[1]}"
        tokens << [:test, ConditionWord.new(s[1])]
      end
    end
    [tokens, @warnings]
  end

private

  def parse_promo_type(promo_type)
    promo_type = promo_type.downcase.delete("_")
    promo_type = "universesbeyond" if promo_type == "ub"
    promo_type if promo_type == "*" or promo_type =~ PROMO_TYPE
  end

  def parse_color(color_text)
    color_text = color_text.downcase
    if Color::Names[color_text]
      return Color::Names[color_text]
    end
    case color_text
    when /\A\d+\z/, "*", "allied", "ally", "enemy", "shard", "wedge"
      color_text
    else
      return color_text if color_text =~ /\A[wubrgcm]+\z/
      fixed = color_text.gsub(/[^wubrgcm]/, "")
      @warnings << "Unrecognized color query: #{color_text.inspect}, correcting to #{fixed.inspect}"
      fixed
    end
  end

  def parse_time(time)
    time = time.downcase
    case time
    when "now", "today"
      Date.today
    when /\A\d{4}\z/
      # It would probably be easier if we had end-of-period semantics, but we'd need to hack Date.parse for it
      # It parses "March 2010" as "2010.3.1"
      Date.parse("#{time}.1.1")
    when /\A\d{4}\.\d{1,2}\z/
      Date.parse("#{time}.1")
    when /\d{4}/
      # throw at Date.parse but only if not set name / symbol
      begin
        Date.parse(time)
      rescue
        time
      end
    else
      time
    end
  end
end
