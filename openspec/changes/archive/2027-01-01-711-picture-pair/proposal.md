# Proposal: #711

## Why
`README.md` names its templates in tables. A new reader has no overview of how they work together (#711)

## What Changes
- `docs/assets/parts.mmd` is the text of the picture. `parts-light.png` and `parts-dark.png` are drawn from it, and `parts.sha256` holds its hash.
- `README.md` shows the picture of the theme of the reader after its first paragraphs, with a caption that states the same facts.

The change is documentation and alters no behavior that a consumer observes, so it has no spec delta. It fits one pull request.

## Capabilities
None: no spec changes.

## Impact
`README.md`, `docs/README.md` and the new folder `docs/assets/`. The home page of the docs site and its link preview show the picture.

## Feasibility
- The pin forms, the template areas and the role of Renovate in the picture are those of `README.md`. `tf/modules/README.md` and `ansible/README.md` give the two ways to a cluster. `charts/service-tenant/README.md` lists the namespaces and the limits of a service.
- `devops docs site build --renderer vue --strict` of devops-cli 0.461.0 builds the site with the block. The reusable workflow `pages.yml` builds with devops-cli at `main`.

## Existing Tool Considered
`tools/pair.sh` of dan-petty/technoscaper (MIT) draws the pair, as "Make a picture" of `docs/DESIGN.md` in dan-petty/devops-cli tells. The change adds no tool and deletes no code.
