#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/.agents/skills"
GLOBAL_SKILLS_DIR="$HOME/.gemini/config/skills"

mkdir -p "$GLOBAL_SKILLS_DIR"
cp -R "$SOURCE_DIR"/* "$GLOBAL_SKILLS_DIR"/

COUNT=$(find "$SOURCE_DIR" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')
echo "✅ ติดตั้ง Skills ทั้งหมด $COUNT รายการ ลงใน Global Skills เรียบร้อยแล้ว!"
echo "📂 ตำแหน่ง: $GLOBAL_SKILLS_DIR"
