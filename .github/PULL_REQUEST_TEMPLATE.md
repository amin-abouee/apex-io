## What and why

<!-- Link the issue (Closes #123). One or two sentences on the user-visible change and the reason. -->

## Scope

- Formats/features touched: <!-- g2o / toro / bal / tum / asl / rosbag / vrs / download / cli -->
- Downstream consumers affected (apex-solver, apex-cv, apex-slam, apex-calibration, apex-model): <!-- none, or what must change there -->

## Breaking?

- [ ] No
- [ ] Yes — migration note added to `CHANGELOG.md` under `[Unreleased]`

## Verification

Tick only what you ran on the final tree (after the last edit or merge).

- [ ] `cargo fmt --all -- --check`
- [ ] `./scripts/check-conventions.sh` (no `unwrap`/`expect`/lint suppression, bins included)
- [ ] `cargo clippy --all-targets --all-features -- -D warnings`
- [ ] `cargo clippy --all-targets --no-default-features -- -D warnings`
- [ ] `cargo test --all-features --release`
- [ ] `cargo +1.95 check --all-targets --all-features` (MSRV)
- [ ] `cargo audit` and `cargo deny check` (when dependencies changed)
- [ ] Parsers: malformed/truncated input returns an error, no panic or unbounded allocation
- [ ] Feature impact checked (`cargo tree -e no-dev`, bins carry `required-features`)
- [ ] Docs updated (rustdoc, README, cookbook) where behavior changed

## Notes for reviewers

<!-- Design choices, trade-offs, follow-ups, anything unusual. -->
