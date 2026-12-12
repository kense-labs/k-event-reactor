import std;
import event_reactor from "..";
import net;
import os;
fn main() {
    let l = net::listen_tcp("127.0.0.1", 0); assert(l > 0); defer net::close(l);
    let a = net::connect_tcp("127.0.0.1", net::local_port(l), 1000); defer net::close(a); let x = net::accept(l, 1000); defer net::close(x);
    let b = net::connect_tcp("127.0.0.1", net::local_port(l), 1000); defer net::close(b); let y = net::accept(l, 1000); defer net::close(y);
    var r = event_reactor::Reactor { .. }; let first = event_reactor::register(r, x); let second = event_reactor::register(r, y);
    assert(first > 0 && second > 0 && event_reactor::wait_ready(r, 0) == 0);
    assert(net::write_all(a, "x") && net::write_all(b, "y"));
    assert(net::poll_read(x, 500) == 1 && net::poll_read(y, 500) == 1);
    let start = clock_ns(); assert(event_reactor::wait_ready(r, 1000) == 2 && clock_ns() - start < 1000000000);
    assert(event_reactor::cancel(r, first)); let again = event_reactor::register(r, x);
    assert(again != first && event_reactor::take(r) == second && event_reactor::take(r) == 0);
    assert(event_reactor::cancel(r, second) && event_reactor::wait_ready(r, 1000) == 1 && event_reactor::take(r) == again);
    assert(event_reactor::cancel(r, again) && !event_reactor::cancel(r, first));
    assert(event_reactor::reactor_diagnostic(event_reactor::wait_ready(r, -1)) == "invalid timeout");
    for j in 2000 { let t = event_reactor::register(r, x); assert(event_reactor::signal(r, t) && event_reactor::cancel(r, t) && event_reactor::take(r) == 0); }
    print("E2E OK");
}
