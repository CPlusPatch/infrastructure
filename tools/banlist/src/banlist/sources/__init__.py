"""Downloads and readers for the data the ranges are tagged from."""


class SourceError(Exception):
    """A source can't be downloaded or read."""


def decode(data: bytes, name: str) -> str:
    try:
        return data.decode("utf-8")
    except UnicodeDecodeError as error:
        msg = f"{name}: not valid UTF-8"
        raise SourceError(msg) from error
