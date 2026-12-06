# Finding: advance asks for a record for a change of the model

Date: 2026-12-03
Found by: Claude Code (Opus 5.5), in the plan of brief close-knows-the-model
During: Plan skill
About: command
Status: done

## What happened
The template and the Plan skill say "Architecture: yes" when a change
needs a new engine or client record, "or changes the architecture model
in `docs/architecture/`". But `stet brief advance` refuses "specified"
when "Architecture" is yes and the planning adds no engine or client
record (`app/src/stet/brief_advance.gleam`, `records_accepted`). A
change that alters only the model, with yes, must write a record that
it may not need. Row 5 of the brief (a yes with nothing behind it is
not a fault at close) cannot happen in the normal flow, because advance
stops it before.

## What you expected
That a change of the model in the planning branch counts as the shape
that the architect accepts, as a record does.

## What you did then
Wrote it as a risk of the brief close-knows-the-model, and left
advance as it is: it is a decision of the Product Owner.

Andrew Morger chose option B (2026-12-03): advance stays as it is, and
the kit says that a change of the model needs a record of its reason.
The record is where the architect says yes; a change of the model has
no status of its own. The template and the Plan skill say it now. A
change that is only cosmetic can become an exception later, if the cost
shows in practice.

## Proposed change to the design
A later brief on `advance`: at "specified", a change of `docs/architecture/`
in the planning branch satisfies "Architecture: yes", as a record does.
Or the template stops saying that a change of the model alone is a yes.
