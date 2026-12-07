# test/fixtures

Trimmed from NEMWEB's reports:

- `PUBLIC_DISPATCHIS_202610281940_0000000545378883.CSV`, and the same zipped, from Reports/Current/DispatchIS_Reports.
- `PUBLIC_DISPATCHIS_20261026_trimmed.zip`, the first two zips in Reports/Archive/DispatchIS_Reports/PUBLIC_DISPATCHIS_20261026.zip, a zip of zips.
- `PUBLIC_TRADINGIS_202610290135_0000000545422686.zip`, from Reports/Current/TradingIS_Reports.
- `PUBLIC_DISPATCHSCADA_202610290140_0000000545423316.zip`, from Reports/Current/Dispatch_SCADA, whole: its one table has a model.
- `PUBLIC_P5MIN_202610290140_20261029013534.zip`, from Reports/Current/P5_Reports.
- `PUBLIC_PREDISPATCHIS_202610290200_20261029013208.zip`, from Reports/Current/PredispatchIS_Reports.
- `PUBLIC_ARCHIVE#DISPATCHLOAD#FILE01#202609010000.zip`, from the MMSDM monthly archive for September 2026, its first ten D rows. Its header row ends in LF, and its trailer in nothing, as published.

Each CSV keeps its header, every I row, every D row of the tables with models, and the first two D rows of any other table. Its trailer is recounted to match, the one value changed. Line endings are CRLF, as published. A zip holds one CSV, under the name it was published with.
