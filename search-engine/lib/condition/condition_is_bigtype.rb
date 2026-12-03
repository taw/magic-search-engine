class ConditionIsBigtype < ConditionSimple
  BIG_LAYOUTS = %w[planar scheme vanguard].freeze

  def match?(card)
    BIG_LAYOUTS.include?(card.layout)
  end

  def to_s
    "is:bigtype"
  end

  def explain(negated: false)
    negated ? "the card does not have a naturally big type" : "the card has a naturally big type"
  end
end
