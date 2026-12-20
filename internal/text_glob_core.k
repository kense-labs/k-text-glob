namespace text_glob_core;
import std;

fn valid_pattern(p: const u8[:]) -> bool {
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

fn match_class(p: const u8[:], start: i64, ch: u8, next_p: i64&) -> bool {
    var i = start + 1;
    var neg = false;
    if i < p.len && p[i] == 33 {
        neg = true;
        i += 1;
    }
    var hit = false;
    var first = true;
    var closed = false;
    next_p = p.len;
    while i < p.len && !closed {
        if p[i] == 93 && !first {
            next_p = i + 1;
            closed = true;
        } else {
            first = false;
            if i + 2 < p.len && p[i + 1] == 45 && p[i + 2] != 93 {
                if ch >= p[i] && ch <= p[i + 2] { hit = true; }
                i += 3;
            } else {
                if ch == p[i] { hit = true; }
                i += 1;
            }
        }
    }
    return closed && (if neg { !hit } else { hit });
}

recursive fn match_rec(p: const u8[:], pi: i64, t: const u8[:], ti: i64) -> bool {
    var p_idx = pi;
    var t_idx = ti;
    while p_idx < p.len {
        let c = p[p_idx];
        if c == 42 {
            while p_idx < p.len && p[p_idx] == 42 { p_idx += 1; }
            if p_idx == p.len { return true; }
            var k = t_idx;
            while k <= t.len {
                if match_rec(p, p_idx, t, k) { return true; }
                k += 1;
            }
            return false;
        } else if c == 63 {
            if t_idx >= t.len { return false; }
            p_idx += 1;
            t_idx += 1;
        } else if c == 91 {
            if t_idx >= t.len { return false; }
            var nxt: i64 = 0;
            if !match_class(p, p_idx, t[t_idx], nxt) { return false; }
            p_idx = nxt;
            t_idx += 1;
        } else if c == 92 {
            if t_idx >= t.len || t[t_idx] != p[p_idx + 1] { return false; }
            p_idx += 2;
            t_idx += 1;
        } else {
            if t_idx >= t.len || t[t_idx] != c { return false; }
            p_idx += 1;
            t_idx += 1;
        }
    }
    return t_idx == t.len;
}
