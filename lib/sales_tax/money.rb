# frozen_string_literal: true

module SalesTax
  # Immutable money value object.
  # Amounts are stored internally as a Ruby +Rational+ so that all arithmetic
  # (percentages, rounding, summation) is exact. This avoids the well known
  # floating point errors that plague monetary calculations (e.g. 0.1 + 0.2)
  # without pulling in an external dependency such as BigDecimal.
  class Money
    include Comparable
    attr_reader :amount

    # Builds a Money from a decimal string such as "12.49".
    def self.parse(string)
      new(string.to_r)
    end

    def self.zero
      new(0)
    end

    def initialize(amount)
      @amount = amount.to_r
      freeze
    end

    def +(other)
      self.class.new(amount + other.amount)
    end

    # Scales the amount by a plain number (a tax rate or a quantity).
    def *(factor)
      self.class.new(amount * factor)
    end

    def <=>(other)
      return nil unless other.is_a?(Money)

      amount <=> other.amount
    end

    def ==(other)
      other.is_a?(Money) && amount == other.amount
    end
    alias eql? ==

    def hash
      [self.class, amount].hash
    end

    # Formats the amount with exactly two decimal places (e.g. "1.50").
    # Formatting is done via integer cents to keep it exact.
    def to_s
      cents = (amount * 100).round
      sign = cents.negative? ? '-' : ''
      whole, fraction = cents.abs.divmod(100)
      format('%<sign>s%<whole>d.%<fraction>02d', sign: sign, whole: whole, fraction: fraction)
    end

    def inspect
      "#<#{self.class} #{self}>"
    end
  end
end
