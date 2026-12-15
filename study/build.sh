#!/bin/bash
set -euo pipefail
cargo test -j 2 --locked --lib --test witness --test withdrawals --test decisions --test scope --test mask --quiet >&2
cargo test -j 2 --locked --example nz --quiet >&2
cargo run --profile test -j 2 --locked --quiet --example nz
