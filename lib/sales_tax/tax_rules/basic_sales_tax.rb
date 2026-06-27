# frozen_string_literal: true

module SalesTax
  module TaxRules
    # Basic sales tax: 10% on all goods except those that are exempt
    # (books, food and medical products).
    class BasicSalesTax
      RATE = Rational(1, 10) # 10%

      def applicable?(product)
        !product.exempt?
      end

      def rate
        RATE
      end
    end
  end
end
