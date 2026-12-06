# 0004. Files use simplifile, YAML uses yamleam, and a process uses shellout

Status: accepted
Date: 2026-12-02
Level: engine
Superseded by:

## Decision or non-goal
emrys reads and writes files with simplifile, parses YAML with yamleam,
and runs a process such as git with shellout. Before we write code for a
general need, we look for a Gleam library that supports both targets.

## Reason
The person who owns this repository asked for simplifile, and for Gleam
libraries in general. They suggested cymbal for YAML: it only writes
YAML ("Build YAML in Gleam!"; its one function that uses the document is
`encode`), and the Feature Map must be read. Checked on 2026-12-02 with
Gleam 1.19.2, in a scratch project: simplifile 2.7.0, yamleam 1.5.0 and
shellout 1.8.0 build for JavaScript and Erlang, and give the same
results on both for the Feature Map, a map with a syntax fault, a map
with absent fields, a file that does not exist, and `git --version`.
yamleam is pure Gleam, and its errors give a line and a column.
Alternatives: taffy (builds on both, but it brings gleam_json and has an
Erlang-only module), yum (does not resolve with our versions: it needs
gleam_stdlib below 1.0.0), yay (on JavaScript it needs js-yaml, from its
documentation), glaml (a wrapper of an Erlang parser).

## Consequences
The rules of the core stay pure: they get text and give results, and a
thin part at the edge reads files. yamleam is young and has few users,
so one module calls it. The shell script reads the map by lines and is
less strict than a YAML parser, so a map that the script accepts can be
refused: a brief that meets this states it.
