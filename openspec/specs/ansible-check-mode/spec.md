# ansible-check-mode Specification

## Purpose

A check-mode run of a converged host reports no change, so a drift check shows only real drift.

## Requirements

### Requirement: A cache refresh reports no change
A task of the roles `common` and `nvidia` that only refreshes the apt package cache SHALL report no change.

#### Scenario: Check of a converged host with an old cache
- **WHEN** a check-mode run reaches a cache refresh that is due
- **THEN** the task reports no change

### Requirement: The Container Toolkit key is pinned
The role `nvidia` SHALL give `get_url` a SHA-256 checksum for the Container Toolkit signing key.

#### Scenario: The host holds the pinned key
- **WHEN** the file on the host has the checksum
- **THEN** the task sends no request and reports no change

#### Scenario: The download does not match
- **WHEN** a download does not have the checksum
- **THEN** the task fails and writes no file
