#!/bin/bash
set -e

echo "=== Step 1: Find and fix line endings + encoding ==="

# Files we care about
FILES_TO_CLEAN=$(find src -type f \( -name "*.js" -o -name "*.ts" -o -name "*.tsx" -o -name "*.css" -o -name "*.json" \) ; \
                 echo "globals.css postcss.config.js tailwind.config.js package.json next.config.js")

for file in $FILES_TO_CLEAN; do
  if [ -f "$file" ]; then
    echo "Cleaning: $file"

    # 1) Remove Windows CRLF line endings → LF only
    sed -i 's/\r$//' "$file"

    # 2) Re-save as UTF-8 without BOM
    iconv -f UTF-8 -t UTF-8 "$file" -o "$file.tmp" && mv "$file.tmp" "$file"
  fi
done

echo "=== Step 2: Verify key files ==="
file src/app/globals.css || echo "globals.css not found"
file postcss.config.js || echo "postcss.config.js not found"
file tailwind.config.js || echo "tailwind.config.js not found"

echo "=== Step 3: Clean Next.js cache ==="
rm -rf .next
echo ".next cache cleared"

echo "=== Step 4: Reinstall dependencies ==="
rm -rf node_modules package-lock.json
npm install

echo "=== Step 5: Rebuild project ==="
npm run build

echo "=== DONE ==="
