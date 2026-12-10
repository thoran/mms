# mms/PROPOSED.md

What is undecided, under a heading for each theme or change. The jobs decided on are in TODO. Not listed in the gemspec, so it does not ship with the gem.

## Reading whole files

How streaming might go, once a file is too large to read whole:

1. MMS::Source hands over a stream which can be opened again, rather than a String: a file by its path, and a zip's entry through rubyzip, which opens a stream for each read. A zip within a zip is read into memory from its compressed bytes, which are small for the daily archives. An IO which can't seek is read whole, as now.
2. MMS::Report#each reads that stream with DSV.each, and #header reads one line from a fresh opening, rather than rewinding.
3. Neither gains anything while dsv's each reads every row before yielding the first. Since every MMS row is one line, mms could instead read a line at a time and have one DSV parse each, rather than calling DSV.parse_line, which makes a DSV for each line.

## The dsv requirement

The gemspecs require dsv ~> 0.12. The tests pass against dsv 0.16 too, so raising the requirement is a choice rather than a fix.
