## ADDED Requirements

### Requirement: The k8s preset gives a base image update the fix prefix

The preset `renovate/k8s.json` SHALL set `commitMessagePrefix` to `fix(deps):` in a package rule that matches each file under `k8s/bases/`, and SHALL group the Docker minor, patch and digest updates of that folder as `k8s base images`.

#### Scenario: The preset passes the Renovate config validator

- **WHEN** I run `renovate-config-validator renovate/k8s.json`
- **THEN** the validator exits with status 0, prints no error for the file, and `tests/test-renovate-presets.sh` exits with status 0

### Requirement: The Releases table names the dependency commit that releases

The `Releases` table of `README.md` SHALL have a row that states a `fix(deps)` update of an image under `k8s/bases/` gives the next patch version.

#### Scenario: The README passes the private-data guard

- **WHEN** I run `scripts/private-data-scan.sh dir .` after I add the row
- **THEN** the command exits with status 0 and reports no finding

### Requirement: Pending a person after the merge

The next Renovate update of an image under `k8s/bases/` after the merge SHALL open a pull request whose title starts with `fix(deps):`, and the release that follows SHALL hold the new image pin.

#### Scenario: The next update pull request releases

- **WHEN** Renovate opens the next update pull request of an image under `k8s/bases/` after the merge to `main`
- **THEN** the live check `Semantic PR title` passes with a title that starts with `fix(deps):`, and the release tag that follows holds the new image pin
