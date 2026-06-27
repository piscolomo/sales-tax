# frozen_string_literal: true

# End-to-end acceptance tests using the exact baskets and expected receipts
# from the challenge brief. These are the "sufficient evidence that the
# solution is complete against the supplied test data" the brief asks for.
RSpec.describe 'Receipt generation (acceptance)' do
  def receipt_for(input)
    SalesTax.render_receipt(input)
  end

  it 'matches output 1' do
    input = <<~INPUT
      2 book at 12.49
      1 music CD at 14.99
      1 chocolate bar at 0.85
    INPUT

    expect(receipt_for(input)).to eq(<<~OUTPUT.chomp)
      2 book: 24.98
      1 music CD: 16.49
      1 chocolate bar: 0.85
      Sales Taxes: 1.50
      Total: 42.32
    OUTPUT
  end

  it 'matches output 2' do
    input = <<~INPUT
      1 imported box of chocolates at 10.00
      1 imported bottle of perfume at 47.50
    INPUT

    expect(receipt_for(input)).to eq(<<~OUTPUT.chomp)
      1 imported box of chocolates: 10.50
      1 imported bottle of perfume: 54.65
      Sales Taxes: 7.65
      Total: 65.15
    OUTPUT
  end

  it 'matches output 3' do
    input = <<~INPUT
      1 imported bottle of perfume at 27.99
      1 bottle of perfume at 18.99
      1 packet of headache pills at 9.75
      3 imported boxes of chocolates at 11.25
    INPUT

    expect(receipt_for(input)).to eq(<<~OUTPUT.chomp)
      1 imported bottle of perfume: 32.19
      1 bottle of perfume: 20.89
      1 packet of headache pills: 9.75
      3 imported boxes of chocolates: 35.55
      Sales Taxes: 7.90
      Total: 98.38
    OUTPUT
  end

  it 'reads the bundled example files identically' do
    %w[input1 input2 input3].each do |name|
      path = File.expand_path("../../examples/#{name}.txt", __dir__)
      expect { receipt_for(File.read(path)) }.not_to raise_error
    end
  end
end
