import std;
import codec_cbor from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    for i in 192 {
        let h = i % 64 / 8 + 1; let l = i % 8; let bytes: u8[3] = [25, h as u8, l as u8];
        var v = codec_cbor::Value { 7, .. }; let ok = codec_cbor::read_item(bytes[..i / 64 + 1], 0, v);
        law(i, i >= 128, ok, if ok { v.number == 256 * h + l && v.end == 3 && v.kind == 0 } else { v.kind == 7 });
    }
    var buf: u8[>..] = [];
    for j in 32 {
        buf.clear();
        let x = j * 17 - 200;
        let ok1 = codec_cbor::write_int(x, buf);
        var v = codec_cbor::Value { 7, .. };
        let ok2 = ok1 && codec_cbor::read_item(buf, 0, v);
        law(192 + j, true, ok2, ok2 && v.kind == 0 && v.number == x && v.end == buf.len);
    }
    buf.clear();
    let ok_seq = codec_cbor::write_map_header(2, buf)
        && codec_cbor::write_text("k", buf)
        && codec_cbor::write_bool(true, buf)
        && codec_cbor::write_null(buf)
        && codec_cbor::write_array_header(3, buf);
    var v = codec_cbor::Value { 7, .. };
    var ok_dec = ok_seq && codec_cbor::read_item(buf, 0, v) && v.kind == 4 && v.number == 2;
    ok_dec = ok_dec && codec_cbor::read_item(buf, v.end, v) && v.kind == 1 && v.number == 1;
    ok_dec = ok_dec && codec_cbor::read_item(buf, v.end, v) && v.kind == 6 && v.number == 1;
    ok_dec = ok_dec && codec_cbor::read_item(buf, v.end, v) && v.kind == 5;
    ok_dec = ok_dec && codec_cbor::read_item(buf, v.end, v) && v.kind == 3 && v.number == 3 && v.end == buf.len;
    law(224, true, ok_dec, ok_dec);
}
