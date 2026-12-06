# Finding: the kit says "engine" and "client", and this repository is one command-line tool

Date: 2026-12-02
Found by: agent (Claude Code, Fable 5.2), in the foundation session
During: foundation, settings and records
About: guidance
Status: done

## What happened
The kit has two stacks by name: the settings `ENGINE_DIR` and
`CLIENT_DIR`, the adapters `engine` and `client`, the record levels
`docs/records/engine` and `docs/records/client`, the "Stacks" lines of a
brief, and the "Contract" between them. This repository has one tool.
It was mapped like this: "engine" is the core, specified by calling
Gleam functions, and "client" is the command line as a person runs it.
The contract comparison is off (`CONTRACT_COMPARE=no`), and a brief
writes "Contract: no".

## What you expected
Names that fit a repository with one stack, or with three.

## What you did then
Kept the kit's names, and wrote the mapping in `AGENTS.md`.

## Proposed change to the design
In the tool, a repository declares its stacks by name, each with an
adapter. A contract belongs to a pair of stacks and is optional. This
goes with the plan for more kinds of work (bug, tech-debt).

## Why it is done
The brief named-stacks, 2026-12-03 (engine record 0020): `STACKS` in the
settings names the stacks of a repository, one or more, each with its
folder, pattern, form of the id and adapter. The levels of a record, the
Stacks lines of a brief and the page of the tests follow them. With no
list, the stacks are engine and client, so this repository keeps its
words. A one-stack repository named go went from `ready` to a closed
brief with no word engine or client. A contract between a pair of named
stacks, which the finding also proposes, is not decided: it waits for a
repository that compares a contract.
