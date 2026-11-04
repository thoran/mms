# test/fixtures

Trimmed from NEMWEB's DispatchIS reports:

- `PUBLIC_DISPATCHIS_202610281940_0000000545378883.CSV`, and the same zipped, from Reports/Current/DispatchIS_Reports.
- `PUBLIC_DISPATCHIS_20261026_trimmed.zip`, the first two zips in Reports/Archive/DispatchIS_Reports/PUBLIC_DISPATCHIS_20261026.zip, a zip of zips.

Each CSV keeps its header, every I row, every D row of DISPATCH.PRICE and DISPATCH.REGIONSUM, and the first two D rows of any other table. Its trailer is recounted to match, the one value changed. Line endings are CRLF, as published.
