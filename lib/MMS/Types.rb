# MMS/Types.rb
# MMS::Types

class MMS
  # A field's String as the type it holds.
  module Types
    # Times in MMS files are market time, AEST, which has no daylight saving.
    MARKET_TIME = '+10:00'

    class << self
      # 'YYYY/MM/DD HH:MM:SS', taken apart by position rather than by Time.strptime, which is several times slower.
      def time(value)
        ::Time.new(value[0, 4].to_i, value[5, 2].to_i, value[8, 2].to_i, value[11, 2].to_i, value[14, 2].to_i, value[17, 2].to_i, MARKET_TIME)
      end
    end
  end
end
