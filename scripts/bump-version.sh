#!/usr/bin/env bash
set -euo pipefail
sed -i "s/^version: .*/version: $1/" pubspec.yaml
