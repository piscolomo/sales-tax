# Sales Tax

A small Ruby application that prints store receipts, applying **basic sales
tax** and **import duty** to a shopping basket.

The implementation uses **only the Ruby standard library**. The only third
party dependency is **RSpec**, and it is used for the test suite only.

---

## Requirements

- **Ruby >= 3.2** (developed and tested on Ruby 3.4). Ruby 3.2+ is required
  because the value objects use [`Data.define`](https://docs.ruby-lang.org/en/3.2/Data.html).
- [Bundler](https://bundler.io/) (only needed to run the tests).

Check your version:

```bash
ruby -v
```

---

## How to run

The program reads a basket (one item per line, in the format
`<quantity> <name> at <price>`) and prints the receipt.

### From the bundled example files

```bash
ruby bin/sales_tax examples/input1.txt
ruby bin/sales_tax examples/input2.txt
ruby bin/sales_tax examples/input3.txt
```

### From standard input

```bash
ruby bin/sales_tax < examples/input1.txt

# or type/pipe directly:
printf "1 imported bottle of perfume at 47.50\n" | ruby bin/sales_tax
```

### Example

Input (`examples/input2.txt`):

```
1 imported box of chocolates at 10.00
1 imported bottle of perfume at 47.50
```

Output:

```
1 imported box of chocolates: 10.50
1 imported bottle of perfume: 54.65
Sales Taxes: 7.65
Total: 65.15
```

---

## How to test

```bash
bundle install
bundle exec rspec
```

The suite contains unit tests for every class plus **end-to-end acceptance
tests** that assert the program reproduces the three receipts from the brief
exactly (`spec/acceptance/receipt_acceptance_spec.rb`).

---

## Project structure

```
.
├── bin/
│   └── sales_tax                 # CLI entry point (reads file args or STDIN)
├── examples/                     # The three baskets from the brief
├── lib/
│   ├── sales_tax.rb              # Requires + a thin facade that wires it together
│   └── sales_tax/
│       ├── money.rb              # Immutable money value object (exact, Rational-backed)
│       ├── product.rb            # Immutable product (price + imported/exempt facts)
│       ├── line_item.rb          # Immutable product + quantity
│       ├── exemption_classifier.rb  # "Is this product exempt from basic tax?"
│       ├── item_parser.rb        # "2 book at 12.49" -> LineItem
│       ├── rounding.rb           # The "round up to nearest 0.05" rule
│       ├── tax_rules/
│       │   ├── basic_sales_tax.rb   # 10%, skips exempt goods
│       │   └── import_duty.rb       # 5%, imported goods only
│       ├── tax_calculator.rb     # Composes tax rules -> per-unit tax
│       ├── receipt.rb            # Prices a basket: line totals, taxes, total
│       └── receipt_printer.rb    # Renders a Receipt to text
└── spec/                         # RSpec unit + acceptance tests
```

---

## Design notes

The design favours **small, single-responsibility objects composed together**
rather than one class that parses, calculates and prints.

- **Composition over inheritance.** Taxes are modelled as independent rule
  objects (`BasicSalesTax`, `ImportDuty`). The `TaxCalculator` is *given* a list
  of rules and simply sums the ones that apply. There is no class hierarchy and
  no shared base class. Adding a new tax (say, a luxury surcharge) means writing
  one new object that responds to `applicable?(product)` and `rate` and adding
  it to the list — no existing class needs to change.

- **Separation of concerns.** Parsing (`ItemParser`), classification
  (`ExemptionClassifier`), tax calculation (`TaxCalculator` + rules), rounding
  (`Rounding`), aggregation (`Receipt`) and presentation (`ReceiptPrinter`) are
  each isolated, so each is independently testable and replaceable.

- **Exact money arithmetic.** `Money` stores amounts as a Ruby `Rational`, so
  percentages, rounding and summation are exact and free of floating point
  drift — without reaching for an external library such as BigDecimal. The brief
  forbids external libraries, and `Rational` is a core Ruby type.

- **Value objects / familiar Ruby paradigms.** `Product` and `LineItem` use
  `Data.define`; `Money` is a hand-rolled immutable value object implementing
  `Comparable` and value equality.

- **Thread safety / production readiness.** Every value object is frozen and
  immutable. The service objects (parser, classifier, rules, calculator,
  printer) hold only immutable configuration and no mutable state, so a single
  instance can be shared safely across threads. A `Receipt` computes all its
  figures eagerly in the constructor and then freezes itself, so it is fully
  immutable once built. Each call to the facade builds fresh objects, so there
  is no shared mutable state anywhere.

---

## Assumptions

1. **Category is inferred from the item name via a keyword list.** The input
   only provides free-text descriptions, so `ExemptionClassifier` decides
   exemption by matching keywords (`book(s)`, `chocolate(s)`, `pill(s)`, …). This
   is the only meaningful simplification: in a real system the category would
   come from a product catalogue. The classifier is isolated and its keyword
   list is injectable, so swapping in a catalogue-backed strategy later touches
   exactly one class.

2. **The word "imported" anywhere in the name marks an imported good.** This
   matches the brief's examples and is intentionally not stripped from the
   displayed name.

3. **Input format is `<quantity> <name> at <price>`**, one item per line, with
   the price as a decimal (e.g. `12.49`). Blank lines are ignored; a line that
   does not match raises a clear `ItemParser::InvalidLineError`.

4. **Quantities greater than one** show the line total for the whole quantity
   (e.g. `2 book: 24.98`), matching the expected output in the brief.

5. **Output currency formatting** always uses two decimal places and no
   currency symbol, mirroring the sample receipts.
