# About Hammer

This pair of tiny programs is a workaround I constructed because of the lack of civilized binary file I/O in VBScript. Compiled into .com executables, it's small enough to be embedded in a script without drastically increasing the size of the script.\
While ADODB.Stream exists, it isn't available everywhere and its binary mode is hard to work with.

## Usage

Both `HAMMER.COM` (.hex to .bin) and `UNHAMMER.COM` (.bin to .hex) read whatever you put in the command line and interpret it as the input file path, which means you don't need to put quotes around the parameter.\
The .hex file format produced by Unhammer and read by Hammer should have an even number of uppercase hexadecimal characters forming big-endian pairs without any line endings (including the end of the file), spaces or any other separators. Invalid formatting of input will cause corrupted output.\
The .bin files can be of any format. Unhammer doesn't require the .bin extension, but Hammer uses it for its output.\
Since the converters read the entire command as the input path, they deduce the output path by changing the end of the filename (and they do it the most dumb way possible to keep the compiled code size low), so providing input files with a three-letter extension is recommended.
