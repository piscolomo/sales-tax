# frozen_string_literal: true

module SalesTax
  # Encapsulates the challenge's sales-tax rounding rule:
  #   "for a tax rate of n%, a shelf price of p contains
  #    (np/100 rounded UP to the nearest 0.05) amount of sales tax."
  class Rounding
    # 0.05 expressed exactly as a Rational (1/20).
    DEFAULT_STEP = Rational(1, 20)

    def initialize(step: DEFAULT_STEP)
      @step = step
      freeze
    end

    # Rounds a Money amount UP to the nearest step.
    def round_up(money)
      steps = (money.amount / @step).ceil
      Money.new(steps * @step)
    end
  end
end
