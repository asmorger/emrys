# Finding: a rename cannot change the sentence of a passing specification before the code

Date: 2026-12-13
Found by: agent (Claude Code, Fable 5.2)
During: the brief one-meaning-for-each-command-name, skill emrys-specify, step 5
About: skill
Status: open

## What happened
The brief renames ten commands. About 83 sentences of passing
specifications name an old command. Step 5 of the skill emrys-specify
says: "change the sentence now, and add an example that fails under the
old meaning. Confirm that it fails before the code changes, or mark it
as pending." A sentence with the new name has a body that runs the old
name, so the sentence is false until the code changes. To mark 83
specifications as pending removes their checks from the main branch
until the implementation merges.

Also, the brief has one feature, usage, and the sentences are in 18
features. The page of pending specifications shows only usage.

## What you expected
A route for a change that gives no sentence a new meaning, and only a
new name: the Product Owner reads each change before "specified", and
the passing specifications stay as they are until the code.

## What you did then
Did not change the 83 sentences in the planning. Wrote a section
"Changed sentences" in Part 2 of the brief: one rule for each renamed
command, and each sentence that changes more than a name, old and new.
The implementation changes each sentence in the commit of its body.
`emrys brief check` accepts the section.

## Proposed change to the design
In the skill emrys-specify, step 5: when a change only renames a word
of a sentence, list the rule and each exception in Part 2, and change
the sentence in the implementation, with its body. `AGENTS.md` says the
same of a rename by the architect: "List each specification sentence
that it changes for the Product Owner".

## Added on 2026-12-13
The removal of `brief status` moved one behavior to `brief advance`,
so one pending specification is in the feature advance. `emrys brief
pending` and `emrys feature pending usage` do not show it: a brief has
one feature. The agent showed it to the Product Owner by hand.
