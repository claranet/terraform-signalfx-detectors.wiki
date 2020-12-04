#!/bin/bash
sed -Ei 's/([0-9A-Za-z_-]+\]\([^#|^http][0-9A-Za-z_-]*)/\1.md/g' *
find . -name \*.md -exec markdown-link-check -q {} \;
echo git checkout .
