namespace event_reactor;
import std;
import net;
import os;
root struct Reactor {
    handles: i64[64] = [0; 64], tokens: i64[64] = [0; 64], pending: i64[64] = [0; 64],
    serial:  i64     = 0, cursor: i64 = 0,
}
fn reactor_diagnostic(code: i64) -> const u8[:] {
    if code == -1 { return "invalid timeout"; } if code == -2 { return "poll error"; } if code == 0 { return "idle"; } return "ready";
}
fn register(r: Reactor&, handle: i64) -> i64 {
    if handle <= 0 || r.serial == 9223372036854775807 { return 0; }
    var free = -1;
    for i in 64 { if r.handles[i] == handle { return 0; } if r.handles[i] == 0 && free < 0 { free = i; } }
    if free < 0 { return 0; }
    r.serial += 1; r.handles[free] = handle; r.tokens[free] = r.serial; return r.serial;
}
fn cancel(r: Reactor&, token: i64) -> bool {
    if token <= 0 { return false; }
    for i in 64 { if r.tokens[i] == token { r.handles[i] = 0; r.tokens[i] = 0; return true; } } return false;
}
fn signal(r: Reactor&, token: i64) -> bool {
    if token <= 0 { return false; }
    for i in 64 { if r.tokens[i] == token { r.pending[i] = token; return true; } } return false;
}
fn take(r: Reactor&) -> i64 {
    for j in 64 {
        let i = (r.cursor + j) % 64; let queued = r.pending[i]; r.pending[i] = 0;
        if queued > 0 && queued == r.tokens[i] { r.cursor = (i + 1) % 64; return queued; }
    }
    return 0;
}
fn wait_ready(r: Reactor&, timeout_ms: i64) -> i64 {
    if timeout_ms < 0 || timeout_ms > 3600000 { return -1; }
    let start = clock_ns();
    loop {
        var staged = r.pending; var count = 0; var active = false;
        for i in 64 {
            if r.handles[i] == 0 { continue; } active = true;
            let rc = net::poll_read(r.handles[i], 0); if rc < 0 { return -2; }
            if rc == 1 { staged[i] = r.tokens[i]; }
            if staged[i] == r.tokens[i] { count += 1; }
        }
        if count > 0 { r.pending = staged; return count; }
        if !active || (clock_ns() - start) / 1000000 >= timeout_ms { return 0; }
        sleep_ms(1);
    }
}
