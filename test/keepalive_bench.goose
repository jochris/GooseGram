import goosegram from "../";
import os;
import std;

fn main() {
    var port_text: u8[>..] = [];
    if !env("MOCK_PORT", port_text) || port_text.len == 0 {
        print("MOCK_PORT is not set");
        exit(1);
    }
    let port, port_ok = parse_int(port_text);
    assert(port_ok && port > 0);
    var count: i64 = 30;
    if arg_count() > 1 {
        var count_text: u8[>..] = [];
        arg(1, count_text);
        let parsed, parsed_ok = parse_int(count_text);
        if parsed_ok && parsed > 0 { count = parsed; }
    }
    var options = goosegram::local_options(port);
    options.timeout_ms = 5000;
    options.max_retries = 0;
    var bot, bot_ok = goosegram::new_bot_with_options(
        "123456:ABC-DEF", options);
    assert(bot_ok);
    let started = time_ns();
    for i in count {
        let sent, error = goosegram::send_message(
            bot, goosegram::chat_id(42), "bench");
        assert(goosegram::error_is_none(error));
        assert(sent.message_id == 77);
    }
    let elapsed_ms = (time_ns() - started) / 1000000;
    print("requests ", count, " elapsed_ms ", elapsed_ms);
}
