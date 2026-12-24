import goosegram from "../";
import os;
import std;

fn main() {
    print(goosegram::library_name(), " ",
          goosegram::library_version());
    var bot, bot_ok = goosegram::bot_from_env();
    if !bot_ok {
        print("set BOT_TOKEN to call getMe");
        return;
    }
    let me, error = goosegram::get_me(bot);
    if !goosegram::error_is_none(error) {
        print("getMe failed: ", goosegram::error_describe(error));
        exit(1);
    }
    print("bot: @", me.username, " (", me.first_name, ")");
    print("can join groups: ", me.can_join_groups);
    print("supports inline queries: ", me.supports_inline_queries);
}
