# Security policy

## Supported versions

Security fixes go to the latest released version of `apex-io`.

## Reporting a vulnerability

Please do not open a public issue. Report privately through GitHub:
<https://github.com/amin-abouee/apex-io/security/advisories/new>
or by email to amin.abouee@gmail.com.

Include the affected version, a minimal reproduction (the smallest input file that triggers
it) and the impact you see. You will get an acknowledgement within a week and a status
update after triage. Fixes are released as patch versions and credited in the changelog
unless you ask otherwise.

## Scope

The file readers (G2O, TORO, BAL, ROS bags, MCAP, VRS, ASL) parse untrusted input and are
the main attack surface: memory exhaustion, panics and out-of-bounds reads are in scope.
The crate forbids `unsafe` code, and `cargo audit` and `cargo deny` run in CI on every
dependency change.
