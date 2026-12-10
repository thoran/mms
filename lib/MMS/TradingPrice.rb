# MMS/TradingPrice.rb
# MMS::TradingPrice

class MMS
  # The Data Model's TRADINGPRICE: a region's energy prices for one trading interval, five minutes long since five-minute settlement. Written against version 3. The FCAS prices are there by column name.
  class TradingPrice < Record
    table 'TRADING', 'PRICE'

    field :settlement_date, 'SETTLEMENTDATE', :time
    field :run_no, 'RUNNO', :integer
    field :region_id, 'REGIONID', :string
    field :period_id, 'PERIODID', :integer
    field :rrp, 'RRP', :decimal
    field :eep, 'EEP', :decimal
    field :invalid_flag, 'INVALIDFLAG', :string
    field :rop, 'ROP', :decimal
    field :price_status, 'PRICE_STATUS', :string
    field :last_changed, 'LASTCHANGED', :time
  end
end
