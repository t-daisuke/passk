"""Turn a title into a URL slug."""
import re


def slugify(title):
    """Lowercase the title and join its words with single hyphens.

    >>> slugify("Hello World")
    'hello-world'
    """
    return "-".join(re.findall(r"[a-z0-9]+", title.lower()))
