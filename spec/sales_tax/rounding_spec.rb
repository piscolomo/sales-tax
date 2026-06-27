# frozen_string_literal: true

RSpec.describe SalesTax::Rounding do
  subject(:rounding) { described_class.new }

  def money(string)
    SalesTax::Money.parse(string)
  end

  describe '#round_up' do
    it 'rounds 1.499 up to 1.50 (nearest 0.05)' do
      expect(rounding.round_up(money('1.499'))).to eq(money('1.50'))
    end

    it 'rounds 7.125 up to 7.15' do
      expect(rounding.round_up(money('7.125'))).to eq(money('7.15'))
    end

    it 'rounds 0.5625 up to 0.60' do
      expect(rounding.round_up(money('0.5625'))).to eq(money('0.60'))
    end

    it 'leaves an exact multiple of 0.05 unchanged' do
      expect(rounding.round_up(money('1.50'))).to eq(money('1.50'))
    end

    it 'rounds zero to zero' do
      expect(rounding.round_up(SalesTax::Money.zero)).to eq(SalesTax::Money.zero)
    end
  end
end
