class SearchResults
  attr_reader :printings, :warnings, :preference_sorter

  def initialize(printings, warnings: [], ungrouped: false, preference_sorter: nil)
    @printings = printings
    @warnings = warnings
    @ungrouped = ungrouped
    @preference_sorter = preference_sorter
  end

  def card_names
    @printings.map(&:name).uniq
  end

  def card_ids
    @printings.map{|c| "#{c.name} [#{c.id}]"}
  end

  def card_names_and_set_codes
    @printings.group_by(&:name).map{|name, cards| [name, *cards.map(&:set_code).sort]}
  end

  def card_groups
    if @ungrouped
      @printings.map{|cp| [cp]}
    else
      @printings.group_by(&:name).values
    end
  end

  # Everything showing one printing per card - search results, format banlists,
  # the API - wants the one we have a picture of, or the page is a wall of
  # blank card frames.
  #
  # If explicit preferences are given, use them to pick the best printing.
  # Otherwise, use sort order.
  # In either case, cards without pictures are the last resort.
  def self.best_printing(printings, ungrouped: false, preference_sorter: nil)
    if ungrouped
      printings[0]
    elsif preference_sorter
      preference_sorter.first_printing(printings.select(&:image_path)) ||
        preference_sorter.first_printing(printings)
    else
      printings.find(&:image_path) || printings[0]
    end
  end

  # One printing per card, in result order (unless expicit preferences are given)
  def best_printings
    card_groups.map{|printings|
      SearchResults.best_printing(printings, ungrouped: @ungrouped, preference_sorter: @preference_sorter)
    }
  end

  def size
    @printings.size
  end
end
