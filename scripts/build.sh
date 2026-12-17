#!/bin/sh
# Minimal host build orchestrator for Pure Seeded OM-2 units.
set -eu
cd "$(dirname "$0")/.."

arch=${1:-native}
unit=${2:-spec_gate}

if [ "$arch" = native ]; then
  case "$(uname -sm)" in
    'Darwin arm64') arch=a64macos ;;
    'Linux aarch64') arch=a64linux ;;
    *) echo "Unsupported host $(uname -sm); specify a64macos, a64linux, or x86linux" >&2; exit 64 ;;
  esac
fi

case "$arch" in
  a64macos) compiler=${OMC_MAC:-"$HOME/.local/bin/omc"}; key=macos-sha256 ;;
  a64linux|x86linux) compiler=${OMC:-"$HOME/.local/bin/omc"}; key=omc-sha256 ;;
  *) echo "Unknown target $arch" >&2; exit 64 ;;
esac

expected=$(sed -n "s/^$key //p" omc.lock)
got=$(shasum -a 256 "$compiler" | awk '{print $1}')
if [ -z "$expected" ] || [ "$got" != "$expected" ]; then
  echo "COMPILER PIN MISMATCH for $arch: expected=$expected got=$got" >&2
  exit 69
fi

case "$unit" in
  spec_gate) src_list="src/vendor/sha256_dyn.om src/spec/spec_gate.om" ;;
  shadow_engine) src_list="src/vendor/sha256_dyn.om src/vendor/sha512.om src/vendor/ed25519.om src/vendor/ed_sign.om src/crypto/csprng_sys.om src/shadow/shadow_engine.om" ;;
  federal_engine) src_list="src/vendor/sha256_dyn.om src/vendor/sha512.om src/vendor/ed25519.om src/vendor/ed_sign.om src/crypto/csprng_sys.om src/durable.om src/federal/federal_engine.om" ;;
  settle_stark) src_list="src/vendor/sha256_dyn.om src/crypto/csprng_sys.om src/economy/gl_field.om src/economy/settle_stark.om" ;;
  privacy_budget) src_list="src/vendor/sha256_dyn.om src/vendor/sha512.om src/vendor/ed25519.om src/vendor/ed_sign.om src/crypto/csprng_sys.om src/durable.om src/stats/thresh_bfv.om src/stats/privacy_budget.om" ;;
  sovid_core) src_list="src/vendor/sha256_dyn.om src/vendor/sha512.om src/vendor/ed25519.om src/vendor/ed_sign.om src/crypto/csprng_sys.om src/durable.om src/identity/guardian_recover.om src/identity/sovid_core.om" ;;
  oi_bridge) src_list="src/vendor/sha256_dyn.om src/vendor/sha512.om src/vendor/ed25519.om src/vendor/ed_sign.om src/crypto/csprng_sys.om src/durable.om src/bridge/bazinga_bridge.om src/bridge/oi_bridge.om" ;;
  omega_commons) src_list="src/vendor/sha256_dyn.om src/main.om" ;;
  fork_test) src_list="src/vendor/sha256_dyn.om src/vendor/sha512.om src/vendor/ed25519.om src/vendor/ed_sign.om src/crypto/csprng_sys.om src/durable.om src/stats/thresh_bfv.om src/stats/privacy_budget.om tests/fork.om" ;;
  store_test) src_list="src/crypto/csprng_sys.om src/durable.om tests/store.om" ;;
  *) echo "Unknown unit $unit" >&2; exit 64 ;;
esac

out_dir=${OUT_DIR:-"build/$arch"}
mkdir -p "$out_dir"
stage=$(mktemp -d "$out_dir/build.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT

{
  printf 'om2\n'
  for f in $src_list; do
    sed '/^fn /,$d' "$f"
    printf '\n'
  done
  for f in $src_list; do
    if [ "$unit" = fork_test ] && [ "$f" = src/stats/privacy_budget.om ]; then
      sed '/^fn main /,$d' "$f" | sed -n '/^fn /,$p'
    else
      sed -n '/^fn /,$p' "$f"
    fi
    printf '\n'
  done
} > "$stage/unit.om"

timeout -k 10 60 omega-inspector scan "$stage/unit.om" --strict --json > "$stage/scan.json"

{
  if [ "$arch" != a64linux ]; then
    printf 'target %s\n' "$arch"
  fi
  cat "$stage/unit.om"
} > "$stage/source.om"

timeout -k 10 60 "$compiler" < "$stage/source.om" > "$stage/$unit"
test -s "$stage/$unit"
chmod 755 "$stage/$unit"

if [ "$arch" = a64macos ]; then
  codesign --force --sign - "$stage/$unit"
  codesign --verify --strict "$stage/$unit"
fi

mv "$stage/source.om" "$out_dir/$unit.om"
mv "$stage/scan.json" "$out_dir/$unit.scan.json"
mv "$stage/$unit" "$out_dir/$unit"
echo "BUILD PASS arch=$arch unit=$unit compiler=$got"
