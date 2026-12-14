# Finding: emrys stack alone is a refusal, and each other group alone is its help

Date: 2026-12-13
Found by: Claude Code (Opus 5.5), with Andrew Morger
During: the brief add-a-known-stack, skill emrys-implement
About: command
Status: open

## What happened
The specification of the brief add-a-known-stack says: "emrys stack with
no words is refused with the form of both, with exit code 2". The code
does that, with a field `alone` of `commands.Group`:

    $ emrys stack
    Use: emrys stack add <name> <template>
    Use: emrys stack install <name>
    (exit code 2)

Each other group alone gives its help as an answer, for example
`emrys brief` lists its commands with exit code 0 (the specification of
the feature usage: "emrys brief, with no other word, gives the same help
as emrys brief --help, with exit code 0").

## What you expected
One rule for a group alone.

## What you did then
Implemented the specification as the Product Owner read it, with the
case `FormsOfGroup` for the group stack and `HelpOfGroup` for the others.

## Proposed change to the design
The Product Owner chooses one rule. If a group alone is its help, the
sentence of stack-templates changes, and the type `Alone` goes away. If a
group alone is a refusal, the sentences of usage change.
