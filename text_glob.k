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

inline fn is_valid_glob(pattern: const u8[:]) -> bool {
    return text_glob_core::valid_pattern(pattern);
}

inline fn is_match(pattern: const u8[:], text: const u8[:]) -> bool {
    if !text_glob_core::valid_pattern(pattern) { return false; }
    return text_glob_core::match_rec(pattern, 0, text, 0);
}

inline fn ascii_lower(b: u8) -> u8 {
    return if b >= 65 && b <= 90 { b + 32 } else { b };
}

inline fn match_glob_with(spec: GlobSpec, pattern: const u8[:], text: const u8[:], matched: bool&) -> i64 {
    if spec.case_sensitive {
        return match_glob(pattern, text, matched);
    }
    matched = false;
    if !text_glob_core::valid_pattern(pattern) { return 1; }
    var lp: u8[>..] = [];
    for b in pattern { lp.push(ascii_lower(b)); }
    var lt: u8[>..] = [];
    for b in text { lt.push(ascii_lower(b)); }
    matched = text_glob_core::match_rec(lp[..], 0, lt[..], 0);
    return 0;
}

inline fn escape_glob(literal: const u8[:], out: u8[>..]&) -> i64 {
    for b in literal {
        if b == 42 || b == 63 || b == 91 || b == 93 || b == 92 {
            out.push(92);
        }
        out.push(b);
    }
    return 0;
}

inline fn has_meta(pattern: const u8[:]) -> bool {
    var i = 0;
    while i < pattern.len {
        let c = pattern[i];
        if c == 92 {
            i += 2;
            continue;
        }
        if c == 42 || c == 63 || c == 91 { return true; }
        i += 1;
    }
    return false;
}
