# 0007. A release carries a program of emrys for each system, a single executable of Node, and two install scripts

Status: accepted
Date: 2026-12-12
Level: client
Superseded by:

## Decision or non-goal
Each release also carries one program for each of four systems, macOS on
Apple silicon and on Intel, Windows x64 and Linux x64: the release file of
client record 0002, bundled as CommonJS, put into the official Node binary
of that system as a single executable application of Node 24. Two install
scripts are assets of the same release, `install.sh` and `install.ps1`.
Each one downloads the program for its system with no administrator rights,
puts it in a folder of the person (`~/.local/bin`, or
`%LOCALAPPDATA%\Programs\emrys`), and puts that folder on the path: the
start file of the shell, or the user PATH of Windows. No program is signed
with a paid certificate: the macOS programs have an ad-hoc signature. This
record adds to client records 0002 and 0004, which stay.

## Reason
Brief install-without-node, Andrew Morger, 2026-12-12, from the finding
`po-macs-have-no-node`: the Product Owners do not have Node, and both
installs of nodejs.org ask a Mac for Xcode or for a hand edit of zsh. A
single executable keeps the runtime that the specifications and the release
workflow already prove: Node, with the same bundle. Built from Node 24.22.2
on macOS arm64, it gave the same text as the release file with no Node on
the path, and read the answers of `emrys install` on a terminal. A download
with `curl`
gets no quarantine mark, so Gatekeeper does not check the program, and an
unsigned Windows program runs (brief install-without-node, "Verified
facts"). Alternatives that were rejected: `bun build --compile` and `deno
compile` (a second runtime that no test of emrys runs, and stdin of client
record 0005 not proven on it); a script that installs Node and the release
file (two things to keep, and a wrapper for each shell); a `.pkg` installer
(`/usr/local/bin` belongs to root, so it needs an administrator); paid
signing (a yearly cost, and the install route never shows the dialog that
it removes).

## Consequences
A person with no Node installs emrys with one line in a terminal. Each
program is about the size of Node, 122 MB on macOS arm64 (39 MB
compressed), and not 400 KB. The
release workflow builds the macOS programs on a macOS runner, for
`codesign`. A person who downloads a program in a browser gets the
Gatekeeper block of macOS, or SmartScreen on Windows: the documentation
gives only the scripts. The scripts change a file of the person, the start
file of the shell or the user PATH, and a second install changes nothing
more. What a new window sees on each system is not tested by the gate: the
workflow runs each program on its system, and the first release checks the
install by hand, as client records 0005 and 0006 say.
