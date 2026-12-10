# test/reports_test.rb

require_relative './helper'

describe "TradingIS" do
  let(:report){MMS.reports(TRADINGIS_ZIP).first}
  let(:prices){report['TRADING.PRICE']}
  let(:sa1_price){prices.first}

  it "reads every table, with its version" do
    _(report.tables.transform_values{|records| [records.first.table.version, records.size]}).must_equal({'TRADING.INTERCONNECTORRES' => [2, 2], 'TRADING.PRICE' => [3, 5]})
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
    _(sa1_price.rrp).must_equal(BigDecimal('121.45'))
    _(sa1_price.rrp).must_be_instance_of(BigDecimal)
    _(sa1_price.invalid_flag).must_equal('0')
    _(sa1_price.price_status).must_equal('FIRM')
    _(sa1_price['LOWERREGRRP']).must_equal('0.37')
  end

  it "gathers TradingPrices from a source" do
    _(MMS::TradingPrice.all(TRADINGIS_ZIP).collect(&:rrp)).must_equal(['121.45', '123.99', '118.39', '106.46', '115.93'].collect{|price| BigDecimal(price)})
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

describe "P5MIN" do
  let(:report){MMS.reports(P5MIN_ZIP).first}

  it "reads every table, with its version" do
    _(report.tables.transform_values{|records| records.first.table.version}).must_equal({'P5MIN.CASESOLUTION' => 2, 'P5MIN.LOCAL_PRICE' => 1, 'P5MIN.REGIONSOLUTION' => 10, 'P5MIN.INTERCONNECTORSOLN' => 4, 'P5MIN.CONSTRAINTSOLUTION' => 6})
  end

  it "counts every row, as the trailer does" do
    _(report.row_count).must_equal(16)
  end

  it "reads the header" do
    _(report.header.report).must_equal('P5MIN')
    _(report.header.published_at).must_equal(market_time(2026, 10, 29, 1, 35, 34))
    _(report.header.id).must_equal('0000000545423366')
  end

  it "leaves every table untyped" do
    _(report.tables.values.flatten.collect(&:class).uniq).must_equal([MMS::Record])
  end

  it "has every column by name" do
    region = report['P5MIN.REGIONSOLUTION'].last
    _(region['REGIONID']).must_equal('NSW1')
    _(region['RRP']).must_equal('124.89')
    _(MMS::Types.time(region['INTERVAL_DATETIME'])).must_equal(market_time(2026, 10, 29, 1, 45, 0))
  end

  it "keeps an empty field" do
    _(report['P5MIN.CONSTRAINTSOLUTION'].first['DUID']).must_equal('')
  end
end

describe "PredispatchIS" do
  let(:report){MMS.reports(PREDISPATCHIS_ZIP).first}

  it "reads every table, with its version" do
    _(report.tables.transform_values{|records| records.first.table.version}).must_equal({'PREDISPATCH.CASE_SOLUTION' => 1, 'PREDISPATCH.LOCAL_PRICE' => 1, 'PREDISPATCH.REGION_PRICES' => 2, 'PREDISPATCH.REGION_SOLUTION' => 9, 'PREDISPATCH.INTERCONNECTOR_SOLN' => 3, 'PREDISPATCH.CONSTRAINT_SOLUTION' => 5})
  end

  it "counts every row, as the trailer does" do
    _(report.row_count).must_equal(19)
  end

  it "reads the header" do
    _(report.header.report).must_equal('PREDISPATCHIS')
    _(report.header.published_at).must_equal(market_time(2026, 10, 29, 1, 32, 8))
  end

  it "leaves every table untyped" do
    _(report.tables.values.flatten.collect(&:class).uniq).must_equal([MMS::Record])
  end

  it "keeps a field as it was published, leading zero included" do
    price = report['PREDISPATCH.REGION_PRICES'].first
    _(price['PERIODID']).must_equal('01')
    _(MMS::Types.integer(price['PERIODID'])).must_equal(1)
    _(price['RRP']).must_equal('113.01446')
    _(MMS::Types.time(price['DATETIME'])).must_equal(market_time(2026, 10, 29, 2, 0, 0))
  end
end

describe "DISPATCHLOAD monthly archive" do
  let(:report){MMS.reports(DISPATCHLOAD_ZIP).first}
  let(:loads){report['DISPATCH.UNIT_SOLUTION']}
  let(:battery){loads.detect{|load| load.duid == 'ADPBA1'}}
  let(:wind_farm){loads.detect{|load| load.duid == 'ARWF1'}}

  it "reads its one table, with its version" do
    _(report.tables.keys).must_equal(['DISPATCH.UNIT_SOLUTION'])
    _(loads.first.table.version).must_equal(6)
  end

  it "counts every row, as the trailer does" do
    _(report.row_count).must_equal(13)
    _(loads.size).must_equal(10)
  end

  it "reads the header" do
    _(report.header.report).must_equal('DVD_DISPATCHLOAD')
    _(report.header.published_at).must_equal(market_time(2026, 10, 9, 15, 29, 11))
    _(report.header.id).must_equal('001791523751000')
  end

  it "reads the columns without the line ending, the header ending in LF and every other row in CRLF" do
    _(loads.first.table.columns.last).must_equal('ELEMENT_CAP')
    _(loads.first['ELEMENT_CAP']).must_equal('')
  end

  it "makes each DISPATCH.UNIT_SOLUTION record a DispatchLoad" do
    _(loads.collect(&:class).uniq).must_equal([MMS::DispatchLoad])
  end

  it "types a DispatchLoad's fields" do
    _(battery.settlement_date).must_equal(market_time(2026, 9, 1, 0, 5, 0))
    _(battery.run_no).must_equal(1)
    _(battery.dispatch_interval).must_equal(20260831241)
    _(battery.connection_point_id).must_equal('SMVE14')
    _(battery.agc_status).must_equal(1)
    _(battery.initial_mw).must_equal(0.006)
    _(battery.total_cleared).must_equal(0.0)
    _(battery.ramp_up_rate).must_equal(93.12)
    _(battery.availability).must_equal(6.0)
    _(battery.initial_energy_storage).must_equal(0.648)
    _(battery.energy_storage).must_equal(0.64773)
    _(battery.last_changed).must_equal(market_time(2026, 9, 1, 0, 0, 7))
    _(battery['RAISEREGAVAILABILITY']).must_equal('7.75999')
  end

  it "reads an empty field as nil through a typed reader" do
    _(wind_farm.uigf).must_equal(81.8317)
    _(wind_farm.energy_storage).must_be_nil
    _(wind_farm['ENERGY_STORAGE']).must_equal('')
  end

  it "gathers DispatchLoads from a source" do
    _(MMS::DispatchLoad.all(DISPATCHLOAD_ZIP).collect(&:duid).first(3)).must_equal(['ADPBA1', 'ADPPV1', 'AGLHAL'])
  end
end
