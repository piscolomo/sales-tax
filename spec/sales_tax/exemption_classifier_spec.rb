# frozen_string_literal: true

RSpec.describe SalesTax::ExemptionClassifier do
  subject(:classifier) { described_class.new }

  it 'treats books as exempt' do
    expect(classifier.exempt?('book')).to be(true)
  end

  it 'treats food (chocolate) as exempt' do
    expect(classifier.exempt?('chocolate bar')).to be(true)
    expect(classifier.exempt?('imported box of chocolates')).to be(true)
  end

  it 'treats medical products (pills) as exempt' do
    expect(classifier.exempt?('packet of headache pills')).to be(true)
  end

  it 'does not exempt other goods' do
    expect(classifier.exempt?('music CD')).to be(false)
    expect(classifier.exempt?('imported bottle of perfume')).to be(false)
  end

  it 'is case-insensitive' do
    expect(classifier.exempt?('Imported BOOK')).to be(true)
  end

  it 'accepts a custom keyword list' do
    custom = described_class.new(exempt_keywords: %w[widget])
    expect(custom.exempt?('blue widget')).to be(true)
    expect(custom.exempt?('book')).to be(false)
  end
end
