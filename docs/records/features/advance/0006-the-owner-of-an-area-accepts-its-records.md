# 0006. The owner of an area accepts its records, before "specified"

Status: accepted
Date: 2026-12-06
Level: feature
Feature: advance
Superseded by:

## Decision or non-goal
A record of an area that a planning adds is accepted before "specified"
by the owner of the area that its folder names, or by the Product Owner
when the area has no owner. This holds with or without "Architecture:
yes": the owner, and not the architect, accepts it. A record of a stack
is accepted first, by the architect.

## Reason
Brief area-record-acceptance, Andrew Morger, 2026-12-06. The briefs of an
area are built on its records, as the code is built on the records of a
stack, so the person who decides for the area accepts them. The Product
Owner owns the map and its areas, so they accept when no owner is named.
Rejected: the architect for every record (an area is a part of the
product, not of a stack); the area of the feature of the brief (a brief
can write a decision for another area).

## Consequences
A planning with a proposed record of an area stops before "specified",
and names who accepts. emrys names the person and does not check who
did: `--by` takes any name (feature record map/0002). A map with no
areas asks git nothing more.
