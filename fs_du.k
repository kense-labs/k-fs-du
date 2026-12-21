namespace fs_du;
import std;
import os;
struct Usage { files: i64 = 0, dirs: i64 = 0, links: i64 = 0, other: i64 = 0, bytes: i64 = 0 }
struct Pending { path: u8[..4095], level: i64 }
inline fn du_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid root or option"; } if rc == 2 { return "unreadable entry"; } if rc == 3 { return "depth limit"; } return "byte limit"; }
inline fn usage_total_entries(u: Usage) -> i64 { return u.files + u.dirs + u.links + u.other; }
inline fn usage_add(dst: Usage&, src: Usage) {
    dst.files += src.files; dst.dirs += src.dirs; dst.links += src.links; dst.other += src.other; dst.bytes += src.bytes;
}
inline fn push_bytes(out: u8[>..]&, s: const u8[:]) {
    for b in s { out.push(b); }
}
inline fn push_u64_dec(v: i64, out: u8[>..]&) {
    var buf: u8[24] = [0; 24];
    var n: i64 = 0;
    var x = v;
    if x == 0 { out.push(48); return; }
    while x > 0 { buf[n] = (48 + (x % 10)) as u8; x /= 10; n += 1; }
    while n > 0 { n -= 1; out.push(buf[n]); }
}
inline fn format_bytes(bytes: i64, out: u8[>..]&) {
    out.clear();
    var v = bytes;
    if v < 0 { out.push(45); v = -v; }
    if v < 1024 { push_u64_dec(v, out); push_bytes(out, " B"); return; }
    var unit: i64 = 0;
    var scaled = v * 10;
    while scaled >= 10240 && unit < 4 { scaled /= 1024; unit += 1; }
    let whole = scaled / 10;
    let frac = scaled % 10;
    push_u64_dec(whole, out);
    out.push(46);
    out.push((48 + frac) as u8);
    if unit == 1 { push_bytes(out, " KiB"); }
    else if unit == 2 { push_bytes(out, " MiB"); }
    else if unit == 3 { push_bytes(out, " GiB"); }
    else { push_bytes(out, " TiB"); }
}
// Root is depth zero and counts as one directory. Never follow symbolic links.
inline fn disk_usage(root: const u8[:], max_depth: i64, budget: i64, out: Usage&) -> i64 {
    if contains(root, 0) || root.len > 4095 || stat_kind(root, false) != 2 || budget < 0 || max_depth < 0 { return 1; }
    var stack: Pending[>..] = []; stack.push(Pending { path: root, level: 0 }); var sum = Usage { .. };
    var names: u8[>..] = [];
    var path: u8[>..] = [];
    while stack.len > 0 {
        let item = stack[stack.len - 1]; stack.pop(); sum.dirs += 1;
        names.clear();
        if !list_dir(item.path[..], names) { return 2; }
        var start = 0;
        let base_len = item.path.len;
        for i in names.len { if names[i] != 10 { continue; }
            let name = names[start..i]; start = i + 1; if name.len == 0 || name == "." || name == ".." { return 2; }
            if base_len + 1 + name.len > 4095 { return 2; }
            path.clear();
            push_bytes(path, item.path[..]);
            path.push(47);
            push_bytes(path, name);
            let kind = stat_kind(path[..], false);
            if kind == 1 {
                let n = stat_size(path[..], false); if n < 0 { return 2; } if n > budget - sum.bytes { return 4; }
                sum.bytes += n; sum.files += 1;
            } else if kind == 2 {
                if item.level >= max_depth { return 3; } stack.push(Pending { path: path[..], level: item.level + 1 });
            } else if kind == 3 { sum.links += 1; } else if kind == 4 { sum.other += 1; } else { return 2; }
        }
    }
    out.files = sum.files; out.bytes = sum.bytes; out.links = sum.links; out.other = sum.other; out.dirs = sum.dirs; return 0;
}
inline fn disk_usage_shallow(root: const u8[:], budget: i64, out: Usage&) -> i64 {
    return disk_usage(root, 0, budget, out);
}
inline fn disk_usage_unlimited(root: const u8[:], max_depth: i64, out: Usage&) -> i64 {
    return disk_usage(root, max_depth, 9223372036854775807, out);
}
