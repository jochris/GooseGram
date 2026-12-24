import goosegram from "../";
import os;
import std;

fn handle_message(bot: goosegram::Bot&,
                  message: goosegram::Message&) {
    print("message ", message.message_id, " from ",
          message.from.first_name, ": ", message.text);
    let command, args, is_command =
        goosegram::message_command(message);
    if !is_command { return; }
    let chat = goosegram::chat_id(message.chat.id);
    if command == "start" {
        goosegram::send_message(bot, chat, "Halo, aku GooseGram.");
    } else if command == "ping" {
        goosegram::send_message(bot, chat, "pong");
    } else if command == "echo" {
        goosegram::send_message(bot, chat, args);
    }
}

fn main() {
    var bot, bot_ok = goosegram::bot_from_env();
    if !bot_ok {
        print("usage: BOT_TOKEN=... goose run examples/polling.goose");
        exit(1);
    }
    var rounds: i64 = 0;
    if arg_count() > 1 {
        var argument: u8[>..] = [];
        arg(1, argument);
        let parsed, parsed_ok = parse_int(argument);
        if parsed_ok && parsed > 0 { rounds = parsed; }
    }
    let me, me_error = goosegram::get_me(bot);
    if !goosegram::error_is_none(me_error) {
        print("getMe failed: ", goosegram::error_describe(me_error));
        exit(1);
    }
    print("polling as @", me.username);
    var round: i64 = 0;
    loop {
        let updates, error = goosegram::poll_updates(bot);
        if !goosegram::error_is_none(error) {
            print("poll failed: ", goosegram::error_describe(error));
            sleep_ms(1000);
        }
        for i in updates.len {
            var update = updates[i];
            print("update ", update.update_id, " ",
                  goosegram::update_kind_name(update.kind));
            if update.has_message {
                handle_message(bot, update.message);
            }
            if update.has_callback_query {
                print("callback: ", update.callback_query.data);
                goosegram::answer_callback_text(
                    bot, update.callback_query.id, "Siap");
            }
        }
        round += 1;
        if rounds > 0 && round >= rounds { break; }
    }
}
