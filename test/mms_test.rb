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

    it "is an MMS::Record, whatever its table" do
      _(tables.values.flatten.collect(&:class).uniq).must_equal([MMS::Record])
      _(tables['DISPATCH.CONSTRAINT'].first['CONSTRAINTID']).must_equal('C_N_NESBESS_200_G')
    end
  end
end
