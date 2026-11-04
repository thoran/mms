# test/reports_test.rb

require_relative './helper'

describe "TradingIS" do
  let(:report){MMS.reports(TRADINGIS_ZIP).first}
  let(:prices){report['TRADING.PRICE']}
  let(:sa1_price){prices.first}

  it "reads every table, with its version" do
    _(report.tables.transform_values{|records| [records.first.table.version, records.size]}).must_equal('TRADING.INTERCONNECTORRES' => [2, 2], 'TRADING.PRICE' => [3, 5])
  end

  it "counts every row, as the trailer does" do
    _(report.row_count).must_equal(11)
  end

  it "reads the header" do
    _(report.header.report).must_equal('TRADINGIS')
    _(report.header.published_at).must_equal(market_time(2026, 10, 29, 1, 30, 10))
  end

  it "makes each TRADING.PRICE record a TradingPrice" do
    _(prices.collect(&:class).uniq).must_equal([MMS::TradingPrice])
    _(prices.collect(&:region_id)).must_equal(['SA1', 'NSW1', 'QLD1', 'TAS1', 'VIC1'])
  end

  it "types a TradingPrice's fields" do
    _(sa1_price.settlement_date).must_equal(market_time(2026, 10, 29, 1, 35, 0))
    _(sa1_price.period_id).must_equal(19)
    _(sa1_price.rrp).must_equal(121.45)
    _(sa1_price.invalid_flag).must_equal('0')
    _(sa1_price.price_status).must_equal('FIRM')
    _(sa1_price['LOWERREGRRP']).must_equal('0.37')
  end

  it "gathers TradingPrices from a source" do
    _(MMS::TradingPrice.all(TRADINGIS_ZIP).collect(&:rrp)).must_equal([121.45, 123.99, 118.39, 106.46, 115.93])
  end

  it "leaves TRADING.INTERCONNECTORRES untyped" do
    _(report['TRADING.INTERCONNECTORRES'].first.class).must_equal(MMS::Record)
    _(report['TRADING.INTERCONNECTORRES'].first['INTERCONNECTORID']).must_equal('N-Q-MNSP1')
  end
end

describe "Dispatch_SCADA" do
  let(:report){MMS.reports(DISPATCHSCADA_ZIP).first}
  let(:readings){report['DISPATCH.UNIT_SCADA']}

  it "reads its one table, with its version" do
    _(report.tables.keys).must_equal(['DISPATCH.UNIT_SCADA'])
    _(readings.first.table.version).must_equal(1)
  end

  it "counts every row, as the trailer does" do
    _(report.row_count).must_equal(520)
    _(readings.size).must_equal(517)
  end

  it "reads the header" do
    _(report.header.report).must_equal('DISPATCHSCADA')
    _(report.header.published_at).must_equal(market_time(2026, 10, 29, 1, 35, 9))
  end

  it "makes each DISPATCH.UNIT_SCADA record a DispatchUnitScada" do
    _(readings.collect(&:class).uniq).must_equal([MMS::DispatchUnitScada])
  end

  it "types a DispatchUnitScada's fields" do
    reading = readings.detect{|reading| reading.duid == 'HUGSF1'}
    _(reading.settlement_date).must_equal(market_time(2026, 10, 29, 1, 40, 0))
    _(reading.scada_value).must_equal(-0.1)
    _(reading['SCADAVALUE']).must_equal('-0.10')
    _(reading.last_changed).must_equal(market_time(2026, 10, 29, 1, 35, 8))
  end

  it "gathers DispatchUnitScadas from a source" do
    _(MMS::DispatchUnitScada.all(DISPATCHSCADA_ZIP).collect(&:duid).first(3)).must_equal(['BARCSF1', 'BUTLERSG', 'BWTR1'])
  end
end
