import std;
import fs_du from "..";
import os;
fn main() {
    let dir = str("du-", random_seed()); let sub = str(dir, "/child"); let link = str(sub, "/loop"); let empty = str(dir, "/empty"); let data = str(sub, "/中文");
    assert(make_dir(dir) && make_dir(sub) && symlink("..", link) && write_file(empty, "") && write_file(data, "中\x00"));
    var x = fs_du::Usage { .. }; assert(fs_du::disk_usage(dir, 1, 4, x) == 0 && x.files == 2 && x.dirs == 2 && x.links == 1 && x.bytes == 4);
    assert(fs_du::usage_total_entries(x) == 5);
    var acc = fs_du::Usage { .. }; fs_du::usage_add(acc, x); fs_du::usage_add(acc, x);
    assert(acc.files == 4 && acc.dirs == 4 && acc.links == 2 && acc.bytes == 8 && fs_du::usage_total_entries(acc) == 10);
    var unlim = fs_du::Usage { .. }; assert(fs_du::disk_usage_unlimited(dir, 1, unlim) == 0 && unlim.bytes == 4);
    var sh = fs_du::Usage { .. }; assert(fs_du::disk_usage_shallow(dir, 4, sh) == 3);
    assert(fs_du::du_diagnostic(fs_du::disk_usage(dir, 0, 4, x)) == "depth limit" && x.bytes == 4);
    var fmt: u8[>..] = [];
    fs_du::format_bytes(0, fmt); assert(fmt[..] == "0 B");
    fs_du::format_bytes(512, fmt); assert(fmt[..] == "512 B");
    fs_du::format_bytes(1536, fmt); assert(fmt[..] == "1.5 KiB");
    fs_du::format_bytes(2097152, fmt); assert(fmt[..] == "2.0 MiB");
    if getuid() != 0 { assert(chmod(sub, 0)); let rc = fs_du::disk_usage(dir, 2, 4, x); assert(chmod(sub, 448) && rc == 2 && x.files == 2); }
    var b = fs_du::Usage { .. }; assert(fs_du::disk_usage(dir, 1, 4, b) == 0 && b.bytes == x.bytes && b.links == 1);
    assert(delete_file(link) && delete_file(empty) && delete_file(data) && delete_dir(sub) && delete_dir(dir)); print("E2E OK");
}
