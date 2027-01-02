#!/usr/bin/env python3
"""Revoke orphaned Apple Development certificates created by ephemeral CI runners.

Uses the App Store Connect API key already configured in GitHub Actions to list
DEVELOPMENT / IOS_DEVELOPMENT certificates whose name/displayName indicates
"Created via API", and revokes only those. Personal Mac certificates and all
Distribution certificates are never touched.
"""

import base64
import json
import os
import subprocess
import sys
import time
import urllib.error
import urllib.request


def b64url(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode("ascii")


def der_to_raw_es256(der: bytes) -> bytes:
    """Convert an ASN.1 DER-encoded ECDSA signature to 64-byte raw (r || s) for ES256 JWT."""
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


def is_api_dev_cert(cert: dict) -> bool:
    attrs = cert.get("attributes", {})
    cert_type = (attrs.get("certificateType") or "").upper()
    if cert_type not in ("DEVELOPMENT", "IOS_DEVELOPMENT"):
        return False
    display_name = (attrs.get("displayName") or "").lower()
    name = (attrs.get("name") or "").lower()
    return "created via api" in display_name or "created via api" in name


def main() -> int:
    key_id = os.environ.get("APP_STORE_CONNECT_KEY_ID", "").strip()
    issuer_id = os.environ.get("APP_STORE_CONNECT_ISSUER_ID", "").strip()
    key_path = os.environ.get("ASC_KEY_PATH", "").strip()
    if not key_id or not issuer_id or not key_path or not os.path.exists(key_path):
        print("Skipping API dev certificate cleanup: App Store Connect credentials unavailable.")
        return 0

    token = make_jwt(key_id, issuer_id, key_path)
    list_url = (
        "https://api.appstoreconnect.apple.com/v1/certificates"
        "?filter[certificateType]=DEVELOPMENT,IOS_DEVELOPMENT&limit=200"
    )
    try:
        _, payload = asc_request("GET", list_url, token)
    except urllib.error.HTTPError as exc:
        print(f"Warning: could not list certificates (HTTP {exc.code}); continuing.")
        return 0

    certs = payload.get("data", [])
    api_certs = [c for c in certs if is_api_dev_cert(c)]
    print(
        f"Found {len(certs)} development certificate(s); "
        f"{len(api_certs)} created via API."
    )

    revoked = 0
    for cert in api_certs:
        cert_id = cert.get("id", "")
        attrs = cert.get("attributes", {})
        label = attrs.get("displayName") or attrs.get("name") or cert_id
        cert_type = attrs.get("certificateType") or "UNKNOWN"
        delete_url = f"https://api.appstoreconnect.apple.com/v1/certificates/{cert_id}"
        try:
            asc_request("DELETE", delete_url, token)
            revoked += 1
            print(f"Revoked orphaned CI cert: {cert_id} ({cert_type} · {label})")
        except urllib.error.HTTPError as exc:
            print(f"Warning: failed to revoke {cert_id} (HTTP {exc.code}); continuing.")

    print(f"Certificate cleanup complete: revoked {revoked} API-created development certificate(s).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
