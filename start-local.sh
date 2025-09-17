#!/bin/bash

echo "=== Step 1: Clean BOM / illegal characters in config files ==="
for f in next.config.js package.json package-lock.json tailwind.config.js postcss.config.js; do
    if [ -f "$f" ]; then
        iconv -c -f UTF-8 -t UTF-8 "$f" > "$f.tmp" && mv "$f.tmp" "$f"
        echo "Cleaned $f"
    fi
done

echo "=== Step 2: Clean BOM / illegal characters in src/app files ==="
find src/app -type f \( -name "*.js" -o -name "*.ts" -o -name "*.css" -o -name "*.json" \) | while read file; do
    iconv -c -f UTF-8 -t UTF-8 "$file" > "$file.tmp" && mv "$file.tmp" "$file"
    echo "Cleaned $file"
done

echo "=== Step 3: Remove old build and dependencies ==="
rm -rf .next node_modules package-lock.json
echo "Removed .next, node_modules, and package-lock.json"

echo "=== Step 4: Install dependencies ==="
npm install

if [ $? -ne 0 ]; then
    echo "npm install failed. Fix errors above and try again."
    exit 1
fi

echo "=== Step 5: Build the project ==="
npm run build

if [ $? -ne 0 ]; then
    echo "Build failed. Fix errors above and try again."
    exit 1
fi

echo "=== Step 6: Start the server ==="
npm run start
