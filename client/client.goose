import os;
import std;

namespace goosegram;

struct Bot {
    token:      u8[..128]  = "",
    options:    BotOptions = BotOptions {},
    offset:     i64        = 0,
    last_error: TgError    = TgError {},
    me:         User       = User {},
    has_me:     bool       = false,
}

fn new_bot(token: u8[:]) -> Bot, bool {
    return new_bot_with_options(token, default_options());
}

fn new_bot_with_options(token: u8[:], options: BotOptions) -> Bot, bool {
    var bot = Bot {};
    bot.token = trunc_str(token, 128);
    bot.options = options_normalize(options);
    set_log_level(bot.options.log_level);
    if token.len == 0 || token.len > 128 ||
       find(token, ":") <= 0 {
        bot.last_error = tg_error(ErrorKind.InvalidArgument,
                                  "bot token is missing or malformed");
        return bot, false;
    }
    return bot, true;
}

fn bot_from_env() -> Bot, bool {
    return bot_from_env_named(DEFAULT_TOKEN_ENV);
}

fn bot_from_env_named(env_name: u8[:]) -> Bot, bool {
    var token: u8[>..] = [];
    if !env(env_name, token) || token.len == 0 {
        var bot = Bot {};
        bot.last_error = tg_error(ErrorKind.InvalidArgument,
                                  "bot token env is not set");
        return bot, false;
    }
    return new_bot(token);
}

fn bot_is_valid(bot: Bot&) -> bool {
    return bot.token.len > 0 && find(bot.token, ":") > 0 &&
           options_is_valid(bot.options);
}

fn bot_error(bot: Bot&) -> TgError {
    return bot.last_error;
}

fn bot_clear_error(bot: Bot&) {
    bot.last_error = no_error();
}

fn bot_set_error(bot: Bot&, error: TgError) {
    bot.last_error = error;
    log_tg_error(error);
}

fn bot_api_path(bot: Bot&, method: u8[:]) -> u8[>..] {
    var path: u8[>..] = [];
    path.append("/bot");
    path.append(bot.token);
    path.append("/");
    path.append(method);
    return path;
}

fn bot_file_path(bot: Bot&, file_path: u8[:]) -> u8[>..] {
    var path: u8[>..] = [];
    path.append("/file/bot");
    path.append(bot.token);
    path.append("/");
    path.append(file_path);
    return path;
}

fn bot_masked_token(bot: Bot&) -> u8[>..] {
    var out: u8[>..] = [];
    let colon = find(bot.token, ":");
    if colon > 0 {
        out.append(bot.token[..colon]);
        out.append(":***");
    } else if bot.token.len > 0 {
        out.append("***");
    }
    return out;
}
