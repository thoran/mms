# test/helper.rb

require 'minitest/autorun'
require 'stringio'
require 'tmpdir'

$LOAD_PATH.unshift(File.expand_path('../lib', __dir__))
require 'mms'

# Trimmed from NEMWEB's reports; see fixtures/README.md.
def fixture(name)
  File.expand_path("fixtures/#{name}", __dir__)
end

FIVE_MINUTE_CSV = fixture('PUBLIC_DISPATCHIS_202610281940_0000000545378883.CSV')
FIVE_MINUTE_ZIP = fixture('PUBLIC_DISPATCHIS_202610281940_0000000545378883.zip')
DAILY_ZIP = fixture('PUBLIC_DISPATCHIS_20261026_trimmed.zip')
TRADINGIS_ZIP = fixture('PUBLIC_TRADINGIS_202610290135_0000000545422686.zip')
DISPATCHSCADA_ZIP = fixture('PUBLIC_DISPATCHSCADA_202610290140_0000000545423316.zip')
P5MIN_ZIP = fixture('PUBLIC_P5MIN_202610290140_20261029013534.zip')
PREDISPATCHIS_ZIP = fixture('PUBLIC_PREDISPATCHIS_202610290200_20261029013208.zip')
DISPATCHLOAD_ZIP = fixture('PUBLIC_ARCHIVE#DISPATCHLOAD#FILE01#202609010000.zip')

def market_time(*parts)
  Time.new(*parts, '+10:00')
end
