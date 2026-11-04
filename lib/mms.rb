# mms.rb
# MMS

# Description: Read AEMO's MMS C/I/D CSV files, as published on NEMWEB, into records by table.

require 'dsv'

require_relative './MMS/VERSION'
require_relative './MMS/FormatError'
require_relative './MMS/Table'
require_relative './MMS/Record'
require_relative './MMS/Report'
require_relative './MMS/Source'

class MMS
  class << self
    # Every record in the source.
    def each(source, &block)
      return to_enum(:each, source) unless block
      Source.each(source){|io| Report.new(io).each(&block)}
    end
    alias_method :foreach, :each

    # The whole source at once: a table key's records under the key.
    def tables(source)
      each(source).each_with_object({}){|record, tables| (tables[record.table.key] ||= []) << record}
    end
    alias_method :read, :tables
  end
end
