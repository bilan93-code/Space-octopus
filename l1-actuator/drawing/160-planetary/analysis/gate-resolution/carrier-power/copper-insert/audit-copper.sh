#!/usr/bin/env bash
set -eu
runmat_root=${1:?Supply the absolute path of the installed RunMat source tree}
test -f "$runmat_root/crates/runmat-circuit/Cargo.toml"
case "$runmat_root" in *'"'*|*'\'*) exit 2;; esac
audit_tmp=$(mktemp -d)
trap 'rm -f "$audit_tmp/src/main.rs" "$audit_tmp/Cargo.toml" "$audit_tmp/Cargo.lock"; rmdir "$audit_tmp/src" "$audit_tmp" 2>/dev/null || true' EXIT
mkdir -p "$audit_tmp/src"
cp audit_metal.rs "$audit_tmp/src/main.rs"
cat > "$audit_tmp/Cargo.toml" <<TOML
[package]
name = "runmat-coin-clearance"
version = "0.1.0"
edition = "2021"
[dependencies]
runmat-circuit = { path = "$runmat_root/crates/runmat-circuit" }
TOML
CARGO_TARGET_DIR=${CARGO_TARGET_DIR:-"${TMPDIR:-/tmp}/runmat-coin-build"} cargo run --quiet --offline --release --manifest-path "$audit_tmp/Cargo.toml"
