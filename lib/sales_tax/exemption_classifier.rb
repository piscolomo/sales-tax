# frozen_string_literal: true

module SalesTax
  # Decides whether a product is exempt from *basic* sales tax based on its
  # name (books, food and medical products are exempt).
  # The input only gives us free-text names, so classification is done with a
  # configurable keyword list.
  class ExemptionClassifier
    DEFAULT_EXEMPT_KEYWORDS = %w[
      book books
      chocolate chocolates
      pill pills
    ].freeze

    def initialize(exempt_keywords: DEFAULT_EXEMPT_KEYWORDS)
      @pattern = build_pattern(exempt_keywords)
      freeze
    end

    def exempt?(product_name)
      @pattern.match?(product_name)
    end

    private

    # Builds a single case-insensitive, word-boundary matcher for all keywords.
    def build_pattern(keywords)
      Regexp.union(keywords.map { |keyword| /\b#{Regexp.escape(keyword)}\b/i })
    end
  end
end
