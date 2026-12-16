#!/bin/sh
# Master End-to-End Qualification Gate (M0 through M9) for Omega Commons
# Fail-closed: unconditionally requires docs/evidence/SHA256SUMS.txt, zinga, and Evidentia binaries.
set -eu
cd "$(dirname "$0")/.."

arch=${1:-native}
if [ "$arch" = native ]; then
  case "$(uname -sm)" in
    'Darwin arm64') arch=a64macos ;;
    'Linux aarch64') arch=a64linux ;;
    *) echo "Unsupported host" >&2; exit 64 ;;
  esac
fi

# Mandatory dependency fail-closed checks (M9 exit condition 8)
if [ ! -f docs/evidence/SHA256SUMS.txt ]; then
  echo "FAIL: mandatory docs/evidence/SHA256SUMS.txt is missing" >&2
  exit 68
fi
if ! command -v zinga >/dev/null 2>&1; then
  echo "FAIL: mandatory zinga binary not found in PATH" >&2
  exit 69
fi
if ! command -v evidentia_kernel_v2 >/dev/null 2>&1 || ! command -v evidentia_store >/dev/null 2>&1; then
  echo "FAIL: mandatory evidentia_kernel_v2/evidentia_store binaries not found in PATH" >&2
  exit 69
fi

echo "============================================================"
echo "OMEGA COMMONS MASTER QUALIFICATION GATE (M0..M9) arch=$arch"
echo "============================================================"

sh scripts/gate_m0.sh "$arch"
sh scripts/gate_m1.sh "$arch"
sh scripts/gate_m2.sh "$arch"
sh scripts/gate_m3.sh "$arch"
sh scripts/gate_m4.sh "$arch"
sh scripts/gate_m5.sh "$arch"
sh scripts/gate_m6.sh "$arch"
sh scripts/gate_m7.sh "$arch"
sh scripts/gate_m8.sh "$arch"
sh scripts/gate_m9.sh "$arch"

shasum -a 256 -c docs/evidence/SHA256SUMS.txt >/dev/null
echo "SHA256SUMS VERIFY PASS (mandatory)"

echo "============================================================"
echo "OMEGA COMMONS ALL-GATES PASS arch=$arch milestones=10/10"
echo "============================================================"
