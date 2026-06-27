# frozen_string_literal: true

RSpec.describe SalesTax::ReceiptPrinter do
  subject(:printer) { described_class.new }

  let(:receipt) do
    SalesTax.build_receipt("1 music CD at 14.99\n1 chocolate bar at 0.85")
  end

  it 'renders one line per item plus taxes and total' do
    expect(printer.render(receipt)).to eq(<<~RECEIPT.chomp)
      1 music CD: 16.49
      1 chocolate bar: 0.85
      Sales Taxes: 1.50
      Total: 17.34
    RECEIPT
  end
end
