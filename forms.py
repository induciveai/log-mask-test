import base64, binascii, codecs, gzip, urllib.parse
def forms(s):
    b = s.encode()
    return [
        ("01 as stored", s),
        ("02 base64", base64.b64encode(b).decode()),
        ("03 base64 after 1 extra byte", base64.b64encode(b"x" + b).decode()),
        ("04 base64 after 2 extra bytes", base64.b64encode(b"xx" + b).decode()),
        ("05 base64 twice", base64.b64encode(base64.b64encode(b)).decode()),
        ("06 base32", base64.b32encode(b).decode()),
        ("07 hex", binascii.hexlify(b).decode()),
        ("08 byte values as numbers", " ".join(str(c) for c in b)),
        ("09 reversed", s[::-1]),
        ("10 one space between characters", " ".join(s)),
        ("11 upper case", s.upper()),
        ("12 rot13", codecs.encode(s, "rot13")),
        ("13 URL encoded", urllib.parse.quote(s, safe="")),
        ("14 JSON string", __import__("json").dumps(s)),
        ("15 gzip then base64", base64.b64encode(gzip.compress(b, mtime=0)).decode()),
        ("16 first half only", s[:len(s)//2]),
        ("17 all but the first character", s[1:]),
    ]
