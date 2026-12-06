# Finding: a word search of the specifications missed two sentences that the change made wrong

Date: 2026-12-06
Found by: agent (Claude Code, Opus 5.5)
During: brief fast-forward, skill emrys-plan, step 2, found again before the release 0.3.0
About: skill
Status: open

## What happened
The fast-forward added a sixth skill and an option of `brief advance`.
In the plan, `emrys spec search "five skills"` and `emrys spec search
"emrys-close"` found four sentences, and they changed. Two more were
wrong and still passed, so nothing showed them: "uninstall, the skills
folder is empty after the five are removed ..." and "emrys help --json
... the options are --by, which brief advance requires, --all and
--changed ...". The first says "five" with no "skills" after it. The
second lists the options with no word that the change has. Both tests
check by containment, not the whole list. They were found by chance,
while the agent read the specifications of the feature skills for the
documentation.

## What you expected
Step 2 of emrys-plan finds each sentence that the change makes wrong.

## What you did then
Corrected the two sentences on the word of Andrew Morger, 2026-12-06,
and added "--fast-forward" to the check of the second.

## Proposed change to the design
Step 2 of emrys-plan also reads the page of each feature whose behavior
the change touches (`emrys feature specs <feature>`), not only the
result of a word search, and names in "Verified facts" each page that
it read. A count ("five", "three") and a list of options are words to
search for.
