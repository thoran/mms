# MMS/DispatchRegionSum.rb
# MMS::DispatchRegionSum

class MMS
  # The Data Model's DISPATCHREGIONSUM: a region's demand, generation and interchange for one dispatch interval. Written against version 9. The FCAS columns are there by column name.
  class DispatchRegionSum < Record
    table 'DISPATCH', 'REGIONSUM'

    field :settlement_date, 'SETTLEMENTDATE', :time
    field :run_no, 'RUNNO', :integer
    field :region_id, 'REGIONID', :string
    field :dispatch_interval, 'DISPATCHINTERVAL', :integer
    field :intervention, 'INTERVENTION', :integer
    field :total_demand, 'TOTALDEMAND', :float
    field :available_generation, 'AVAILABLEGENERATION', :float
    field :available_load, 'AVAILABLELOAD', :float
    field :demand_forecast, 'DEMANDFORECAST', :float
    field :dispatchable_generation, 'DISPATCHABLEGENERATION', :float
    field :dispatchable_load, 'DISPATCHABLELOAD', :float
    field :net_interchange, 'NETINTERCHANGE', :float
    field :excess_generation, 'EXCESSGENERATION', :float
    field :initial_supply, 'INITIALSUPPLY', :float
    field :cleared_supply, 'CLEAREDSUPPLY', :float
    field :total_intermittent_generation, 'TOTALINTERMITTENTGENERATION', :float
    field :demand_and_nonschedgen, 'DEMAND_AND_NONSCHEDGEN', :float
    field :uigf, 'UIGF', :float
    field :last_changed, 'LASTCHANGED', :time
  end
end
