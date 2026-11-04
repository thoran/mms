# MMS/Source.rb
# MMS::Source

require 'stringio'
require 'zip'

class MMS
  # The CSVs in a source, each as a name and an IO of its text: a CSV file, a zip of them, a zip within a zip, or an IO of any of them. A zip is known by its signature, not its name.
  module Source
    ZIP_SIGNATURE = "PK\x03\x04".b

    class << self
      def each(source, &block)
        if source.respond_to?(:read)
          each_in(source.respond_to?(:path) ? source.path : 'IO', source.read, &block)
        else
          each_in(source, ::File.binread(source), &block)
        end
      end

      private

      def each_in(name, data, &block)
        if zip?(data)
          each_entry(data, &block)
        else
          yield name, text(data)
        end
      end

      def each_entry(data, &block)
        Zip::File.open_buffer(StringIO.new(data)) do |zip|
          zip.each do |entry|
            each_in(entry.name, entry.get_input_stream.read, &block) if entry.file?
          end
        end
      end

      def text(data)
        StringIO.new(data.force_encoding(Encoding::UTF_8))
      end

      def zip?(data)
        data.b.start_with?(ZIP_SIGNATURE)
      end
    end
  end
end
