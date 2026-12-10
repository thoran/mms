# mms

Read AEMO's MMS C/I/D CSV files, as published on NEMWEB, into records typed by table. A file may be a CSV, a zip of CSVs, or a zip of zips, as the daily archives are, given by its path or as an IO.

The CSVs are read with `dsv`. mms does what is particular to the format: dispatching on the row type, keeping the table in force, mapping a D row to its I row's columns, typing, and checking the trailer.


## Installation

```ruby
gem 'mms'
```


## The format

Column 1 of every row is its type:

- `C`, control. The first is the header: system, report, from, to, publish date and time, and an id. The last is the trailer, `C,"END OF REPORT",<rows>`, counting every row in the file, itself included.
- `I`, a table's header: package, table and version in columns 2 to 4, e.g. `DISPATCH,PRICE,5`, then the names of the columns.
- `D`, data: the same package, table and version, then the values for the columns of the I row before it.

A file's package and table name aren't always the Data Model's name for the table, so tables are keyed as the file names them: `'DISPATCH.PRICE'`, not `DISPATCHPRICE`.


## Usage

### One at a time

Every record in a CSV, one at a time:

```ruby
require 'mms'

MMS.each('PUBLIC_DISPATCHIS_202610281940_0000000545378883.CSV') do |record|
  puts "#{record.region_id} #{record.rrp.to_s('F')}" if record.is_a?(MMS::DispatchPrice)
end
```

Without a block it's an Enumerator.

### Checks

The trailer is checked once a file's last row is read, so a truncated file raises `MMS::RowCountMismatch`, or `MMS::FormatError` where there is no trailer, after yielding the records it held.

A D row before any I row, a D row of a table other than the one in force, and a row of any type but C, I or D raise `MMS::FormatError`. Its `line` is the row at which that was found.

### The whole file

```ruby
tables = MMS.tables('PUBLIC_DISPATCHIS_202610281940_0000000545378883.CSV')
tables.keys  # => ["DISPATCH.CASE_SOLUTION", "DISPATCH.LOCAL_PRICE", "DISPATCH.PRICE", ...]
tables['DISPATCH.PRICE'].first.rrp  # => 0.116212e3
```

A model gathers its own table:

```ruby
MMS::DispatchPrice.all('PUBLIC_DISPATCHIS_20261026.zip')
```

### Reports

Each CSV in a source is a report, with its header and its row count. In a zip, a report is named for its entry:

```ruby
report = MMS.reports('PUBLIC_DISPATCHIS_202610281940_0000000545378883.CSV').first
report.header.report        # => "DISPATCHIS"
report.header.published_at  # => 2026-10-28 19:35:06 +1000
report.row_count            # => 28
report['DISPATCH.PRICE']    # => [#<MMS::DispatchPrice DISPATCH.PRICE ...>, ...]
```

The header is read alone, without the rest of the file.

### IO

A source may be an IO of anything a path may name:

```ruby
MMS.tables(File.open('PUBLIC_DISPATCHIS_20261026.zip'))
MMS.tables(StringIO.new(text))
```

A report from an IO is named for the IO's path, where it has one, and otherwise `'IO'`.

### Records

A table with a model has readers for the columns it names, typed:

```ruby
price.settlement_date  # => 2026-10-28 19:40:00 +1000
price.region_id        # => "NSW1"
price.rrp              # => 0.116212e3
price.attributes       # => {settlement_date: ..., run_no: 1, region_id: "NSW1", ...}
```

Every column, named or not, is there as it was in the file:

```ruby
price['RAISE6SECRRP']  # => "0.02"
price.to_h             # => {"SETTLEMENTDATE" => "2026/10/28 19:40:00", ...}
price.to_a             # => ["2026/10/28 19:40:00", "1", "NSW1", ...]
price.table.key        # => "DISPATCH.PRICE"
price.table.version    # => 5
```

Any table without a model is read the same way, as an `MMS::Record`.

Times are market time, AEST (+10:00), which has no daylight saving. Prices are BigDecimal, so as sums of them are exact; `to_s('F')` prints one as a plain decimal. An empty field is `nil` through a typed reader and `""` raw.

### Models

| Model | Table | Written against |
|---|---|---|
| `MMS::DispatchLoad` | `DISPATCH.UNIT_SOLUTION` (DISPATCHLOAD) | version 6 |
| `MMS::DispatchPrice` | `DISPATCH.PRICE` (DISPATCHPRICE) | version 5 |
| `MMS::DispatchRegionSum` | `DISPATCH.REGIONSUM` (DISPATCHREGIONSUM) | version 9 |
| `MMS::DispatchUnitScada` | `DISPATCH.UNIT_SCADA` (DISPATCH_UNIT_SCADA) | version 1 |
| `MMS::TradingPrice` | `TRADING.PRICE` (TRADINGPRICE) | version 3 |

A model names columns, not positions, so a later version which adds columns still reads.

### Reports tested

Each is tested against a published file, most of them trimmed.

| Report | Tables |
|---|---|
| DispatchIS | `DISPATCH.CASE_SOLUTION`, `DISPATCH.LOCAL_PRICE`, `DISPATCH.PRICE`, `DISPATCH.REGIONSUM`, `DISPATCH.INTERCONNECTORRES`, `DISPATCH.CONSTRAINT`, `DISPATCH.INTERCONNECTION` |
| DISPATCHLOAD, monthly archive | `DISPATCH.UNIT_SOLUTION` |
| Dispatch_SCADA | `DISPATCH.UNIT_SCADA` |
| P5MIN | `P5MIN.CASESOLUTION`, `P5MIN.LOCAL_PRICE`, `P5MIN.REGIONSOLUTION`, `P5MIN.INTERCONNECTORSOLN`, `P5MIN.CONSTRAINTSOLUTION` |
| PredispatchIS | `PREDISPATCH.CASE_SOLUTION`, `PREDISPATCH.LOCAL_PRICE`, `PREDISPATCH.REGION_PRICES`, `PREDISPATCH.REGION_SOLUTION`, `PREDISPATCH.INTERCONNECTOR_SOLN`, `PREDISPATCH.CONSTRAINT_SOLUTION` |
| TradingIS | `TRADING.INTERCONNECTORRES`, `TRADING.PRICE` |

### Limits

- A file or IO is read whole into memory before its first record is yielded, and so is each CSV in a zip. Streaming waits until a file to be read is too large to read whole.
- Reading September 2026's DISPATCHLOAD monthly archive, 1.1 GB of CSV in 4.9 million rows, took 19 minutes and peaked at 18 GB.


## License

MIT. See `LICENSE`.
