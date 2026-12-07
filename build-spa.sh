#!/usr/bin/env bash
# Builds the single-page version (hash routes) into dist/. Same source as the Next app.
set -e
rm -rf dist && mkdir -p dist/fonts
cp spa/index.html dist/
cp node_modules/@fontsource-variable/inter/files/inter-latin-wght-normal.woff2 dist/fonts/inter.woff2
cp node_modules/@fontsource-variable/newsreader/files/newsreader-latin-wght-normal.woff2 dist/fonts/newsreader.woff2
npx esbuild spa/main.tsx --bundle --minify --format=iife --target=es2020 --jsx=automatic \
  --define:process.env.NODE_ENV='"production"' \
  --alias:next/link=./spa/link.tsx --alias:next/navigation=./spa/navigation.tsx --alias:@=./src \
  --outfile=dist/app.js --log-level=warning
npx @tailwindcss/cli -i src/app/globals.css -o dist/tw.css --minify 2>&1 | tail -1
cat spa/fonts.css dist/tw.css > dist/app.css && rm dist/tw.css
ls -la dist
