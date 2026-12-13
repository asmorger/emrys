# 0035. The role of a person is a file of their home, and the brief keeps the pending page for a Product Owner

Status: accepted
Date: 2026-12-12
Level: engine
Superseded by:

## Decision or non-goal
The role of a person is a closed set in the core: developer or Product
Owner. emrys reads it from one file of the home of the person,
`~/.config/emrys/role`, through `home`, `read` and `write` of `Files`
(engine record 0024), and `emrys role` writes either role into it. With no
file, the role is developer: the default, which a person can also set. For a Product
Owner, no command starts the gate or the adapter of a stack. The page of
the pending specifications is kept in the brief, in a section
`## Pending specifications` that `emrys brief pending <name>` writes on the
computer of a developer, from the adapters. `emrys feature pending` of a
Product Owner reads that section of the brief in work for the feature. This
record adds to engine records 0011 and 0014.

## Reason
Brief product-owner-without-stack-tools, Andrew Morger, 2026-12-12, from
the finding `ready-runs-the-gate-for-a-product-owner`: a Product Owner has
git and emrys, and no tool of a stack. The role is a fact of the person and
not of the repository (goal 1), so it is not in `tools/settings.env`.
Rejected for the role: an environment variable (a hand edit of a start
file, which the brief install-without-node removed), and a guess from the
tools on the computer (a developer who has not installed them yet looks
like a Product Owner). Rejected for the page: emrys reads the names of the
stubs from the specification files. engine record 0011 says that emrys
knows no language, and here a sentence is on the line after `pending(`,
holds escaped quotes, and one file holds 20 features, so a text form
cannot tell which feature a stub belongs to (brief
product-owner-without-stack-tools, "Verified facts"). The page that the
adapters give is the page that the Product Owner judges today, word for
word (row 3).

## Consequences
A Product Owner sets the role one time on each computer. A developer can
write "developer" to say so explicitly, and a later default of emrys does
not change that person. The page in the
brief is as new as its last `emrys brief pending`: the skills emrys-specify
and emrys-fast-forward run it last, after `tools/precommit`. A team with a
second kind of work keeps the same role, because the role names no status.
A command that needs a tool, for a Product Owner, is a refusal and not a
fault of the repository. The brief is deleted at the close, and the page
with it.
