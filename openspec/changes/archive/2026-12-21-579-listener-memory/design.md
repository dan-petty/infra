# Design

## Decisions

Each size is halfway between the 7-day maximum of the working set and the value before, rounded up
(the sizing rule of dan-petty/homelab#1756).

## Rejected alternatives

- 40Mi and 136Mi, as #579 asks: they come from the RSS, and 40Mi is 4 % over the working set maximum.
