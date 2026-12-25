import goosegram from "../";
import os;
import std;

fn main() {
    var bot, bot_ok = goosegram::bot_from_env();
    if !bot_ok || arg_count() < 2 {
        print("usage: set BOT_TOKEN, then goose ",
              "examples/forum.goose -- <chat-id> [topic-name]");
        exit(1);
    }
    var chat_text: u8[>..] = [];
    arg(1, chat_text);
    let chat_value, chat_ok = parse_int(chat_text);
    if !chat_ok {
        print("chat id must be a number");
        exit(1);
    }
    var name: u8[>..] = [];
    name.append("Topik baru");
    if arg_count() >= 3 {
        name = [];
        for i in 2..arg_count() {
            var argument: u8[>..] = [];
            arg(i, argument);
            if name.len > 0 { name.append(" "); }
            name.append(argument);
        }
    }
    let chat = goosegram::chat_id(chat_value);
    let topic, error = goosegram::create_forum_topic(bot, chat, name);
    if !goosegram::error_is_none(error) {
        print("createForumTopic failed: ",
              goosegram::error_describe(error));
        exit(1);
    }
    print("created topic ", topic.name,
          " with message_thread_id ", topic.message_thread_id);
}
