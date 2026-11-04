# MMS/Report.rb
# MMS::Report

require 'dsv'

class MMS
  # One CSV: a C header row, then per table an I row and its D rows, then a C trailer counting every row, itself included. The one piece of state is the table in force, set by each I row.
  class Report
    TRAILER = 'END OF REPORT'

    # Each D row as a record of the table in force. The trailer's count is checked once the last row is read, so a truncated file raises after yielding what it held.
    def each(&block)
      return to_enum(:each) unless block
      @table, @rows_read, @trailer_count = nil, 0, nil
      DSV.each(@io, as_array: true){|fields| dispatch(fields, &block)}
      check_trailer
    end

    private

    def initialize(io)
      @io = io
    end

    def dispatch(fields)
      @rows_read += 1
      case fields[0]
      when 'C' then control(fields)
      when 'I' then @table = Table.new(fields[1], fields[2], fields[3], fields[4..])
      when 'D' then yield record(fields)
      else raise FormatError.new("Row type #{fields[0].inspect} is none of C, I or D", @rows_read)
      end
    end

    def control(fields)
      @trailer_count = Integer(fields[2], 10) if fields[1] == TRAILER
    end

    def record(fields)
      unless @table && fields[1] == @table.package && fields[2] == @table.name
        raise FormatError.new("A D row for #{fields[1]}.#{fields[2]} follows the I row for #{@table&.key || 'no table'}", @rows_read)
      end
      @table.record(fields[4..])
    end

    def check_trailer
      raise FormatError.new("There is no #{TRAILER} trailer", @rows_read) unless @trailer_count
      raise RowCountMismatch.new(@trailer_count, @rows_read) unless @trailer_count == @rows_read
    end
  end
end
