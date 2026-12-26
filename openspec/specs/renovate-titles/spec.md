# renovate-titles Specification

## Purpose

The release that an update of a base image gives, so that a consumer who pins a release tag gets the image.

## Requirements

### Requirement: The Releases table names the dependency commit that releases

The `Releases` table of `README.md` SHALL have a row that states a `fix(deps)` update of an image under `k8s/bases/` gives the next patch version.

#### Scenario: The README passes the private-data guard

- **WHEN** I run `../github-workflows/scripts/private-data-scan.sh dir .` after I add the row
- **THEN** the command exits with status 0 and reports no finding
