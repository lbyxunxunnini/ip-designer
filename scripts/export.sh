#!/bin/bash
# 用法: bash scripts/export.sh <project_dir> <version> [--mode ...] [--html]
set -e
exec python3 -B "$(dirname "$0")/export_delivery.py" "$@"
