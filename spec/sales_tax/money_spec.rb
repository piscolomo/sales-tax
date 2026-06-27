# frozen_string_literal: true

RSpec.describe SalesTax::Money do
  describe '.parse' do
    it 'builds an exact amount from a decimal string' do
      expect(described_class.parse('12.49').amount).to eq(Rational(1249, 100))
    end
  end

  describe '#+' do
    it 'adds two amounts and returns a new Money' do
      sum = described_class.parse('1.50') + described_class.parse('2.25')
      expect(sum).to eq(described_class.parse('3.75'))
    end
  end

  describe '#*' do
    it 'scales by an integer quantity' do
      expect(described_class.parse('0.60') * 3).to eq(described_class.parse('1.80'))
    end

    it 'scales by a rational tax rate without floating point error' do
      # 14.99 * 10% = 1.499 exactly
      expect((described_class.parse('14.99') * Rational(1, 10)).amount).to eq(Rational(1499, 1000))
    end
  end

  describe '#to_s' do
    it 'always renders two decimal places' do
      expect(described_class.parse('0.85').to_s).to eq('0.85')
      expect(described_class.parse('1.5').to_s).to eq('1.50')
      expect(described_class.parse('42').to_s).to eq('42.00')
    end
  end

  describe 'value semantics' do
    it 'is comparable and equal by amount' do
      expect(described_class.parse('5.00')).to eq(described_class.new(5))
      expect(described_class.parse('5.00')).to be < described_class.parse('5.01')
    end

    it 'is immutable (frozen)' do
      expect(described_class.zero).to be_frozen
    end
  end
end
