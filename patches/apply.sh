#!/bin/sh
# Apply the portability patches to the pristine upstream submodule.
#
# Copyright (c) 2026 Simon Peter
#
# SPDX-License-Identifier: BSD-2-Clause
#
# Usage: run from the repository root, or with the repository root as the
# current working directory. A fresh `git submodule update --init --recursive`
# restores the pristine submodule; this script then replays our patches.
set -e

cd "$(dirname "$0")/.."

git submodule update --init --recursive

cd upstream
for p in ../patches/*.patch; do
  if git apply --reverse --check "$p" >/dev/null 2>&1; then
    echo "already applied: $(basename "$p")"
  elif git apply --check "$p" >/dev/null 2>&1; then
    git apply "$p"
    echo "applied: $(basename "$p")"
  else
    echo "error: $p does not apply cleanly" >&2
    exit 1
  fi
done