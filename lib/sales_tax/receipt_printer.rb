# frozen_string_literal: true

module SalesTax
  # Renders a Receipt into the plain-text format required by the brief:
  #
  #   <quantity> <name>: <total incl. tax>
  #   ...
  #   Sales Taxes: <total taxes>
  #   Total: <grand total>
  #
  # Output formatting is deliberately separated from calculation so the same
  # figures could be rendered differently (JSON, HTML, ...) without touching
  # the pricing logic.
  class ReceiptPrinter
    def render(receipt)
      lines = receipt.items.map { |item| format_item(item) }
      lines << "Sales Taxes: #{receipt.sales_taxes}"
      lines << "Total: #{receipt.total}"
      lines.join("\n")
    end

    private

    def format_item(item)
      "#{item.quantity} #{item.name}: #{item.total}"
    end
  end
end
