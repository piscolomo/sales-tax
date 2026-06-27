# frozen_string_literal: true

module SalesTax
  # Translates a single input line such as
  #   "1 imported bottle of perfume at 47.50"
  # into a domain LineItem.
  # It extracts quantity/name/price, detects
  # the "imported" marker, and delegates exemption classification to a
  # collaborator (composition). It does not know anything about tax rates.
  class ItemParser
    # Captures: quantity, free-text name, and a decimal price after "at".
    LINE_FORMAT = /\A(?<quantity>\d+)\s+(?<name>.+?)\s+at\s+(?<price>\d+(?:\.\d+)?)\z/
    IMPORTED_MARKER = /\bimported\b/i

    # Raised when a line does not match the expected "<qty> <name> at <price>".
    class InvalidLineError < StandardError; end

    def initialize(classifier: ExemptionClassifier.new)
      @classifier = classifier
      freeze
    end

    def parse(line)
      match = LINE_FORMAT.match(line.strip)
      raise InvalidLineError, "Cannot parse line: #{line.inspect}" unless match

      LineItem.new(
        product: build_product(match[:name], match[:price]),
        quantity: Integer(match[:quantity], 10)
      )
    end

    private

    def build_product(name, price)
      Product.new(
        name: name,
        unit_price: Money.parse(price),
        imported: IMPORTED_MARKER.match?(name),
        exempt: @classifier.exempt?(name)
      )
    end
  end
end
