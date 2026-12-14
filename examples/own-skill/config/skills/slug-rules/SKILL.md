---
name: slug-rules
description: Rules for URL slugs. Use when writing or fixing code that turns a title into a URL slug.
---

A URL slug follows these rules:

1. Only lowercase ASCII letters and digits, joined by single hyphens.
2. No hyphen at the start or the end.
3. Runs of whitespace or punctuation become one hyphen, never several.

Before finishing, run the existing tests, then try a title with repeated spaces,
one with leading and trailing spaces, and one with punctuation.
