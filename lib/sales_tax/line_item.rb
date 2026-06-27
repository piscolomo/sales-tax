# frozen_string_literal: true

module SalesTax
  # Immutable pairing of a product with how many of it were purchased.
  LineItem = Data.define(:product, :quantity)
end
