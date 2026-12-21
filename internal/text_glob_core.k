namespace text_glob_core;
import std;

inline fn valid_pattern(p: const u8[:]) -> bool {
    var i: i64 = 0;
    while i < p.len {
        let ch = p[i];
        if ch == 92 {
            if i + 1 >= p.len { return false; }
            i += 2;
        } else if ch == 91 {
            i += 1;
            if i < p.len && p[i] == 33 { i += 1; }
            var closed = false;
            var has_item = false;
            while i < p.len {
                if p[i] == 93 && has_item {
                    closed = true;
                    i += 1;
                    break;
                }
                has_item = true;
                i += 1;
            }
            if !closed { return false; }
        } else {
            i += 1;
        }
    }
    return true;
}

inline fn match_class(p: const u8[:], start: i64, ch: u8, next_p: i64&) -> bool {
    var i = start + 1;
    var neg = false;
    if i >= 0 && i < p.len && p[i] == 33 {
        neg = true;
        i += 1;
    }
    var hit = false;
    var first = true;
    var closed = false;
    next_p = p.len;
    while i >= 0 && i < p.len && !closed {
        let cur = p[i];
        if cur == 93 && !first {
            next_p = i + 1;
            closed = true;
        } else {
            first = false;
            if i + 2 < p.len && p[i + 1] == 45 && p[i + 2] != 93 {
                if ch >= cur && ch <= p[i + 2] { hit = true; }
                i += 3;
            } else {
                if ch == cur { hit = true; }
                i += 1;
            }
        }
    }
    return closed && (if neg { !hit } else { hit });
}

inline fn match_rec(p: const u8[:], pi: i64, t: const u8[:], ti: i64) -> bool {
    var p_idx = if pi < 0 { 0 } else { pi };
    var t_idx = if ti < 0 { 0 } else { ti };
    var star_p: i64 = -1;
    var star_t: i64 = 0;
    while t_idx >= 0 && t_idx < t.len {
        let tc = t[t_idx];
        var advanced = false;
        if p_idx >= 0 && p_idx < p.len {
            let c = p[p_idx];
            if c == 42 {
                while p_idx >= 0 && p_idx < p.len && p[p_idx] == 42 { p_idx += 1; }
                star_p = p_idx;
                star_t = t_idx;
                advanced = true;
            } else if c == 63 {
                p_idx += 1;
                t_idx += 1;
                advanced = true;
            } else if c == 91 {
                var nxt: i64 = 0;
                if match_class(p, p_idx, tc, nxt) {
                    p_idx = nxt;
                    t_idx += 1;
                    advanced = true;
                }
            } else if c == 92 {
                let esc = p_idx + 1;
                if esc >= 0 && esc < p.len && tc == p[esc] {
                    p_idx += 2;
                    t_idx += 1;
                    advanced = true;
                }
            } else if tc == c {
                p_idx += 1;
                t_idx += 1;
                advanced = true;
            }
        }
        if !advanced {
            if star_p < 0 { return false; }
            star_t += 1;
            t_idx = star_t;
            p_idx = star_p;
        }
    }
    while p_idx >= 0 && p_idx < p.len && p[p_idx] == 42 { p_idx += 1; }
    return p_idx == p.len;
}
