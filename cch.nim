# CCH - Command Cache

# cch is a utility tool that stores temporarely the output of a command in a cache file. I.E:
# `cat multined-text.txt | cch -a | sort | uniq >> no-copies.txt`
# `echo "Before: $(cch -p) \n After: $(cat no-copies.txt)`

# In this example, cch will store `cat` output and return its own output to keep the stream going on.
# It can be useful when you're working with a large pipeline of commands, and want store a temporary state of the stream for debugging purposes.

# Cache file location: By default `/tmp/cch-cache.jsonl`, but it can be changed in source code.
# `cch -a [INPUT]`: Adds content to cache. If INPUT is empty, reads from standard input (stdin)
# `cch -p`: Read and remove (pop) content from cache. If cache is empty or not exists, returns empty ("")

# Feel free to clone and modify this code if you want. The world would be better all code were open-source. So i'll do my part.

# Designed by:
# BitKarMage at 01-01-2027 (Happy new year!)

import std/cmdline
import std/terminal
import std/syncio
import std/json
import std/[strformat, strutils]

type Op = enum
  add, pop, unknown

const tempFileLocation: string = "/tmp/cch-cache.jsonl";
const helpFlag: array[2, string] = [ "-h", "--help" ];
const addFlag: array[2, string] = [ "-a", "--add" ];
const popFlag: array[2, string] = [ "-p" , "--pop" ];
let args: seq[string] = commandLineParams();

# Prints the usage of program: Inpired by (stoled from) `cat --help`
proc usage(): void = 
  echo "Usage: cch [OPTIONS]... [INPUT]...";
  echo "Handle content on cache file.\n";
  echo "When INPUT is empty, reads standard input (stdin).";
  stdout.styledWriteLine(styleBright, "    -p, --pop", resetStyle, "        Pop content from cache file.");
  stdout.styledWriteLine(styleBright, "    -a, --add", resetStyle, "        Push content to cache file.");
  stdout.styledWriteLine(styleBright, "    -h, --help", resetStyle, "       Prints usage.");


if args.len == 0:
  usage();
  quit(QuitFailure);

if args[0] in helpFlag:
  usage();
  quit(QuitSuccess);


let inputStream: string = (
  if args.len >= 2: # If content came from args (cch -a "Some stuff")
    args[1];
  elif not stdin.isatty(): # Checks if content came from pipe operator
    stdin.readAll();
  else: # This generally means that the operator is pop, but if someone tries to `cch -a`, it will store "" at cache
    ""
);

let op: Op = (
  if args[0] in addFlag:
    add;
  elif args[0] in popFlag:
    pop;
  else:
    unknown;
);

if op == unknown:
  echo fmt"Unknown option: '{args[0]}'. Try '--help' (-h) to read all options."
  quit(QuitFailure);

if op == add:
  let content = %*{
      "response": inputStream 
  };
  writeFile(tempFileLocation, $content & "\n");
  echo inputStream;

if op == pop:
  var raw: string = readFile(tempFileLocation).strip();
  if raw.len > 0:
    let jsonContent = parseJson(raw);
    echo jsonContent["response"].getStr();
  else:
    echo ""


if op == pop:
  writeFile(tempFileLocation, ""); # Clear all content after pop.
