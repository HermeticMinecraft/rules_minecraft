_BASE64_ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

def hex_to_base64(hex_str):
    # type: (string) -> string
    if len(hex_str) % 2 != 0:
        fail("Hex string must have even length, got {}: {}".format(len(hex_str), hex_str))

    raw_bytes = [int(hex_str[i:i + 2], 16) for i in range(0, len(hex_str), 2)]
    n = len(raw_bytes)
    out = []

    for i in range(0, n, 3):
        b0 = raw_bytes[i]
        b1 = raw_bytes[i + 1] if i + 1 < n else 0
        b2 = raw_bytes[i + 2] if i + 2 < n else 0
        triple = (b0 << 16) | (b1 << 8) | b2

        out.append(_BASE64_ALPHABET[(triple >> 18) & 0x3F])
        out.append(_BASE64_ALPHABET[(triple >> 12) & 0x3F])
        out.append(_BASE64_ALPHABET[(triple >> 6) & 0x3F] if i + 1 < n else "=")
        out.append(_BASE64_ALPHABET[triple & 0x3F] if i + 2 < n else "=")

    return "".join(out)

def sha1_to_integrity(sha1_hex):
    # type: (string) -> string
    if len(sha1_hex) != 40:
        fail("Expected 40-char SHA-1 hex digest, got {}: {}".format(len(sha1_hex), sha1_hex))
    return "sha1-" + hex_to_base64(sha1_hex)
