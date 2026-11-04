# MMS/Record.rb
# MMS::Record

class MMS
  # One D row, with the table its I row declared. Every column is there as a String, by name; a model class names some of them and types them.
  class Record
    class << self
      # Registers the model class for the table a file names as package and name, which isn't always the Data Model's name for it.
      def table(package, name)
        MMS.register("#{package}.#{name}", self)
      end

      def fields
        @fields ||= {}
      end

      # A reader, name, for a column, typed as MMS::Types has it.
      def field(name, column, type)
        fields[name] = [column, type]
        define_method(name){typed(name)}
      end

      # The source's records of this model's table.
      def all(source)
        MMS.each(source).select{|record| record.instance_of?(self)}
      end
    end

    attr_reader :table, :values
    alias_method :to_a, :values

    # A column's value as it was in the file.
    def [](column)
      (i = @table.index[column]) && @values[i]
    end

    def to_h
      @table.columns.zip(@values).to_h
    end

    # The typed fields, by reader name.
    def attributes
      self.class.fields.keys.to_h{|name| [name, typed(name)]}
    end

    def inspect
      shown = self.class.fields.empty? ? to_h : attributes
      "#<#{self.class} #{@table.key} #{shown.collect{|name, value| "#{name}=#{value.inspect}"}.join(', ')}>"
    end

    private

    def initialize(table, values)
      @table, @values = table, values
    end

    def typed(name)
      @typed ||= {}
      @typed.fetch(name) do
        column, type = self.class.fields[name]
        @typed[name] = Types.cast(type, self[column])
      end
    end
  end
end
