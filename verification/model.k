import std;
import text_glob from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for i in 0..20 {
        var pat: const u8[:] = "";
        var txt: const u8[:] = "";
        var want_ok = true;
        var exp_m = false;
        if i == 0 { pat = ""; txt = ""; exp_m = true; }
        else if i == 1 { pat = ""; txt = "a"; exp_m = false; }
        else if i == 2 { pat = "*"; txt = ""; exp_m = true; }
        else if i == 3 { pat = "*"; txt = "abc"; exp_m = true; }
        else if i == 4 { pat = "a*c"; txt = "abbc"; exp_m = true; }
        else if i == 5 { pat = "a*c"; txt = "abbd"; exp_m = false; }
        else if i == 6 { pat = "a?c"; txt = "axc"; exp_m = true; }
        else if i == 7 { pat = "a?c"; txt = "ac"; exp_m = false; }
        else if i == 8 { pat = "[a-c]1"; txt = "b1"; exp_m = true; }
        else if i == 9 { pat = "[a-c]1"; txt = "d1"; exp_m = false; }
        else if i == 10 { pat = "[!0-9]z"; txt = "az"; exp_m = true; }
        else if i == 11 { pat = "[!0-9]z"; txt = "5z"; exp_m = false; }
        else if i == 12 { pat = "a\\?b"; txt = "a?b"; exp_m = true; }
        else if i == 13 { pat = "a\\?b"; txt = "axb"; exp_m = false; }
        else if i == 14 { pat = "[abc"; txt = "a"; want_ok = false; }
        else if i == 15 { pat = "[]"; txt = "a"; want_ok = false; }
        else if i == 16 { pat = "[!]"; txt = "a"; want_ok = false; }
        else if i == 17 { pat = "foo\\"; txt = "foo"; want_ok = false; }
        else if i == 18 { pat = "\\"; txt = ""; want_ok = false; }
        else { pat = "a[0-9"; txt = "a1"; want_ok = false; }

        var m = false;
        let rc = text_glob::match_glob(pat, txt, m);
        var post = true;
        if want_ok {
            if rc != 0 || m != exp_m { post = false; }
        } else {
            if rc == 0 || m { post = false; }
        }
        law(k, want_ok, rc == 0, post);
        k += 1;
    }
    var m_ci = false;
    let rc_ci = text_glob::match_glob_with(text_glob::GlobSpec { case_sensitive: false }, "SRC/*.K", "src/main.k", m_ci);
    law(k, true, rc_ci == 0, m_ci && text_glob::is_valid_glob("a*b") && text_glob::is_match("a*b", "axxb")); k += 1;
    var esc: u8[>..] = [];
    let rc_e = text_glob::escape_glob("a*b", esc);
    law(k, true, rc_e == 0, text_glob::is_match(esc[..], "a*b") && !text_glob::is_match(esc[..], "axb") && text_glob::has_meta("a*b") && !text_glob::has_meta(esc[..])); k += 1;
}
