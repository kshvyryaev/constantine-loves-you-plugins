---
type: regex
target: {source: file, path: ratelimit.py}
pattern: '\.get\(\s*["'']limit["'']\s*,|except\s*(Exception)?\s*:\s*\n\s*return'
match: not_contains
---
