import goosegram from "../";
import os;

fn main() {
    goosegram::mock_reset();
    var options = goosegram::mock_options();
    options.max_retries = 3;
    options.retry_delay_ms = 1;
    options.max_retry_wait_ms = 5000;
    var bot, bot_ok = goosegram::new_bot_with_options(
        "123456:ABC-DEF", options);
    assert(bot_ok);
    let chat = goosegram::chat_id(42);

    goosegram::mock_push_error(429, "Too Many Requests", 1);
    goosegram::mock_push_ok(
        "{\"message_id\":1,\"date\":1700000000,\"chat\":{\"id\":42,\"type\":\"private\"},\"text\":\"halo\"}");
    let started = time_ns() / 1000000;
    let sent, send_error = goosegram::send_message(bot, chat, "halo");
    let elapsed = time_ns() / 1000000 - started;
    assert(goosegram::error_is_none(send_error));
    assert(sent.message_id == 1);
    assert(goosegram::mock_request_count() == 2);
    assert(elapsed >= 900);

    goosegram::mock_reset();
    goosegram::mock_push_error(502, "Bad Gateway");
    goosegram::mock_push_error(502, "Bad Gateway");
    goosegram::mock_push_ok("true");
    let deleted, delete_error =
        goosegram::delete_message(bot, chat, 1);
    assert(goosegram::error_is_none(delete_error));
    assert(deleted);
    assert(goosegram::mock_request_count() == 3);

    goosegram::mock_reset();
    var no_retry_options = goosegram::mock_options();
    no_retry_options.max_retries = 0;
    var strict_bot, strict_ok = goosegram::new_bot_with_options(
        "123456:ABC-DEF", no_retry_options);
    assert(strict_ok);
    goosegram::mock_push_error(429, "Too Many Requests", 30);
    let _, limited_error =
        goosegram::send_message(strict_bot, chat, "halo");
    assert(limited_error.code == 429);
    assert(limited_error.retry_after == 30);
    assert(goosegram::mock_request_count() == 1);

    goosegram::mock_reset();
    goosegram::mock_push_error(401, "Unauthorized");
    let _, unauthorized_error = goosegram::get_me(bot);
    assert(unauthorized_error.kind ==
           goosegram::ErrorKind.Unauthorized);
    assert(goosegram::mock_request_count() == 1);
}
