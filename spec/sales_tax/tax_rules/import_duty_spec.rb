# frozen_string_literal: true

RSpec.describe SalesTax::TaxRules::ImportDuty do
  subject(:rule) { described_class.new }

  def product(imported:, exempt: false)
    SalesTax::Product.new(
      name: 'thing', unit_price: SalesTax::Money.parse('10.00'),
      imported: imported, exempt: exempt
    )
  end

  it 'charges 5%' do
    expect(rule.rate).to eq(Rational(1, 20))
  end

  it 'applies to imported goods regardless of exemption' do
    expect(rule.applicable?(product(imported: true, exempt: true))).to be(true)
  end

  it 'does not apply to domestic goods' do
    expect(rule.applicable?(product(imported: false))).to be(false)
  end
end
