# MMS/DispatchLoad.rb
# MMS::DispatchLoad

class MMS
  # The Data Model's DISPATCHLOAD: a unit's dispatch target and limits for one dispatch interval. Written against version 6. The FCAS columns are there by column name.
  class DispatchLoad < Record
    table 'DISPATCH', 'UNIT_SOLUTION'

    field :settlement_date, 'SETTLEMENTDATE', :time
    field :run_no, 'RUNNO', :integer
    field :duid, 'DUID', :string
    field :trade_type, 'TRADETYPE', :integer
    field :dispatch_interval, 'DISPATCHINTERVAL', :integer
    field :intervention, 'INTERVENTION', :integer
    field :connection_point_id, 'CONNECTIONPOINTID', :string
    field :dispatch_mode, 'DISPATCHMODE', :integer
    field :agc_status, 'AGCSTATUS', :integer
    field :initial_mw, 'INITIALMW', :float
    field :total_cleared, 'TOTALCLEARED', :float
    field :ramp_down_rate, 'RAMPDOWNRATE', :float
    field :ramp_up_rate, 'RAMPUPRATE', :float
    field :availability, 'AVAILABILITY', :float
    field :semi_dispatch_cap, 'SEMIDISPATCHCAP', :integer
    field :uigf, 'UIGF', :float
    field :initial_energy_storage, 'INITIAL_ENERGY_STORAGE', :float
    field :energy_storage, 'ENERGY_STORAGE', :float
    field :last_changed, 'LASTCHANGED', :time
  end
end
