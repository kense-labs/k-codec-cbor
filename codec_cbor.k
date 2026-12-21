namespace codec_cbor;

import std;

let MAJOR_KIND: u8[8] = [0, 0, 2, 1, 3, 4, 7, 7];

struct Value { kind: i64 = 0, number: i64 = 0, start: i64 = 0, end: i64 = 0 }

inline fn cbor_diagnostic(at: i64) -> u8[>..] { return str("invalid or incomplete value at ", at); }

inline fn read_item(s: const u8[:], at: i64, out: Value&) -> bool {
    if at < 0 || at >= s.len { return false; }
    let tag = s[at] as i64;
    var p = at + 1;
    let major = tag >> 5;
    let ai = tag & 31;
    var n = 0;
    var kind = 0;
    if major == 7 {
        if ai < 20 || ai > 22 { return false; }
        kind = if ai == 22 { 5 } else { 6 };
        n = if ai == 21 { 1 } else { 0 };
        out = Value { kind, n, p, p };
        return true;
    }
    if major > 5 || ai > 26 { return false; }
    kind = MAJOR_KIND[major];
    if ai < 24 {
        n = ai;
    } else if ai == 24 {
        if 1 > s.len - p { return false; }
        n = s[p];
        p += 1;
    } else if ai == 25 {
        if 2 > s.len - p { return false; }
        n = ((s[p] as i64) << 8) | s[p + 1];
        p += 2;
    } else {
        if 4 > s.len - p { return false; }
        n = ((s[p] as i64) << 24) | ((s[p + 1] as i64) << 16) | ((s[p + 2] as i64) << 8) | s[p + 3];
        p += 4;
    }
    if major == 1 { n = -1 - n; }
    let start = p;
    if kind == 1 || kind == 2 {
        if n > s.len - p { return false; }
        p += n;
    }
    out = Value { kind, n, start, p };
    return true;
}

inline fn write_head(major: i64, x: i64, out: u8[>..]&) -> bool {
    if major < 0 || major > 7 || x < 0 || x > 4294967295 { return false; }
    let base = major << 5;
    if x < 24 {
        out.push((base | x) as! u8);
        return true;
    }
    if x <= 255 {
        out.push((base | 24) as! u8);
        out.push(x as! u8);
        return true;
    }
    if x <= 65535 {
        out.push((base | 25) as! u8);
        out.push((x >> 8) as! u8);
        out.push(x as! u8);
        return true;
    }
    out.push((base | 26) as! u8);
    out.push((x >> 24) as! u8);
    out.push((x >> 16) as! u8);
    out.push((x >> 8) as! u8);
    out.push(x as! u8);
    return true;
}

inline fn write_uint(x: i64, out: u8[>..]&) -> bool {
    return write_head(0, x, out);
}

inline fn write_int(x: i64, out: u8[>..]&) -> bool {
    if x >= 0 { return write_head(0, x, out); }
    return write_head(1, -1 - x, out);
}

inline fn write_null(out: u8[>..]&) -> bool {
    out.push(246);
    return true;
}

inline fn write_bool(v: bool, out: u8[>..]&) -> bool {
    out.push((if v { 245 } else { 244 }) as! u8);
    return true;
}

inline fn write_bytes(s: const u8[:], out: u8[>..]&) -> bool {
    if !write_head(2, s.len, out) { return false; }
    for i in s.len { out.push(s[i]); }
    return true;
}

inline fn write_text(s: const u8[:], out: u8[>..]&) -> bool {
    if !write_head(3, s.len, out) { return false; }
    for i in s.len { out.push(s[i]); }
    return true;
}

inline fn write_array_header(len: i64, out: u8[>..]&) -> bool {
    return write_head(4, len, out);
}

inline fn write_map_header(len: i64, out: u8[>..]&) -> bool {
    return write_head(5, len, out);
}
