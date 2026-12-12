import std;
import codec_cbor from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    for i in 192 { let h = i % 64 / 8 + 1; let l = i % 8; let bytes: u8[3] = [25, h as u8, l as u8];
        var v = codec_cbor::Value { 7, .. }; let ok = codec_cbor::read_item(bytes[..i / 64 + 1], 0, v);
        law(i, i >= 128, ok, if ok { v.number == 256 * h + l && v.end == 3 && v.kind == 0 } else { v.kind == 7 }); }
}
