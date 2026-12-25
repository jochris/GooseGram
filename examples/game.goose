import goosegram from "../";
import os;
import std;

fn main() {
    var bot, bot_ok = goosegram::bot_from_env();
    if !bot_ok || arg_count() < 3 {
        print("usage: set BOT_TOKEN, then goose ",
              "examples/game.goose -- <chat-id> ",
              "<game-short-name>");
        exit(1);
    }
    var chat_text: u8[>..] = [];
    arg(1, chat_text);
    let chat_value, chat_ok = parse_int(chat_text);
    if !chat_ok {
        print("chat id must be a number");
        exit(1);
    }
    var game_short_name: u8[>..] = [];
    arg(2, game_short_name);
    let chat = goosegram::chat_id(chat_value);
    let sent, error = goosegram::send_game(bot, chat, game_short_name);
    if !goosegram::error_is_none(error) {
        print("sendGame failed: ",
              goosegram::error_describe(error));
        exit(1);
    }
    print("sent game message ", sent.message_id);
}
