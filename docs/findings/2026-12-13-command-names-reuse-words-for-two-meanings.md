# Finding: the names of the commands reuse a word for two meanings

Date: 2026-12-13
Found by: agent (Claude Code, Fable 5.2), on the request of Andrew Morger
During: a review of the names, outside an increment
About: command
Status: open

## What happened
Andrew Morger asked for a review of the commands and the words of the
domain: is there one theme, and would a person or an agent guess a name
correctly? The agent read the list of `emrys` with no arguments, the help
of 15 commands, `tools/settings.env` and `docs/feature-map.yml`.

The theme holds: `emrys <artifact> <verb>`, one group for each artifact,
and a small set of verbs. It breaks in these places.

Commands:

1. `pending` reads in one group and writes in the other. `emrys feature
   pending` prints. `emrys brief pending` writes into the brief.
2. Two commands move the status of a brief. `emrys brief status` reads
   like a question, and it changes the file, with no `--by`. `emrys brief
   advance` is the route of `AGENTS.md`. No skill names `brief status`.
   See also the finding `2026-12-02-brief-status-changes-the-text`.
3. `check` has two meanings. By their help, `brief check`, `map check`,
   `record check` and `spec check` read files. `feature check` compares
   the results of the tests with the map. The help of `emrys ready`,
   "Check the conditions of the repository", does not say how it differs
   from `emrys check`.
4. `install` has two meanings. `emrys install` writes the skills, and not
   emrys: the help of `emrys uninstall` must say "emrys itself stays
   installed". `emrys stack install` installs the tools of a stack.
5. `<level>` has two sets of values. For `record new`: product, engine,
   client, area, feature. For `foundation new`: project, or a stack.
6. The verbs have gaps. `stack add` is the one creation that is not
   `new`. `map render` is the one listing that is not `list`. There is no
   `brief list` and no `record list`.
7. `report` has two meanings: `feature report` is the output of a test
   tool, and `cycle report` is a page for people outside git. `cycle` is
   a group with one command.
8. One word has three forms: the group `spec`, the verb `feature specs`,
   and "specification" in the text.
9. `<name>` and `<slug>` name the same thing, lower case words with
   hyphens that become a file name: `brief new <name>`, and `finding new
   <slug>`, `record new <slug>`, `discovery new <slug>`. `emrys context
   <name>` takes a brief name or a feature id.
10. `record new <level> <slug> [id]` puts the id of the feature or of the
    area last, after the slug, and only for two levels.

Words of the domain:

11. `accepted` has three meanings: a status of a brief, the status of a
    record, and what the Product Owner does to the result after the
    merge. `AGENTS.md` must say that a fast-forward "does not accept a
    record".
12. `horizon` has two axes. `now`, `next` and `later` are an order, and
    `shipped` is a state. A feature that is merged and waits for a real
    use stays at `now`, with a feature in work: on this date, the three
    features at `now` are all merged, and the map cannot say so.
13. The names of the steps and of the statuses do not match. The steps
    are brief, plan, specify, implement, close. The statuses are draft,
    proposed, accepted, specified. Only "specify" and `specified` match.

Not checked: whether `emrys check` runs `feature check`, and whether a
finding or a discovery note has a command that changes its status.

## What you expected
One meaning for each word, so that a person or an agent who learned a
verb in one group can use it in the next group with no surprise.

## What you did then
Reported the list to Andrew Morger, and changed nothing. A rename changes
specification sentences in more than one feature: by `AGENTS.md`, "What
this process does not cover", it is a change by the architect on the
explicit word of the Product Owner, on its own branch.

## Proposed change to the design
Each line is a proposal. A person decides which to take.

1. `emrys feature specs <feature> --pending` for the print, and a verb
   that says it writes for the brief, for example `emrys brief sync`.
2. Remove `emrys brief status`, or make it print the status.
3. `emrys feature verify` or `emrys feature results`, and a help line of
   `emrys ready` that names its difference from `emrys check`.
4. `emrys skills install` and `emrys skills remove`.
5. `<stack>` in the form of `foundation new`, with `project` as a value.
6. `stack new`, `map list`, `brief list`, `record list`.
7. A second verb for one of the two reports.
8. One form of "spec" for the group and the verb.
9. One of `<name>` and `<slug>` for each file name of an artifact.
10. `emrys record new feature <id> <slug>`.
11. Another word for the status `accepted` of a brief, for example
    `planned`, which also matches the skill emrys-plan.
12. A state of a feature apart from its horizon, or a value such as
    `merged` between `now` and `shipped`.
13. Follows from 11, in part.

## Added on 2026-12-13
The brief one-meaning-for-each-command-name took the proposals 1 to 10,
and "report" and "spec" of 7 and 8: engine record 0042, and feature
record usage/0002. Of proposal 6, `stack new` and `map list` are done,
and `brief list` and `record list` are not: a new command is not a
rename. The proposals 11, 12 and 13, the words of the domain, stay
open. Andrew Morger, 2026-12-13, let the two non-goals of the brief
expire, and this finding keeps them.
