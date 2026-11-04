# MMS/Header.rb
# MMS::Header

class MMS
  # A file's first C row, as C,<system>,<report>,<from>,<to>,<date>,<time>,<id>,<report>,<id>; the trailing pair is kept as fields only, its meaning not being documented where it could be checked.
  class Header
    attr_reader :fields

    def system
      @fields[1]
    end

    def report
      @fields[2]
    end

    def from
      @fields[3]
    end

    def to
      @fields[4]
    end

    def published_at
      @published_at ||= Types.time("#{@fields[5]} #{@fields[6]}")
    end

    def id
      @fields[7]
    end

    private

    def initialize(fields)
      @fields = fields
    end
  end
end
