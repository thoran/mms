# MMS/DispatchPrice.rb
# MMS::DispatchPrice

class MMS
  # The Data Model's DISPATCHPRICE: a region's energy prices for one dispatch interval. Written against version 5. The FCAS prices are there by column name.
  class DispatchPrice < Record
    table 'DISPATCH', 'PRICE'

    field :settlement_date, 'SETTLEMENTDATE', :time
    field :run_no, 'RUNNO', :integer
    field :region_id, 'REGIONID', :string
    field :dispatch_interval, 'DISPATCHINTERVAL', :integer
    field :intervention, 'INTERVENTION', :integer
    field :rrp, 'RRP', :decimal
    field :eep, 'EEP', :decimal
    field :rop, 'ROP', :decimal
    field :apc_flag, 'APCFLAG', :integer
    field :market_suspended_flag, 'MARKETSUSPENDEDFLAG', :integer
    field :price_status, 'PRICE_STATUS', :string
    field :last_changed, 'LASTCHANGED', :time
  end
end
