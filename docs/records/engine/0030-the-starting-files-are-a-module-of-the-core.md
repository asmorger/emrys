# 0030. The starting files of a root are a module of the core

Status: accepted
Date: 2026-12-07
Level: engine
Superseded by:

## Decision or non-goal
The texts that `emrys init` writes, the three templates of `templates/`,
a feature map with no feature, and a `tools/settings.env` with each
setting explained, are constants of a Gleam module of the core, which a
tool of this repository writes from the files of this repository, as
`node tools/skills` writes the skills (engine record 0024). A unit test
fails when the module and the files differ. `emrys init` writes only the
files of the process: no adapter, gate, record of a stack, specification
or architecture model, which stay the technical foundation that a person
supplies (engine record 0011).

## Reason
Andrew Morger, 2026-12-07: a folder `samples/` of example projects, each
one a root of emrys, and each one needs the same starting files. Today a
person copies the templates from the emrys repository by hand (page
"Getting started"), and the package of npm is one file (client record
0002), so it has no folder of templates to copy from. The templates of
this repository stay the one home of their text: the module is a copy
that a test checks. Alternatives that were rejected: a folder of
templates in the package (a second file to ship and to find at run
time), and a template of the foundation for each language (emrys knows
no language, engine record 0011).

## Consequences
A change of a template is two steps: the file, then the tool; the test
names the step when it is missing. A team that changed its templates
keeps them: `emrys init` does not write over a file that exists. The
settings file that `emrys init` writes is a second text of the settings
next to the page Settings of the site, and the test that compares the
module with this repository does not cover the site.
