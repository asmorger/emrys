# 0023. The views of the architecture model use the colours of emrys

Status: accepted
Date: 2026-12-03
Level: engine
Superseded by:

## Decision or non-goal
The specification of the architecture model defines two colours, the
ones of the documentation site: `emrys-purple` (#5B4BB7) for the systems
and the containers, and `emrys-gold` (#C8902E) for the actors: the
people and the agent. The
systems outside emrys, git and the tools, are grey. The elements, the
relations and the views do not change.

## Reason
Andrew Morger, 2026-12-03: the site shows live views of the model (engine
record 0022), and they had the default blue of LikeC4 beside the purple
and gold of the site. The gold of the actors is a little darker than the
gold of the site (#D9A441), so that the white text on it stays readable.

## Consequences
A change of colour is a change of the model, and a record keeps its
reason, as for any change of the model. The gate of the model does not
read colours. The local site of the model (`npm run architecture`) has the
same colours as the documentation site.
