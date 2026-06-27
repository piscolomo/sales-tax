# frozen_string_literal: true

module SalesTax
  # Prices a basket of line items and exposes the figures a receipt needs:
  # the per-line totals (price including tax), the total sales taxes, and the
  # grand total.
  #
  # The per-unit tax is rounded first and then multiplied by the quantity,
  # which matches the brief's worked example (3 imported chocolate boxes are
  # taxed 0.60 each => 1.80, not a single rounding of the combined price).
  #
  # All figures are computed eagerly in the constructor and the object is then
  # frozen, so a Receipt is fully immutable and safe to read from many threads.
  class Receipt
    # A single priced row, ready to print.
    PricedItem = Data.define(:quantity, :name, :tax, :total)

    attr_reader :items
    attr_reader :sales_taxes
    attr_reader :total

    def initialize(line_items:, tax_calculator:)
      @items = line_items.map { |line_item| price(line_item, tax_calculator) }.freeze
      @sales_taxes = @items.sum(Money.zero, &:tax)
      @total = @items.sum(Money.zero, &:total)
      freeze
    end

    private

    def price(line_item, tax_calculator)
      unit_tax = tax_calculator.unit_tax(line_item.product)
      quantity = line_item.quantity

      PricedItem.new(
        quantity: quantity,
        name: line_item.product.name,
        tax: unit_tax * quantity,
        total: (line_item.product.unit_price + unit_tax) * quantity
      )
    end
  end
end
