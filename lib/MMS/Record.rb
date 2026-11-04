# MMS/Record.rb
# MMS::Record

class MMS
  # One D row, with the table its I row declared. Every column is there as a String, by name.
  class Record
    attr_reader :table, :values
    alias_method :to_a, :values

    # A column's value as it was in the file.
    def [](column)
      (i = @table.index[column]) && @values[i]
    end

    def to_h
      @table.columns.zip(@values).to_h
    end

    def inspect
      "#<#{self.class} #{@table.key} #{to_h.collect{|name, value| "#{name}=#{value.inspect}"}.join(', ')}>"
    end

    private

    def initialize(table, values)
      @table, @values = table, values
    end
  end
end
