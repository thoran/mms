# mms.rb
# MMS

# Description: Read AEMO's MMS C/I/D CSV files, as published on NEMWEB, zipped or not, into records typed by table.

require 'dsv'

require_relative './MMS/VERSION'
require_relative './MMS/FormatError'
require_relative './MMS/Types'
require_relative './MMS/Table'
require_relative './MMS/Record'
require_relative './MMS/Header'
require_relative './MMS/Report'
require_relative './MMS/Source'

class MMS
  class << self
    # The model class for each table key which has one; any other table's rows are MMS::Records.
    def registry
      @registry ||= {}
    end

    def register(key, model)
      registry[key] = model
    end

    def model_for(key)
      registry.fetch(key, Record)
    end

    # One report per CSV in the source.
    def reports(source)
      return to_enum(:reports, source) unless block_given?
      Source.each(source){|name, io| yield Report.new(name, io)}
    end

    # Every record in the source, report by report.
    def each(source, &block)
      return to_enum(:each, source) unless block
      reports(source){|report| report.each(&block)}
    end
    alias_method :foreach, :each

    # The whole source at once: a table key's records, across every report, under the key.
    def tables(source)
      each(source).each_with_object({}){|record, tables| (tables[record.table.key] ||= []) << record}
    end
    alias_method :read, :tables
  end
end

# The models register with MMS as they load, so they come after it.
require_relative './MMS/DispatchPrice'
require_relative './MMS/DispatchRegionSum'
require_relative './MMS/TradingPrice'
require_relative './MMS/DispatchUnitScada'
require_relative './MMS/DispatchLoad'
