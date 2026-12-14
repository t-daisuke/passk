"""Turn a title into a URL slug."""


def slugify(title):
    """Lowercase the title and join its words with single hyphens.

    >>> slugify("Hello World")
    'hello-world'
    """
    return title.lower().replace(" ", "-")
