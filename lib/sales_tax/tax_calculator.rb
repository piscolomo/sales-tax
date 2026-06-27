# frozen_string_literal: true

module SalesTax
  # Computes the sales tax for a single unit of a product by composing a set of independent tax rules.
  # The set of rules is injected (composition), so behaviour is configured rather than hard-coded, and the calculator never needs to change when a new tax is introduced.
  # Applicable rates are summed and rounded ONCE (e.g. an imported, taxable good is rounded at the combined 15%)
  # It is stateless and frozen, therefore safe to share across threads.
  class TaxCalculator
    def initialize(rules:, rounding: Rounding.new)
      @rules = rules.freeze
      @rounding = rounding
      freeze
    end

    # Tax owed on a single unit of the given product.
    def unit_tax(product)
      combined_rate = applicable_rate_for(product)
      return Money.zero if combined_rate.zero?

      @rounding.round_up(product.unit_price * combined_rate)
    end

    private
    def applicable_rate_for(product)
      @rules.select { |rule| rule.applicable?(product) }.sum(0r, &:rate)
    end
  end
end
