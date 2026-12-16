# ADR 0001: Offline only

- Status: Accepted
- Date: 2026-12-14

## Context

PEAK stores private health and fitness data. Users should own that data
completely, and the app should keep working without an account, a
subscription or a connection.

## Decision

PEAK is 100% offline at runtime:

- No backend servers, cloud databases, accounts or subscriptions.
- No analytics, telemetry, ads, crash reporting or paid online APIs.
- All calculations and data processing, including future food photo
  recognition, run on the device with bundled models and data.
- Data leaves the device only when the user explicitly exports it.

This is enforced by automated static checks and a manual device-level test
([../offline-privacy.md](../offline-privacy.md)). The Android release
manifest strips the INTERNET permission.

## Consequences

- No server costs and no dependency on any external service staying online.
- No cloud sync or backup by PEAK itself; device backups are governed by iOS
  (decided with database encryption in Milestone 3).
- Food databases and ML models must be bundled, which increases app size and
  requires licence checks for data and models.
- Packages that need the network cannot be used (see
  [0005-dependency-policy.md](0005-dependency-policy.md)).
