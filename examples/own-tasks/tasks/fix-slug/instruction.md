`slugify` in `/app/slug.py` turns a title into a URL slug.

It mishandles whitespace and punctuation:

- `slugify("Hello   World")` returns `hello---world`; it should return `hello-world`.
- `slugify("  Hello World  ")` returns `--hello-world--`; it should return `hello-world`.
- `slugify("Hello, World!")` returns `hello,-world!`; it should return `hello-world`.

Fix `slugify` so that a slug contains only lowercase letters and digits, with single hyphens
between words and none at either end. Keep the existing behaviour for simple titles.
