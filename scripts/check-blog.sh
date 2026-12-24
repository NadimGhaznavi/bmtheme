#!/usr/bin/env bash
# Exercise the theme in a temporary Jekyll site without modifying a consumer.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -R _example/. _includes _layouts assets "$work/"
cd "$work"
jekyll build
expect() {
  grep -Fq "$2" "$1" || { echo "Missing $2 in $1" >&2; exit 1; }
}
count() {
  local actual
  actual=$(grep -Fo "$2" "$1" | wc -l || true)
  [[ "$actual" -eq "$3" ]] || { echo "Expected $3 occurrences of $2 in $1, found $actual" >&2; exit 1; }
}
home=_site/index.html
post=_site/journal/2025/12/22/snow.html
translation=_site/es/nieve/index.html
count "$home" 'class="month"' 2
count "$home" '<article>' 3
count _site/es/index.html '<article>' 1
expect "$home" 'December 2025'
expect "$home" 'November 2025'
expect "$post" 'December 22, 2025</time>'
expect "$post" 'href="/notes/es/nieve/"'
expect "$translation" 'href="/notes/journal/2025/12/22/snow.html"'
expect "$translation" '22 de diciembre de 2025</time>'
expect "$translation" '23 de diciembre de 2025</time>'
expect "$translation" 'href="/notes/es/tags.html#field-notes"'
expect "$translation" 'href="/notes/es/categories.html#journal"'
expect _site/es/tags.html 'Apuntes de campo <small>(1)'
expect _site/es/categories.html 'Diario <small>(1)'
expect _site/tags.html 'Field Notes <small>(3)'
expect _site/categories.html 'journal <small>(3)'
count _site/guide.html 'class="published"' 0
count _site/guide.html 'class="chips"' 0
jekyll build --config _config.yml,_paginate.yml --destination _paginated
second=_paginated/page2/index.html
count "$second" 'hreflang="en"' 1
count "$second" 'class="month"' 1
expect "$second" 'December 2025'
expect "$second" 'Thin ice'
expect "$second" 'rel="prev"'
expect "$second" 'rel="next"'
echo "Blog checks passed"
