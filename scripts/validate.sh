#!/bin/bash
# 用法: bash scripts/validate.sh <version_dir> [--mode ...] [--draft] [--allow-derived]
set -e
exec python3 -B "$(dirname "$0")/delivery.py" "$@"
