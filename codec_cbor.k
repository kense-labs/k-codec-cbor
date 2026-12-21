namespace codec_cbor;

import std;

struct Value { kind: i64 = 0, number: i64 = 0, start: i64 = 0, end: i64 = 0 }
inline fn cbor_diagnostic(at: i64) -> u8[>..] { return str("invalid or incomplete value at ", at); }
inline fn read_item(s: const u8[:], at: i64, out: Value&) -> bool {
    if at < 0 || at >= s.len { return false; }
    let tag = s[at] as i64; var p = at + 1; var n = 0; var width = 0; var kind = 0;
    let major = tag >> 5; let ai = tag & 31;
    if major == 7 && ai >= 20 && ai <= 22 { kind = if ai == 22 { 5 } else { 6 }; n = if ai == 21 { 1 } else { 0 }; }
    else {
        if major > 5 || ai > 26 { return false; }
        kind = if major == 2 { 2 } else if major == 3 { 1 } else if major == 4 { 3 } else if major == 5 { 4 } else { 0 };
        if ai < 24 { n = ai; } else { width = 1 << (ai - 24); }
    }
    if width > s.len - p { return false; }
    for j in width { n = n * 256 + s[p] as i64; p += 1; }
    if major == 1 { n = -1 - n; }
    let start = p;
    if kind == 1 || kind == 2 { if n > s.len - p { return false; } p += n; }
    out = Value { kind, n, start, p }; return true;
}
inline fn write_uint(x: i64, out: u8[>..]&) -> bool {
    if x < 0 || x > 4294967295 { return false; }
    if x < 24 { out.push(x as! u8); return true; }
    let width = if x <= 255 { 1 } else if x <= 65535 { 2 } else { 4 };
    out.push((if width == 1 { 24 } else if width == 2 { 25 } else { 26 }) as! u8);
    for j in width { out.push((x >> (8 * (width - 1 - j))) as! u8); }
    return true;
}
