# mms/PROPOSED.md

What is undecided, under a heading for each theme or change. The jobs decided on are in TODO. Not listed in the gemspec, so it does not ship with the gem.

## Reading in bounded memory

A source is read whole: MMS::Source reads a file with File.binread and each CSV in a zip into a String, and DSV.each parses every row before yielding the first. September 2026's DISPATCHLOAD monthly archive, 1.1 GB of CSV in 4.9 million rows, took 19 minutes and peaked at 18 GB. Read in bounded memory, MMS.each would peak at a size set by the longest row rather than by the file.

1. Whether a monthly archive is already too large to read whole. README's Limits says streaming waits until a file is.
2. Where the rows come from. dsv 0.20.0 puts a streaming each in 2.0, and asks whether it comes sooner, in 1.x, beside each. mms could wait for it, or, every MMS row being one line, read a line at a time and have one DSV parse each, rather than calling DSV.parse_line, which makes a DSV for each line.
3. How a source is handed over. MMS::Source would hand over a stream which can be opened again, rather than a String: a file by its path, and a zip's entry through rubyzip, which opens a stream for each read. A zip within a zip would be read into memory from its compressed bytes, which are small for the daily archives. An IO which can't seek would be read whole, as now.
4. MMS::Report#header would read one line from a fresh opening, rather than rewinding.
5. MMS.tables and MMS::Report#tables hold every record by design, so only each would be bounded.
6. What is measured: the time and peak memory of reading the same month, against 19 minutes and 18 GB, and whether the daily reports read any slower.

## The dsv requirement

The gemspecs require dsv ~> 0.12. The tests pass against dsv 0.16 too, so raising the requirement is a choice rather than a fix.
