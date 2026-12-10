# test/mms_test.rb

require_relative './helper'

describe MMS do
  let(:tables){MMS.tables(FIVE_MINUTE_CSV)}
  let(:prices){tables['DISPATCH.PRICE']}
  let(:nsw1_price){prices.first}

  describe "reading a CSV" do
    it "keys each table by its package and name" do
      _(tables.keys).must_equal(['DISPATCH.CASE_SOLUTION', 'DISPATCH.LOCAL_PRICE', 'DISPATCH.PRICE', 'DISPATCH.REGIONSUM', 'DISPATCH.INTERCONNECTORRES', 'DISPATCH.CONSTRAINT', 'DISPATCH.INTERCONNECTION'])
    end

    it "makes a record of every D row" do
      _(tables.values.sum(&:size)).must_equal(19)
    end

    it "takes the table's version from its I row" do
      _(nsw1_price.table.version).must_equal(5)
    end

    it "yields records one at a time to a block" do
      yielded = []
      MMS.each(FIVE_MINUTE_CSV){|record| yielded << record}
      _(yielded.size).must_equal(19)
    end

    it "returns an Enumerator without a block" do
      _(MMS.each(FIVE_MINUTE_CSV)).must_be_kind_of(Enumerator)
      _(MMS.each(FIVE_MINUTE_CSV).first).must_be_kind_of(MMS::Record)
    end

    it "reads an IO" do
      _(MMS.tables(File.open(FIVE_MINUTE_CSV)).keys).must_equal(tables.keys)
      _(MMS.tables(StringIO.new(File.binread(FIVE_MINUTE_CSV))).keys).must_equal(tables.keys)
    end

    it "names a report from an IO for its path, or as 'IO'" do
      _(MMS.reports(File.open(FIVE_MINUTE_CSV)).first.name).must_equal(FIVE_MINUTE_CSV)
      _(MMS.reports(StringIO.new(File.binread(FIVE_MINUTE_CSV))).first.name).must_equal('IO')
    end

    it "reads an IO of a zip" do
      _(MMS.reports(File.open(DAILY_ZIP)).count).must_equal(2)
    end
  end

  describe "a record" do
    it "has every column by name, as a String" do
      _(nsw1_price['REGIONID']).must_equal('NSW1')
      _(nsw1_price['RRP']).must_equal('116.212')
      _(nsw1_price['RAISE6SECRRP']).must_equal('0.02')
      _(nsw1_price['MII_STATUS']).must_equal('NOT_MII')
    end

    it "has its values in column order" do
      _(nsw1_price.to_a.first(3)).must_equal(['2026/10/28 19:40:00', '1', 'NSW1'])
      _(nsw1_price.to_a.size).must_equal(nsw1_price.table.columns.size)
    end

    it "is a Hash of column to value" do
      _(nsw1_price.to_h['REGIONID']).must_equal('NSW1')
    end

    it "is nil for a column the table hasn't got" do
      _(nsw1_price['NO_SUCH_COLUMN']).must_be_nil
    end

    it "reads an empty field as an empty String" do
      _(tables['DISPATCH.REGIONSUM'].first['LOWER5MINDISPATCH']).must_equal('')
    end

    it "keeps a trailing empty field" do
      _(tables['DISPATCH.CASE_SOLUTION'].first.to_a.last).must_equal('')
    end

  end

  describe "a typed table" do
    it "makes its records instances of its model" do
      _(prices.collect(&:class).uniq).must_equal([MMS::DispatchPrice])
    end

    it "types its named fields" do
      _(nsw1_price.region_id).must_equal('NSW1')
      _(nsw1_price.rrp).must_equal(BigDecimal('116.212'))
      _(nsw1_price.rrp).must_be_instance_of(BigDecimal)
      _(nsw1_price.run_no).must_equal(1)
      _(nsw1_price.dispatch_interval).must_equal(20261028188)
      _(nsw1_price.price_status).must_equal('FIRM')
    end

    it "reads times as market time, AEST" do
      _(nsw1_price.settlement_date).must_equal(market_time(2026, 10, 28, 19, 40, 0))
      _(nsw1_price.settlement_date.utc_offset).must_equal(36000)
    end

    it "reads an empty field as nil" do
      _(MMS::Types.cast(:float, '')).must_be_nil
      _(MMS::Types.cast(:decimal, '')).must_be_nil
    end

    it "reads a decimal exactly, so as sums of them are exact" do
      _(MMS::Types.cast(:decimal, '0.1') + MMS::Types.cast(:decimal, '0.2')).must_equal(BigDecimal('0.3'))
    end

    it "lists its typed fields as attributes" do
      _(nsw1_price.attributes).must_include(:rrp)
      _(nsw1_price.attributes[:rrp]).must_equal(BigDecimal('116.212'))
    end

    it "gathers its records from a source" do
      _(MMS::DispatchPrice.all(FIVE_MINUTE_CSV).collect(&:region_id)).must_equal(['NSW1', 'QLD1', 'SA1', 'TAS1', 'VIC1'])
    end

    it "gathers its records across the reports in a zip of zips" do
      _(MMS::DispatchPrice.all(DAILY_ZIP).collect(&:settlement_date).uniq).must_equal([market_time(2026, 10, 26, 0, 5, 0), market_time(2026, 10, 26, 0, 10, 0)])
    end
  end

  describe MMS::DispatchRegionSum do
    let(:region_sum){tables['DISPATCH.REGIONSUM'].first}

    it "makes each DISPATCH.REGIONSUM record a DispatchRegionSum" do
      _(tables['DISPATCH.REGIONSUM'].collect(&:class).uniq).must_equal([MMS::DispatchRegionSum])
    end

    it "types its fields" do
      _(region_sum.region_id).must_equal('NSW1')
      _(region_sum.total_demand).must_equal(8119.64)
      _(region_sum.attributes[:total_demand]).must_equal(8119.64)
    end
  end

  describe "an untyped table" do
    it "passes through as an MMS::Record" do
      constraint = tables['DISPATCH.CONSTRAINT'].first
      _(constraint.class).must_equal(MMS::Record)
      _(constraint['CONSTRAINTID']).must_equal('C_N_NESBESS_200_G')
    end
  end

  describe MMS::Report do
    let(:report){MMS.reports(FIVE_MINUTE_CSV).first}

    it "reads the header from the first C row" do
      _(report.header.system).must_equal('NEMP.WORLD')
      _(report.header.report).must_equal('DISPATCHIS')
      _(report.header.from).must_equal('AEMO')
      _(report.header.to).must_equal('PUBLIC')
      _(report.header.published_at).must_equal(market_time(2026, 10, 28, 19, 35, 6))
      _(report.header.id).must_equal('0000000545378883')
    end

    it "reads times as market time, AEST" do
      _(report.header.published_at.utc_offset).must_equal(36000)
    end

    it "counts every row, as the trailer does" do
      _(report.row_count).must_equal(28)
    end

    it "counts every row even after reading only the header" do
      report.header
      _(report.row_count).must_equal(28)
    end

    it "gathers its records by table" do
      _(report['DISPATCH.PRICE'].size).must_equal(5)
      _(report.tables.keys).must_equal(tables.keys)
    end

    it "is named for its file" do
      _(report.name).must_equal(FIVE_MINUTE_CSV)
    end

    it "returns an Enumerator without a block" do
      _(MMS.reports(FIVE_MINUTE_CSV)).must_be_kind_of(Enumerator)
    end
  end

  describe "zipped" do
    it "reads a zipped CSV as it reads the CSV" do
      _(MMS.tables(FIVE_MINUTE_ZIP).transform_values{|records| records.collect(&:to_a)}).must_equal(tables.transform_values{|records| records.collect(&:to_a)})
    end

    it "names a report for its entry in the zip" do
      _(MMS.reports(FIVE_MINUTE_ZIP).first.name).must_equal('PUBLIC_DISPATCHIS_202610281940_0000000545378883.CSV')
    end

    it "reads each CSV in a zip of zips as a report" do
      _(MMS.reports(DAILY_ZIP).collect{|report| report.header.published_at}).must_equal([market_time(2026, 10, 26, 0, 0, 5), market_time(2026, 10, 26, 0, 5, 6)])
    end

    it "gathers a table across the reports in a zip of zips" do
      prices = MMS.tables(DAILY_ZIP)['DISPATCH.PRICE']
      _(prices.size).must_equal(10)
      _(prices.collect{|price| price['SETTLEMENTDATE']}.uniq).must_equal(['2026/10/26 00:05:00', '2026/10/26 00:10:00'])
    end
  end

  describe "a malformed file" do
    let(:lines){File.read(FIVE_MINUTE_CSV).lines}

    def with_file(text)
      Dir.mktmpdir do |directory|
        path = File.join(directory, 'malformed.CSV')
        File.binwrite(path, text)
        yield path
      end
    end

    def read(text)
      with_file(text){|path| MMS.tables(path)}
    end

    it "raises RowCountMismatch where the trailer's count is not the rows read" do
      error = _{read(lines[0..-2].join + "C,\"END OF REPORT\",29\r\n")}.must_raise(MMS::RowCountMismatch)
      _(error.expected).must_equal(29)
      _(error.actual).must_equal(28)
    end

    it "raises FormatError where there is no trailer" do
      _{read(lines[0..-2].join)}.must_raise(MMS::FormatError)
    end

    it "yields the records it held before raising for a missing trailer" do
      yielded = []
      with_file(lines[0..-2].join) do |path|
        _{MMS.each(path){|record| yielded << record}}.must_raise(MMS::FormatError)
      end
      _(yielded.size).must_equal(19)
    end

    it "raises FormatError for a D row with no I row before it" do
      error = _{read(lines[0] + lines[2] + lines[-1])}.must_raise(MMS::FormatError)
      _(error.line).must_equal(2)
    end

    it "raises FormatError for a D row of a table other than the one in force" do
      _{read(lines[0..1].join + lines[4] + lines[-1])}.must_raise(MMS::FormatError)
    end

    it "raises FormatError for an unknown row type" do
      _{read(lines[0] + "X,1,2\r\n" + lines[-1])}.must_raise(MMS::FormatError)
    end
  end
end
