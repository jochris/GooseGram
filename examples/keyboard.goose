import goosegram from "../";
import os;
import std;

fn main() {
    var bot, bot_ok = goosegram::bot_from_env();
    if !bot_ok || arg_count() < 2 {
        print("usage: BOT_TOKEN=... goose run ",
              "examples/keyboard.goose -- <chat-id>");
        exit(1);
    }
    var chat_text: u8[>..] = [];
    arg(1, chat_text);
    let chat_value, chat_ok = parse_int(chat_text);
    if !chat_ok {
        print("chat id must be a number");
        exit(1);
    }
    var keyboard = goosegram::inline_keyboard_new();
    goosegram::inline_keyboard_add_row(keyboard, [
        goosegram::callback_button("Menu", "menu"),
        goosegram::callback_button("Ping", "ping"),
    ]);
    goosegram::inline_keyboard_add_row(keyboard, [
        goosegram::url_button("Astralune", "https://astralune.cv"),
    ]);
    var options = goosegram::options_with_markup(
        goosegram::send_options_html(),
        goosegram::inline_keyboard_json(keyboard));
    let sent, error = goosegram::send_message(
        bot, goosegram::chat_id(chat_value),
        "<b>GooseGram</b>\nPilih menu di bawah.", options);
    if !goosegram::error_is_none(error) {
        print("sendMessage failed: ",
              goosegram::error_describe(error));
        exit(1);
    }
    print("sent keyboard message ", sent.message_id);
    print("run examples/polling.goose to receive the callback");
}
