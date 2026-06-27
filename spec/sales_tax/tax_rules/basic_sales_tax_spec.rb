# frozen_string_literal: true

RSpec.describe SalesTax::TaxRules::BasicSalesTax do
  subject(:rule) { described_class.new }

  def product(exempt:, imported: false)
    SalesTax::Product.new(
      name: 'thing', unit_price: SalesTax::Money.parse('10.00'),
      imported: imported, exempt: exempt
    )
  end

  it 'charges 10%' do
    expect(rule.rate).to eq(Rational(1, 10))
  end

  it 'applies to non-exempt goods' do
    expect(rule.applicable?(product(exempt: false))).to be(true)
  end

  it 'does not apply to exempt goods' do
    expect(rule.applicable?(product(exempt: true))).to be(false)
  end
end
