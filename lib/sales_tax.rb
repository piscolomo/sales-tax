# frozen_string_literal: true

require_relative 'sales_tax/money'
require_relative 'sales_tax/rounding'
require_relative 'sales_tax/product'
require_relative 'sales_tax/line_item'
require_relative 'sales_tax/exemption_classifier'
require_relative 'sales_tax/item_parser'
require_relative 'sales_tax/tax_rules/basic_sales_tax'
require_relative 'sales_tax/tax_rules/import_duty'
require_relative 'sales_tax/tax_calculator'
require_relative 'sales_tax/receipt'
require_relative 'sales_tax/receipt_printer'

# Top-level namespace and a thin facade that wires the collaborators together.
#
# The individual objects (parser, calculator, printer, ...) each have a single
# responsibility; these module functions just compose them for the common
# "text in -> receipt out" use case and give callers seams to inject their own
# collaborators (e.g. a different tax configuration) in tests.
module SalesTax
  module_function

  # Initializes the rules for the tax calculator: 10% basic sales tax (with exemptions) + 5% import duty.
  def default_tax_calculator
    TaxCalculator.new(
      rules: [TaxRules::BasicSalesTax.new, TaxRules::ImportDuty.new]
    )
  end

  # Parses raw input text into a priced Receipt.
  def build_receipt(input, parser: ItemParser.new, tax_calculator: default_tax_calculator)
    line_items = input.each_line.map(&:strip).reject(&:empty?).map { |line| parser.parse(line) }
    Receipt.new(line_items: line_items, tax_calculator: tax_calculator)
  end

  # Parses raw input text and renders the printable receipt.
  def render_receipt(input, printer: ReceiptPrinter.new, **options)
    printer.render(build_receipt(input, **options))
  end
end
