# frozen_string_literal: true

RSpec.describe SalesTax::Receipt do
  subject(:receipt) do
    described_class.new(line_items: line_items, tax_calculator: SalesTax.default_tax_calculator)
  end

  let(:parser) { SalesTax::ItemParser.new }
  let(:line_items) do
    [
      '1 imported bottle of perfume at 27.99',
      '3 imported boxes of chocolates at 11.25'
    ].map { |line| parser.parse(line) }
  end

  def money(string)
    SalesTax::Money.parse(string)
  end

  it 'rounds tax per unit and then multiplies by quantity' do
    chocolates = receipt.items.find { |item| item.name.include?('chocolates') }

    # 5% of 11.25 = 0.5625 -> 0.60 per box, x3 = 1.80
    expect(chocolates.tax).to eq(money('1.80'))
    expect(chocolates.total).to eq(money('35.55'))
  end

  it 'sums the sales taxes across all lines' do
    # perfume 4.20 + chocolates 1.80
    expect(receipt.sales_taxes).to eq(money('6.00'))
  end

  it 'sums the grand total across all lines' do
    # 32.19 + 35.55
    expect(receipt.total).to eq(money('67.74'))
  end

  it 'produces an immutable receipt' do
    expect(receipt).to be_frozen
    expect(receipt.items).to be_frozen
  end
end
