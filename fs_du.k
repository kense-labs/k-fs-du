namespace fs_du;
import std;
import os;
struct Usage { files: i64 = 0, dirs: i64 = 0, links: i64 = 0, other: i64 = 0, bytes: i64 = 0 }
struct Pending { path: u8[..4095], level: i64 }
inline fn du_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid root or option"; } if rc == 2 { return "unreadable entry"; } if rc == 3 { return "depth limit"; } return "byte limit"; }
// Root is depth zero and counts as one directory. Never follow symbolic links.
inline fn disk_usage(root: const u8[:], max_depth: i64, budget: i64, out: Usage&) -> i64 {
    if contains(root, 0) || root.len > 4095 || stat_kind(root, false) != 2 || budget < 0 || max_depth < 0 { return 1; }
    var stack: Pending[>..] = []; stack.push(Pending { path: root, level: 0 }); var sum = Usage { .. };
    while stack.len > 0 {
        let item = stack[stack.len - 1]; stack.pop(); sum.dirs += 1;
        var names = str(""); if !list_dir(item.path[..], names) { return 2; }
        var start = 0;
        for i in names.len { if names[i] != 10 { continue; }
            let name = names[start..i]; start = i + 1; if name.len == 0 || name == "." || name == ".." { return 2; }
            let path = str(item.path[..], "/", name); if path.len > 4095 { return 2; }
            let kind = stat_kind(path, false);
            if kind == 1 {
                let n = stat_size(path, false); if n < 0 { return 2; } if n > budget - sum.bytes { return 4; }
                sum.bytes += n; sum.files += 1;
            } else if kind == 2 {
                if item.level >= max_depth { return 3; } stack.push(Pending { path: path, level: item.level + 1 });
            } else if kind == 3 { sum.links += 1; } else if kind == 4 { sum.other += 1; } else { return 2; }
        }
    }
    out.files = sum.files; out.bytes = sum.bytes; out.links = sum.links; out.other = sum.other; out.dirs = sum.dirs; return 0;
}
