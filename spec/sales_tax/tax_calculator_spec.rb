# frozen_string_literal: true

RSpec.describe SalesTax::TaxCalculator do
  subject(:calculator) do
    described_class.new(
      rules: [SalesTax::TaxRules::BasicSalesTax.new, SalesTax::TaxRules::ImportDuty.new]
    )
  end

  def product(price, imported:, exempt:)
    SalesTax::Product.new(
      name: 'thing', unit_price: SalesTax::Money.parse(price),
      imported: imported, exempt: exempt
    )
  end

  def money(string)
    SalesTax::Money.parse(string)
  end

  it 'charges 10% basic tax on a plain taxable good (rounded up)' do
    # music CD: 14.99 -> 1.499 -> 1.50
    tax = calculator.unit_tax(product('14.99', imported: false, exempt: false))
    expect(tax).to eq(money('1.50'))
  end

  it 'charges nothing on an exempt, domestic good' do
    # book / chocolate bar
    tax = calculator.unit_tax(product('12.49', imported: false, exempt: true))
    expect(tax).to eq(SalesTax::Money.zero)
  end

  it 'charges only 5% import duty on an exempt imported good' do
    # imported box of chocolates: 10.00 -> 0.50
    tax = calculator.unit_tax(product('10.00', imported: true, exempt: true))
    expect(tax).to eq(money('0.50'))
  end

  it 'charges the combined 15% on a taxable imported good, rounded once' do
    # imported perfume: 47.50 -> 7.125 -> 7.15
    tax = calculator.unit_tax(product('47.50', imported: true, exempt: false))
    expect(tax).to eq(money('7.15'))
  end

  it 'is composable: removing the import rule drops the duty' do
    basic_only = described_class.new(rules: [SalesTax::TaxRules::BasicSalesTax.new])
    tax = basic_only.unit_tax(product('47.50', imported: true, exempt: false))
    # only 10% now: 4.75
    expect(tax).to eq(money('4.75'))
  end
end
