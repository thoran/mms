# MMS/Types.rb
# MMS::Types

require 'bigdecimal'

class MMS
  # A field's String as the type its table's definition names; an empty field is nil, whatever the type.
  module Types
    # Times in MMS files are market time, AEST, which has no daylight saving.
    MARKET_TIME = '+10:00'

    class << self
      def cast(type, value)
        return nil if value.nil? || value.empty?
        send(type, value)
      end

      def string(value)
        value
      end

      def integer(value)
        Integer(value, 10)
      end

      def float(value)
        Float(value)
      end

      def decimal(value)
        BigDecimal(value)
      end

      # 'YYYY/MM/DD HH:MM:SS', taken apart by position rather than by Time.strptime, which is several times slower.
      def time(value)
        ::Time.new(value[0, 4].to_i, value[5, 2].to_i, value[8, 2].to_i, value[11, 2].to_i, value[14, 2].to_i, value[17, 2].to_i, MARKET_TIME)
      end
    end
  end
end
