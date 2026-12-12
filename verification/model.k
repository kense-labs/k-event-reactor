import std;
import event_reactor from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for ready in 16 { for cancelled in 16 {
        var r = event_reactor::Reactor { .. }; var tokens: i64[4] = [0; 4];
        for i in 4 {
            tokens[i] = event_reactor::register(r, i + 1);
            if (ready & (1 << i)) != 0 { assert(event_reactor::signal(r, tokens[i])); }
        }
        for i in 4 { if (cancelled & (1 << i)) != 0 { assert(event_reactor::cancel(r, tokens[i])); let t = event_reactor::register(r, i + 1); assert(t != tokens[i]); } }
        var seen = 0; var post = true;
        for j in 4 { let current = event_reactor::take(r); if current == 0 { break; } var found = false;
            for i in 4 { if current == tokens[i] { found = true; if (seen & (1 << i)) != 0 { post = false; } seen |= 1 << i; } }
            if !found { post = false; }
        }
        let expected = ready & (15 - cancelled);
        law(k, expected != 0, seen != 0, post && seen == expected && event_reactor::take(r) == 0); k += 1;
    } }
}
