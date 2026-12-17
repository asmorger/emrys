# Finding: a bar in a cell of a row splits the cell, so a row cannot end with a specification whose name has a bar

Date: 2026-12-16
Found by: Claude (Fable 5.2), in Claude Code
During: brief ticket-of-a-feature, skill emrys-close
About: command
Status: open

## What happened
Two specifications of the brief name a line of a table, such as "| Feature | Id | Horizon |". The agent ended two example rows with "(spec: <that name>)". `emrys brief close` answered that each row "has no ending".

emrys split a row at each bar. The bars of the name made more cells, and the last cell was not the ending. The form of Markdown for a bar of the text, a backslash before the bar, was split too.

## What you expected
A row that ends with the name of its specification closes, when the bars of the text are written with a backslash, as Markdown reads them.

## What you did then
The rule of the process says: if a gate is incorrect, correct the gate and record a finding. The agent changed `rows` in `app/src/emrys/document.gleam`: a bar after a backslash is a bar of the text of its cell. One unit test in `specs/test/unit/document_test.gleam` proves it. The change is its own commit on the implementation branch of the brief, and the approval of that implementation names it.

Each reader of a table gets the change: the examples and the verified facts of a brief, the candidates of a discovery note, and the items of a foundation checklist.

## Proposed change to the design
A person decides if the change stays. The skill emrys-close can say: in a row, write each bar of a specification name with a backslash before it.
