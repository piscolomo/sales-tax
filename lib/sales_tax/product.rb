# frozen_string_literal: true

module SalesTax
  # Immutable description of a single product (one unit).
  # A product carries only the facts the tax rules need to make a decision:
  # its shelf price, whether it was imported, and whether it is exempt from
  # basic sales tax.
  Product = Data.define(:name, :unit_price, :imported, :exempt) do
    def imported? = imported

    def exempt? = exempt
  end
end
