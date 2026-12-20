import std;
import text_glob from "..";

fn main() {
    var m = false;
    // 01: *, ?, character class, negation, escape
    assert(text_glob::match_glob("src/*.k", "src/main.k", m) == 0 && m);
    assert(text_glob::match_glob("v[0-9].?", "v8.x", m) == 0 && m);
    assert(text_glob::match_glob("[!a-c]x", "dx", m) == 0 && m);
    assert(text_glob::match_glob("[!a-c]x", "bx", m) == 0 && !m);
    assert(text_glob::match_glob("a\\*b", "a*b", m) == 0 && m);

    // 02: malformed bracket & trailing escape rejected
    let rc1 = text_glob::match_glob("[abc", "a", m);
    assert(rc1 == 1 && !m && text_glob::glob_diagnostic(rc1) == "malformed glob pattern");
    let rc2 = text_glob::match_glob("abc\\", "abc", m);
    assert(rc2 == 1 && !m);

    // 03: empty pattern matches only empty text
    assert(text_glob::match_glob("", "", m) == 0 && m);
    assert(text_glob::match_glob("", "a", m) == 0 && !m);

    // 04: literal character class items & ok diagnostic
    assert(text_glob::match_glob("[abc]x", "bx", m) == 0 && m);
    assert(text_glob::match_glob("[abc]x", "dx", m) == 0 && !m);
    assert(text_glob::glob_diagnostic(0) == "ok");
    print("E2E OK");
}
