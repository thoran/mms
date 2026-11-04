# MMS/Report.rb
# MMS::Report

require 'dsv'

class MMS
  # One CSV: a C header row, then per table an I row and its D rows, then a C trailer. The one piece of state is the table in force, set by each I row.
  class Report
    # Each D row as a record of the table in force.
    def each(&block)
      return to_enum(:each) unless block
      @table = nil
      DSV.each(@io, as_array: true){|fields| dispatch(fields, &block)}
    end

    private

    def initialize(io)
      @io = io
    end

    def dispatch(fields)
      case fields[0]
      when 'I' then @table = Table.new(fields[1], fields[2], fields[3], fields[4..])
      when 'D' then yield @table.record(fields[4..])
      end
    end
  end
end
