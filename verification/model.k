import std;
import fs_du from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
import os;
fn main() {
    let root = str("model-", random_seed()); let sub = str(root, "/d"); let a = str(root, "/a"); let b = str(sub, "/b"); let link = str(root, "/l");
    assert(make_dir(root) && make_dir(sub) && symlink("d", link));
    var k = 0; for i in 5 { for j in 5 {
        assert(write_file(a, "abcd"[0..i]) && write_file(b, "1234"[0..j]));
        for cap in 9 {
            var x = fs_du::Usage { files: 8, bytes: 77, .. }; let rc = fs_du::disk_usage(root, 1, cap, x); let want = i + j <= cap;
            let ok = if want { x.files == 2 && x.links == 1 && x.dirs == 2 && x.bytes == i + j && x.other == 0 } else { rc == 4 && x.files == 8 && x.bytes == 77 && x.links == 0 };
            law(k, want, rc == 0, ok); k += 1;
        }
    } }
    var u = fs_du::Usage { .. };
    let rc_u = fs_du::disk_usage_unlimited(root, 1, u);
    var acc = fs_du::Usage { .. };
    fs_du::usage_add(acc, u);
    var fmt: u8[>..] = [];
    fs_du::format_bytes(1536, fmt);
    let extra_ok = rc_u == 0 && fs_du::usage_total_entries(acc) == 5 && acc.bytes == 8 && fmt[..] == "1.5 KiB";
    law(k, true, rc_u == 0, extra_ok); k += 1;
    var sh = fs_du::Usage { .. };
    let rc_s = fs_du::disk_usage_shallow(root, 8, sh);
    law(k, false, rc_s == 0, rc_s == 3);
    assert(delete_file(a) && delete_file(b) && delete_file(link) && delete_dir(sub) && delete_dir(root));
}
