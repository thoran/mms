# MMS/Table.rb
# MMS::Table

class MMS
  # A table as an I row declares it: package, name, version and columns. The D rows after it are its records.
  class Table
    attr_reader :package, :name, :version, :columns, :index, :model

    def key
      @key ||= "#{@package}.#{@name}"
    end

    def record(values)
      @model.new(self, values)
    end

    private

    def initialize(package, name, version, columns)
      @package, @name, @version, @columns = package, name, version.to_i, columns
      @index = columns.each_with_index.to_h
      @model = MMS.model_for(key)
    end
  end
end
