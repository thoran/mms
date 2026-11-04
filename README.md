# mms

Read AEMO's MMS C/I/D CSV files, as published on NEMWEB, into records by table.

The CSVs are read with `dsv`. mms does what is particular to the format: dispatching on the row type, keeping the table in force, and mapping a D row to its I row's columns.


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

### Streaming

Every record in a CSV, one at a time:

```ruby
require 'mms'

MMS.each('PUBLIC_DISPATCHIS_202610281940_0000000545378883.CSV') do |record|
  puts "#{record['REGIONID']} #{record['RRP']}" if record.table.key == 'DISPATCH.PRICE'
end
```

Without a block it's an Enumerator.

### The whole file

```ruby
tables = MMS.tables('PUBLIC_DISPATCHIS_202610281940_0000000545378883.CSV')
tables.keys  # => ["DISPATCH.CASE_SOLUTION", "DISPATCH.LOCAL_PRICE", "DISPATCH.PRICE", ...]
tables['DISPATCH.PRICE'].first['RRP']  # => "116.212"
```

### Records

Every column is there as it was in the file:

```ruby
price['RRP']    # => "116.212"
price.to_h      # => {"SETTLEMENTDATE" => "2026/10/28 19:40:00", ...}
price.to_a      # => ["2026/10/28 19:40:00", "1", "NSW1", ...]
price.table.key      # => "DISPATCH.PRICE"
price.table.version  # => 5
```

An empty field is `""`.

### Limits

- A file is read whole into memory before its first record is yielded.
- A file is expected to keep to the format. A D row before any I row, a row of another type, and a trailer whose count is wrong aren't checked for.


## License

MIT. See `LICENSE`.
