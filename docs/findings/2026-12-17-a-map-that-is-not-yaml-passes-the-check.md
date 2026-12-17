# Finding: a map that emrys cannot read passes the check as an empty map

Date: 2026-12-17
Found by: Claude Code (Fable 5.2), with Andrew Morger
During: the brief templates-fit-a-project, skill emrys-implement
About: command
Status: done

## What happened
`emrys map check` accepts a map that it cannot read. With each of these texts
in `docs/feature-map.yml`, emrys 0.12.1 prints
"ok    docs/feature-map.yml (0 features, 0 now)", with exit code 0:

    features: [
    features: x
    feature: []

The first is not YAML. The second has a text in place of the list. The third
has a typing error in the name of the list.

## What you expected
A fault that says what is wrong, with exit code 1. Only `features: []` is an
empty map.

## What you did then
Recorded this finding. The check of a specification still fails for each id,
because the map has no feature. Since templates-fit-a-project, the example of
a template is the exception: with such a map, it gives a warning only.

## Proposed change to the design
The reading of the map gives a fault for a text that is not YAML, for a map
with no list `features`, and for a list that is not a list.

## Why it is done
The brief `stop-for-a-wrong-map` did it. The reading of the map gives a fault
for a map with no list `features`, and for a feature or an area with no id.
Each command that reads the map stops with that fault. Most faults of YAML
stopped already: the finding named the one that did not, `features: [`.
