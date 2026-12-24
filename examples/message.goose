import goosegram from "../";
import os;
import std;

fn main() {
    var bot, bot_ok = goosegram::bot_from_env();
    if !bot_ok || arg_count() < 3 {
        print("usage: BOT_TOKEN=... goose run ",
              "examples/message.goose -- <chat-id> <text>");
        exit(1);
    }
    var chat_text: u8[>..] = [];
    arg(1, chat_text);
    let chat_value, chat_ok = parse_int(chat_text);
    if !chat_ok {
        print("chat id must be a number");
        exit(1);
    }
    var text: u8[>..] = [];
    for i in 2..arg_count() {
        var argument: u8[>..] = [];
        arg(i, argument);
        if text.len > 0 { text.append(" "); }
        text.append(argument);
    }
    let chat = goosegram::chat_id(chat_value);
    goosegram::send_chat_action(bot, chat,
                                goosegram::ChatAction.Typing);
    let sent, error = goosegram::send_message(bot, chat, text);
    if !goosegram::error_is_none(error) {
        print("sendMessage failed: ",
              goosegram::error_describe(error));
        exit(1);
    }
    print("sent message ", sent.message_id, " to chat ",
          sent.chat.id);
}
