# MMS/Report.rb
# MMS::Report

require 'dsv'

class MMS
  # One CSV: a C header row, then per table an I row and its D rows, then a C trailer counting every row, itself included. The one piece of state is the table in force, set by each I row.
  class Report
    include Enumerable

    TRAILER = 'END OF REPORT'

    attr_reader :name

    # Each D row as a record of the table in force. The trailer's count is checked once the last row is read, so a truncated file raises after yielding what it held.
    def each(&block)
      return to_enum(:each) unless block
      @table, @rows_read, @trailer_count = nil, 0, nil
      DSV.each(@io, as_array: true){|fields| dispatch(fields, &block)}
      check_trailer
      @row_count = @rows_read
    end

    # The first row, read alone, so that asking for it doesn't read the rest.
    def header
      @header ||= (
        @io.rewind
        line = @io.gets
        @io.rewind
        Header.new(DSV.parse_line(line))
      )
    end

    # The rows in the file, as the trailer counts them, once they have all been read.
    def row_count
      tables unless @row_count
      @row_count
    end

    # The report's records, under each table's key.
    def tables
      @tables ||= each_with_object({}){|record, tables| (tables[record.table.key] ||= []) << record}
    end

    def [](key)
      tables[key]
    end

    private

    def initialize(name, io)
      @name, @io = name, io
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
