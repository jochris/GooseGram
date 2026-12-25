namespace goosegram;

struct GameScoreOptions {
    force:                bool = false,
    disable_edit_message: bool = false,
}

fn send_game(bot: Bot&, chat: ChatId, game_short_name: u8[:],
             options: SendOptions = SendOptions {})
    -> Message, TgError {
    if game_short_name.len == 0 {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "game short name is required");
        bot_set_error(bot, failed);
        return Message {}, failed;
    }
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_str(params, "game_short_name", game_short_name);
    params_send_options(params, options);
    return call_message_params(bot, "sendGame", params);
}

fn params_game_score_options(params: Params&,
                             options: GameScoreOptions) {
    param_bool_if(params, "force", options.force);
    param_bool_if(params, "disable_edit_message",
                  options.disable_edit_message);
}

fn game_score_validate(user_id: i64, score: i64) -> TgError {
    if user_id == 0 {
        return tg_error(ErrorKind.InvalidArgument,
                        "user id is required");
    }
    if score < 0 {
        return tg_error(ErrorKind.InvalidArgument,
                        "score must not be negative");
    }
    return no_error();
}

fn set_game_score(bot: Bot&, user_id: i64, score: i64,
                  chat: ChatId, message_id: i64,
                  options: GameScoreOptions = GameScoreOptions {})
    -> Message, TgError {
    let invalid = game_score_validate(user_id, score);
    if !error_is_none(invalid) {
        bot_set_error(bot, invalid);
        return Message {}, invalid;
    }
    if !chat_id_is_valid(chat) {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "chat id is required");
        bot_set_error(bot, failed);
        return Message {}, failed;
    }
    if message_id == 0 {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "message id is required");
        bot_set_error(bot, failed);
        return Message {}, failed;
    }
    var params = params_new();
    param_int(params, "user_id", user_id);
    param_int(params, "score", score);
    param_chat(params, "chat_id", chat);
    param_int(params, "message_id", message_id);
    params_game_score_options(params, options);
    let result, error = call_params(bot, "setGameScore", params);
    if !error_is_none(error) { return Message {}, error; }
    if result == "true" {
        return Message {}, no_error();
    }
    let message, parsed = parse_message(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a message result");
        bot_set_error(bot, protocol);
        return Message {}, protocol;
    }
    return message, no_error();
}

fn set_inline_game_score(bot: Bot&, user_id: i64, score: i64,
                         inline_message_id: u8[:],
                         options:           GameScoreOptions =
                             GameScoreOptions {})
    -> bool, TgError {
    let invalid = game_score_validate(user_id, score);
    if !error_is_none(invalid) {
        bot_set_error(bot, invalid);
        return false, invalid;
    }
    if inline_message_id.len == 0 {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "inline message id is required");
        bot_set_error(bot, failed);
        return false, failed;
    }
    var params = params_new();
    param_int(params, "user_id", user_id);
    param_int(params, "score", score);
    param_str(params, "inline_message_id", inline_message_id);
    params_game_score_options(params, options);
    return call_bool_params(bot, "setGameScore", params);
}

fn get_game_high_scores(bot: Bot&, user_id: i64, chat: ChatId,
                        message_id: i64)
    -> GameHighScore[>..], TgError {
    var empty: GameHighScore[>..] = [];
    if user_id == 0 {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "user id is required");
        bot_set_error(bot, failed);
        return empty, failed;
    }
    if !chat_id_is_valid(chat) {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "chat id is required");
        bot_set_error(bot, failed);
        return empty, failed;
    }
    if message_id == 0 {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "message id is required");
        bot_set_error(bot, failed);
        return empty, failed;
    }
    var params = params_new();
    param_int(params, "user_id", user_id);
    param_chat(params, "chat_id", chat);
    param_int(params, "message_id", message_id);
    let result, error = call_params(bot, "getGameHighScores",
                                    params);
    if !error_is_none(error) { return empty, error; }
    let scores, parsed = parse_game_high_scores(result);
    if !parsed {
        let protocol = tg_error(
            ErrorKind.Protocol,
            "expected a game high scores result");
        bot_set_error(bot, protocol);
        return empty, protocol;
    }
    return scores, no_error();
}

fn get_inline_game_high_scores(bot: Bot&, user_id: i64,
                               inline_message_id: u8[:])
    -> GameHighScore[>..], TgError {
    var empty: GameHighScore[>..] = [];
    if user_id == 0 {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "user id is required");
        bot_set_error(bot, failed);
        return empty, failed;
    }
    if inline_message_id.len == 0 {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "inline message id is required");
        bot_set_error(bot, failed);
        return empty, failed;
    }
    var params = params_new();
    param_int(params, "user_id", user_id);
    param_str(params, "inline_message_id", inline_message_id);
    let result, error = call_params(bot, "getGameHighScores",
                                    params);
    if !error_is_none(error) { return empty, error; }
    let scores, parsed = parse_game_high_scores(result);
    if !parsed {
        let protocol = tg_error(
            ErrorKind.Protocol,
            "expected a game high scores result");
        bot_set_error(bot, protocol);
        return empty, protocol;
    }
    return scores, no_error();
}
