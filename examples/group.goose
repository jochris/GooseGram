import goosegram from "../";
import os;
import std;

fn main() {
    var bot, bot_ok = goosegram::bot_from_env();
    if !bot_ok || arg_count() < 2 {
        print("usage: BOT_TOKEN=... goose run ",
              "examples/group.goose -- <chat-id>");
        exit(1);
    }
    var chat_text: u8[>..] = [];
    arg(1, chat_text);
    let chat_value, chat_ok = parse_int(chat_text);
    if !chat_ok {
        print("chat id must be a number");
        exit(1);
    }
    let chat = goosegram::chat_id(chat_value);
    let info, chat_error = goosegram::get_chat(bot, chat);
    if !goosegram::error_is_none(chat_error) {
        print("getChat failed: ",
              goosegram::error_describe(chat_error));
        exit(1);
    }
    print("chat: ", goosegram::chat_display_name(info), " (",
          goosegram::chat_kind_name(info.kind), ")");
    if info.description.len > 0 {
        print("description: ", info.description);
    }
    let count, count_error =
        goosegram::get_chat_member_count(bot, chat);
    if goosegram::error_is_none(count_error) {
        print("members: ", count);
    }
    let admins, admins_error =
        goosegram::get_chat_administrators(bot, chat);
    if !goosegram::error_is_none(admins_error) {
        print("getChatAdministrators failed: ",
              goosegram::error_describe(admins_error));
        exit(1);
    }
    print("administrators: ", admins.len);
    for i in admins.len {
        print("- ", goosegram::user_display_name(admins[i].user),
              " (", admins[i].status, ")");
    }
}
