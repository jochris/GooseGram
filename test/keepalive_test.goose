import goosegram from "../";
import os;
import std;

fn stats_connections(port: i64) -> i64 {
    let response = goosegram::http_request(
        "127.0.0.1", port, false, "GET", "/__stats", "", "", 5000);
    assert(goosegram::error_is_none(response.error));
    let marker = find(response.body, "\"connections\": ");
    assert(marker >= 0);
    var value:  i64 = 0;
    var digits: i64 = 0;
    for i in marker + 15..response.body.len {
        let byte = response.body[i];
        if byte < '0' || byte > '9' { break; }
        value = value * 10 + byte - '0';
        digits += 1;
    }
    assert(digits > 0);
    return value;
}

fn main() {
    var port_text: u8[>..] = [];
    if !env("MOCK_PORT", port_text) || port_text.len == 0 {
        print("MOCK_PORT is not set");
        exit(1);
    }
    let port, port_ok = parse_int(port_text);
    assert(port_ok && port > 0);
    var options = goosegram::local_options(port);
    options.timeout_ms = 5000;
    options.max_retries = 0;
    var bot, bot_ok = goosegram::new_bot_with_options(
        "123456:ABC-DEF", options);
    assert(bot_ok);

    let before = stats_connections(port);
    for i in 5 {
        let sent, error = goosegram::send_message(
            bot, goosegram::chat_id(42), "bench");
        assert(goosegram::error_is_none(error));
        assert(sent.message_id == 77);
    }
    let chunked, chunked_error = goosegram::send_message(
        bot, goosegram::chat_id(42), "chunked");
    assert(goosegram::error_is_none(chunked_error));
    assert(chunked.message_id == 79);
    let me, me_error = goosegram::get_me(bot);
    assert(goosegram::error_is_none(me_error));
    assert(me.username == "GooseGramMockBot");
    assert(stats_connections(port) == before);

    let closed, closed_error = goosegram::send_message(
        bot, goosegram::chat_id(42), "close-after");
    assert(goosegram::error_is_none(closed_error));
    assert(closed.message_id == 80);
    let again, again_error = goosegram::send_message(
        bot, goosegram::chat_id(42), "bench");
    assert(goosegram::error_is_none(again_error));
    assert(again.message_id == 77);
    assert(stats_connections(port) == before + 1);

    let dropped, dropped_error = goosegram::send_message(
        bot, goosegram::chat_id(42), "drop-after");
    assert(goosegram::error_is_none(dropped_error));
    assert(dropped.message_id == 81);
    sleep_ms(100);
    let revived, revived_error = goosegram::send_message(
        bot, goosegram::chat_id(42), "bench");
    assert(goosegram::error_is_none(revived_error));
    assert(revived.message_id == 77);
    assert(stats_connections(port) == before + 2);
    print("keepalive tests ok");
}
