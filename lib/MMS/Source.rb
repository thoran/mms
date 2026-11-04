# MMS/Source.rb
# MMS::Source

require 'stringio'

class MMS
  # The CSVs in a source, each as a name and an IO of its text. A source is a CSV file.
  module Source
    class << self
      def each(path)
        yield path, StringIO.new(::File.binread(path).force_encoding(Encoding::UTF_8))
      end
    end
  end
end
