#!/bin/sh
# Master End-to-End Qualification Gate (M0 through M7) for Omega Commons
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

echo "============================================================"
echo "OMEGA COMMONS MASTER QUALIFICATION GATE (M0..M7) arch=$arch"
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

if [ -f docs/evidence/SHA256SUMS.txt ]; then
  shasum -a 256 -c docs/evidence/SHA256SUMS.txt >/dev/null
  echo "SHA256SUMS VERIFY PASS"
fi

echo "============================================================"
echo "OMEGA COMMONS ALL-GATES PASS arch=$arch milestones=9/9"
echo "============================================================"
