# frozen_string_literal: true

module SalesTax
  module TaxRules
    # Import duty: an additional 5% on all imported goods, with no exemptions.
    class ImportDuty
      RATE = Rational(1, 20) # 5%

      def applicable?(product)
        product.imported?
      end

      def rate
        RATE
      end
    end
  end
end
