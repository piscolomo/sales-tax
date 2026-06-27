# frozen_string_literal: true

RSpec.describe SalesTax::ItemParser do
  subject(:parser) { described_class.new }

  describe '#parse' do
    it 'extracts quantity, name and price' do
      line_item = parser.parse('2 book at 12.49')

      expect(line_item.quantity).to eq(2)
      expect(line_item.product.name).to eq('book')
      expect(line_item.product.unit_price).to eq(SalesTax::Money.parse('12.49'))
    end

    it 'flags imported goods from the name' do
      line_item = parser.parse('1 imported bottle of perfume at 47.50')

      expect(line_item.product.imported?).to be(true)
    end

    it 'does not flag non-imported goods' do
      line_item = parser.parse('1 bottle of perfume at 18.99')

      expect(line_item.product.imported?).to be(false)
    end

    it 'marks exempt goods using the classifier' do
      line_item = parser.parse('1 chocolate bar at 0.85')

      expect(line_item.product.exempt?).to be(true)
    end

    it 'keeps the full name (including "imported") for display' do
      line_item = parser.parse('3 imported boxes of chocolates at 11.25')

      expect(line_item.product.name).to eq('imported boxes of chocolates')
    end

    it 'raises a clear error on malformed input' do
      expect { parser.parse('totally invalid') }
        .to raise_error(SalesTax::ItemParser::InvalidLineError, /Cannot parse line/)
    end
  end
end
