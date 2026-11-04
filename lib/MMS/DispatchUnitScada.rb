# MMS/DispatchUnitScada.rb
# MMS::DispatchUnitScada

class MMS
  # The Data Model's DISPATCH_UNIT_SCADA: a unit's output in MW, as SCADA read it at the start of a dispatch interval. Written against version 1.
  class DispatchUnitScada < Record
    table 'DISPATCH', 'UNIT_SCADA'

    field :settlement_date, 'SETTLEMENTDATE', :time
    field :duid, 'DUID', :string
    field :scada_value, 'SCADAVALUE', :float
    field :last_changed, 'LASTCHANGED', :time
  end
end
