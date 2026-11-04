# MMS/FormatError.rb
# MMS::FormatError

class MMS
  # A file which doesn't keep to the C/I/D format; line is the row at which that was found.
  class FormatError < ::StandardError
    attr_reader :line

    def initialize(message, line)
      @line = line
      super("#{message} (line #{line})")
    end
  end

  # A trailer whose row count isn't the number of rows read, the mark of a truncated or altered file.
  class RowCountMismatch < FormatError
    attr_reader :expected, :actual

    def initialize(expected, actual)
      @expected, @actual = expected, actual
      super("The trailer counts #{expected} rows, and #{actual} were read", actual)
    end
  end
end
