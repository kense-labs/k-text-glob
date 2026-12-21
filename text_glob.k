namespace text_glob;
import std;
import .internal.text_glob_core;

struct GlobSpec {
    case_sensitive: bool = true,
}

inline fn glob_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "malformed glob pattern";
}

inline fn match_glob(pattern: const u8[:], text: const u8[:], matched: bool&) -> i64 {
    matched = false;
    if !text_glob_core::valid_pattern(pattern) {
        return 1;
    }
    matched = text_glob_core::match_rec(pattern, 0, text, 0);
    return 0;
}
