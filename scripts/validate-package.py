#!/usr/bin/env python3
"""Offline demonstration of an exact three-file archive validation policy.
Not the historical remote dispatcher. Does not extract files or deploy anything.
"""
import hashlib
import hmac
import re
import sys
import tarfile
from pathlib import Path

ALLOWED = {"index.html", "styles.css", "app.js"}
MAX_ARCHIVE = 1024 * 1024
MAX_MEMBER = 256 * 1024

def validate(path: Path, expected: str) -> None:
    if not re.fullmatch(r"[0-9a-f]{64}", expected):
        raise ValueError("Invalid expected SHA-256")
    data = path.read_bytes() if path.stat().st_size <= MAX_ARCHIVE else None
    if not data or len(data) > MAX_ARCHIVE:
        raise ValueError("Archive empty or exceeds demonstration limit")
    if not hmac.compare_digest(hashlib.sha256(data).hexdigest(), expected):
        raise ValueError("Archive SHA-256 mismatch")
    # Parse the exact bytes that were hashed; never extract an untrusted member.
    import io
    seen = set()
    with tarfile.open(fileobj=io.BytesIO(data), mode="r:gz") as archive:
        for member in archive:
            if member.name not in ALLOWED or member.name in seen:
                raise ValueError("Unexpected or duplicate archive member")
            if not member.isfile() or not 0 < member.size <= MAX_MEMBER:
                raise ValueError("Member must be a nonempty, bounded regular file")
            stream = archive.extractfile(member)
            if stream is None or len(stream.read(MAX_MEMBER + 1)) != member.size:
                raise ValueError("Invalid member content")
            seen.add(member.name)
    if seen != ALLOWED:
        raise ValueError("Missing approved website files")
    print("Archive checksum and exact three-file policy passed")

if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("Usage: validate-package.py ARCHIVE EXPECTED_SHA256")
    try:
        validate(Path(sys.argv[1]), sys.argv[2])
    except (ValueError, OSError, tarfile.TarError) as exc:
        print(f"Validation failed: {exc}", file=sys.stderr)
        sys.exit(1)
