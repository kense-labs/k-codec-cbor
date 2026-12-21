import std;
import codec_cbor from "..";

fn main() {
    let s: u8[6] = [161, 97, 120, 25, 1, 0]; var v = codec_cbor::Value { .. };
    assert(codec_cbor::read_item(s, 0, v) && v.kind == 4 && v.number == 1);
    assert(codec_cbor::read_item(s, v.end, v) && v.kind == 1 && s[v.start..v.end] == "x");
    assert(codec_cbor::read_item(s, v.end, v) && v.number == 256 && v.end == 6);
    for x in [0, 23, 24, 127, 128, 255, 256, 65535, 65536, 4294967295] {
        var b: u8[>..] = [];
        assert(codec_cbor::write_uint(x, b) && codec_cbor::read_item(b, 0, v) && v.number == x && v.end == b.len);
    }
    for x in [-1, -24, -25, -256, -257, -65536, -100000] {
        var b: u8[>..] = [];
        assert(codec_cbor::write_int(x, b) && codec_cbor::read_item(b, 0, v) && v.kind == 0 && v.number == x && v.end == b.len);
    }
    var buf: u8[>..] = [];
    assert(codec_cbor::write_null(buf));
    assert(codec_cbor::write_bool(false, buf));
    assert(codec_cbor::write_bool(true, buf));
    assert(codec_cbor::write_text("hi", buf));
    let raw: u8[3] = [10, 20, 30];
    assert(codec_cbor::write_bytes(raw, buf));
    assert(codec_cbor::write_array_header(3, buf));
    assert(codec_cbor::write_map_header(2, buf));
    var p = 0;
    assert(codec_cbor::read_item(buf, p, v) && v.kind == 5); p = v.end;
    assert(codec_cbor::read_item(buf, p, v) && v.kind == 6 && v.number == 0); p = v.end;
    assert(codec_cbor::read_item(buf, p, v) && v.kind == 6 && v.number == 1); p = v.end;
    assert(codec_cbor::read_item(buf, p, v) && v.kind == 1 && buf[v.start..v.end] == "hi"); p = v.end;
    assert(codec_cbor::read_item(buf, p, v) && v.kind == 2 && v.number == 3); p = v.end;
    assert(codec_cbor::read_item(buf, p, v) && v.kind == 3 && v.number == 3); p = v.end;
    assert(codec_cbor::read_item(buf, p, v) && v.kind == 4 && v.number == 2 && v.end == buf.len);
    print("E2E OK");
}
