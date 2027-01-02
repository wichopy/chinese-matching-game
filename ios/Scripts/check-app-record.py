#!/usr/bin/env python3
"""Verify the destination App Store Connect app record exists before uploading."""

import base64
import json
import os
import subprocess
import sys
import time
import urllib.error
import urllib.request
from urllib.parse import urlencode

BUNDLE_ID = "com.chinesewordmatch.app"
TEAM_ID = os.environ.get("APPLE_TEAM_ID", "").strip() or "WS68RSR2MA"


def b64url(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode("ascii")


def der_to_raw_es256(der: bytes) -> bytes:
    if len(der) < 8 or der[0] != 0x30:
        raise ValueError("Invalid DER signature header")
    idx = 2
    if der[1] & 0x80:
        idx = 2 + (der[1] & 0x7F)
    if der[idx] != 0x02:
        raise ValueError("Expected ASN.1 INTEGER for r")
    r_len = der[idx + 1]
    r_bytes = der[idx + 2 : idx + 2 + r_len]
    idx = idx + 2 + r_len
    if der[idx] != 0x02:
        raise ValueError("Expected ASN.1 INTEGER for s")
    s_len = der[idx + 1]
    s_bytes = der[idx + 2 : idx + 2 + s_len]
    r = r_bytes.lstrip(b"\x00").rjust(32, b"\x00")
    s = s_bytes.lstrip(b"\x00").rjust(32, b"\x00")
    if len(r) != 32 or len(s) != 32:
        raise ValueError(f"Unexpected ECDSA integer lengths: r={len(r)}, s={len(s)}")
    return r + s


def make_jwt(key_id: str, issuer_id: str, key_path: str) -> str:
    now = int(time.time())
    header = {"alg": "ES256", "kid": key_id, "typ": "JWT"}
    payload = {
        "iss": issuer_id,
        "iat": now,
        "exp": now + 600,
        "aud": "appstoreconnect-v1",
    }
    signing_input = (
        f"{b64url(json.dumps(header, separators=(',', ':')).encode())}"
        f".{b64url(json.dumps(payload, separators=(',', ':')).encode())}"
    )
    proc = subprocess.run(
        ["openssl", "dgst", "-sha256", "-sign", key_path],
        input=signing_input.encode("ascii"),
        capture_output=True,
        check=True,
    )
    signature = der_to_raw_es256(proc.stdout)
    return f"{signing_input}.{b64url(signature)}"


def asc_request(method: str, url: str, token: str):
    req = urllib.request.Request(
        url,
        method=method,
        headers={
            "Authorization": f"Bearer {token}",
            "Accept": "application/json",
        },
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        body = resp.read()
        return resp.status, json.loads(body.decode("utf-8")) if body else {}


def main() -> int:
    token = make_jwt(
        os.environ["APP_STORE_CONNECT_KEY_ID"],
        os.environ["APP_STORE_CONNECT_ISSUER_ID"],
        os.environ["ASC_KEY_PATH"],
    )
    query = urlencode({"filter[bundleId]": BUNDLE_ID, "limit": "1"})
    try:
        _, result = asc_request(
            "GET",
            "https://api.appstoreconnect.apple.com/v1/apps?" + query,
            token,
        )
    except urllib.error.HTTPError as error:
        print(
            f"::error::App Store Connect app lookup failed (HTTP {error.code}). "
            "Check the signing key role and app access."
        )
        return 1

    apps = result.get("data", [])
    if not apps:
        print(
            f"::error::Create an App Store Connect app for bundle ID {BUNDLE_ID} "
            f"on team {TEAM_ID}, then rerun this workflow. Apple requires this website setup before upload."
        )
        return 1

    print(
        "App Store Connect record found:",
        apps[0]["attributes"]["name"],
        "(" + apps[0]["id"] + ")",
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
