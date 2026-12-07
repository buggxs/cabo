"""Checks the App Store texts in this folder against Apple's field limits.

Usage: python3 store_listing/ios/check_lengths.py
Exits with code 1 if a limit, the keyword format or a forbidden term is violated.
"""
import os
import sys

BASE: str = os.path.dirname(os.path.abspath(__file__))
LIMITS: dict = {
    "name": 30,
    "subtitle": 30,
    "keywords": 100,
    "promotional_text": 170,
    "description": 4000,
    "release_notes": 4000,
}
FORBIDDEN: list = ["android", "google", "play store", "€", "$", "kostenlos", "gratis", "darmowa", "gratuit"]


def check_field(locale_dir: str, field: str, limit: int) -> str:
    with open(os.path.join(locale_dir, field + ".txt"), encoding="utf-8") as file:
        text: str = file.read().rstrip("\n")
    problems: list = []
    if len(text) > limit:
        problems.append("too long")
    if field == "keywords" and (", " in text or "\n" in text or len(text.encode("utf-8")) > limit):
        problems.append("keyword format or byte length")
    problems += [term for term in FORBIDDEN if term in text.lower()]
    status: str = " FAIL " + ",".join(problems) if problems else ""
    return f"{field}={len(text)}/{limit}{status}"


def main() -> int:
    has_error: bool = False
    for locale in sorted(os.listdir(BASE)):
        locale_dir: str = os.path.join(BASE, locale)
        if not os.path.isdir(locale_dir):
            continue
        results: list = [check_field(locale_dir, field, limit) for field, limit in LIMITS.items()]
        has_error = has_error or any("FAIL" in result for result in results)
        print(locale.ljust(6), " | ".join(results))
    return 1 if has_error else 0


if __name__ == "__main__":
    sys.exit(main())
