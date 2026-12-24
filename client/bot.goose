namespace goosegram;

fn get_me(bot: Bot&) -> User, TgError {
    let result, error = call_no_params(bot, "getMe");
    if !error_is_none(error) { return User {}, error; }
    let user, parsed = parse_user(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a user result");
        bot_set_error(bot, protocol);
        return User {}, protocol;
    }
    bot.me = user;
    bot.has_me = true;
    return user, no_error();
}

fn log_out(bot: Bot&) -> bool, TgError {
    let value, error = call_bool(bot, "logOut", "{}");
    http_pool_drop();
    return value, error;
}

fn close_bot(bot: Bot&) -> bool, TgError {
    let value, error = call_bool(bot, "close", "{}");
    http_pool_drop();
    return value, error;
}

fn set_my_commands(bot: Bot&, commands: BotCommand[:],
                   scope_json: u8[:] = "",
                   language_code: u8[:] = "") -> bool, TgError {
    var list: u8[>..] = [];
    list.append("[");
    for i in commands.len {
        if i > 0 { list.append(","); }
        list.append("{");
        var command_params = params_new();
        param_str(command_params, "command", commands[i].command);
        param_str(command_params, "description",
                  commands[i].description);
        let encoded = params_finish(command_params);
        list.append(encoded[1..encoded.len - 1]);
        list.append("}");
    }
    list.append("]");
    var params = params_new();
    param_raw(params, "commands", list);
    param_raw_if(params, "scope", scope_json);
    param_str_if(params, "language_code", language_code);
    return call_bool_params(bot, "setMyCommands", params);
}

fn delete_my_commands(bot: Bot&, scope_json: u8[:] = "",
                      language_code: u8[:] = "") -> bool, TgError {
    var params = params_new();
    param_raw_if(params, "scope", scope_json);
    param_str_if(params, "language_code", language_code);
    return call_bool_params(bot, "deleteMyCommands", params);
}

fn get_my_commands(bot: Bot&, scope_json: u8[:] = "",
                   language_code: u8[:] = "")
    -> BotCommand[>..], TgError {
    var commands: BotCommand[>..] = [];
    var params = params_new();
    param_raw_if(params, "scope", scope_json);
    param_str_if(params, "language_code", language_code);
    let result, error = call_params(bot, "getMyCommands", params);
    if !error_is_none(error) { return commands, error; }
    let parsed_commands, parsed = parse_bot_commands(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a command list result");
        bot_set_error(bot, protocol);
        return commands, protocol;
    }
    return parsed_commands, no_error();
}

fn command_scope_default() -> u8[>..] {
    var out: u8[>..] = [];
    out.append("{\"type\":\"default\"}");
    return out;
}

fn command_scope_all_private_chats() -> u8[>..] {
    var out: u8[>..] = [];
    out.append("{\"type\":\"all_private_chats\"}");
    return out;
}

fn command_scope_all_group_chats() -> u8[>..] {
    var out: u8[>..] = [];
    out.append("{\"type\":\"all_group_chats\"}");
    return out;
}

fn command_scope_all_chat_administrators() -> u8[>..] {
    var out: u8[>..] = [];
    out.append("{\"type\":\"all_chat_administrators\"}");
    return out;
}

fn command_scope_chat(chat: ChatId) -> u8[>..] {
    var params = params_new();
    param_str(params, "type", "chat");
    param_chat(params, "chat_id", chat);
    return params_finish(params);
}

fn command_scope_chat_member(chat: ChatId, user_id: i64) -> u8[>..] {
    var params = params_new();
    param_str(params, "type", "chat_member");
    param_chat(params, "chat_id", chat);
    param_int(params, "user_id", user_id);
    return params_finish(params);
}

fn set_my_name(bot: Bot&, name: u8[:],
               language_code: u8[:] = "") -> bool, TgError {
    var params = params_new();
    param_str(params, "name", name);
    param_str_if(params, "language_code", language_code);
    return call_bool_params(bot, "setMyName", params);
}

fn get_my_name(bot: Bot&, language_code: u8[:] = "")
    -> u8[>..], TgError {
    var empty: u8[>..] = [];
    var params = params_new();
    param_str_if(params, "language_code", language_code);
    let result, error = call_params(bot, "getMyName", params);
    if !error_is_none(error) { return empty, error; }
    let raw, found = json_member_raw(result, "name");
    if !found {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a name result");
        bot_set_error(bot, protocol);
        return empty, protocol;
    }
    let value, parsed = result_as_string(raw);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a name result");
        bot_set_error(bot, protocol);
        return empty, protocol;
    }
    return value, no_error();
}

fn set_my_description(bot: Bot&, description: u8[:],
                      language_code: u8[:] = "") -> bool, TgError {
    var params = params_new();
    param_str(params, "description", description);
    param_str_if(params, "language_code", language_code);
    return call_bool_params(bot, "setMyDescription", params);
}

fn get_my_description(bot: Bot&, language_code: u8[:] = "")
    -> u8[>..], TgError {
    var empty: u8[>..] = [];
    var params = params_new();
    param_str_if(params, "language_code", language_code);
    let result, error = call_params(bot, "getMyDescription", params);
    if !error_is_none(error) { return empty, error; }
    let raw, found = json_member_raw(result, "description");
    if !found {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a description result");
        bot_set_error(bot, protocol);
        return empty, protocol;
    }
    let value, parsed = result_as_string(raw);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a description result");
        bot_set_error(bot, protocol);
        return empty, protocol;
    }
    return value, no_error();
}

fn set_my_short_description(bot: Bot&, description: u8[:],
                            language_code: u8[:] = "")
    -> bool, TgError {
    var params = params_new();
    param_str(params, "short_description", description);
    param_str_if(params, "language_code", language_code);
    return call_bool_params(bot, "setMyShortDescription", params);
}

fn get_my_short_description(bot: Bot&, language_code: u8[:] = "")
    -> u8[>..], TgError {
    var empty: u8[>..] = [];
    var params = params_new();
    param_str_if(params, "language_code", language_code);
    let result, error =
        call_params(bot, "getMyShortDescription", params);
    if !error_is_none(error) { return empty, error; }
    let raw, found = json_member_raw(result, "short_description");
    if !found {
        let protocol = tg_error(
            ErrorKind.Protocol, "expected a short description result");
        bot_set_error(bot, protocol);
        return empty, protocol;
    }
    let value, parsed = result_as_string(raw);
    if !parsed {
        let protocol = tg_error(
            ErrorKind.Protocol, "expected a short description result");
        bot_set_error(bot, protocol);
        return empty, protocol;
    }
    return value, no_error();
}

fn set_chat_menu_button(bot: Bot&, chat: ChatId,
                        menu_button_json: u8[:]) -> bool, TgError {
    var params = params_new();
    if chat_id_is_valid(chat) {
        param_chat(params, "chat_id", chat);
    }
    param_raw(params, "menu_button", menu_button_json);
    return call_bool_params(bot, "setChatMenuButton", params);
}

fn get_chat_menu_button(bot: Bot&, chat: ChatId)
    -> u8[>..], TgError {
    var params = params_new();
    if chat_id_is_valid(chat) {
        param_chat(params, "chat_id", chat);
    }
    return call_params(bot, "getChatMenuButton", params);
}

fn set_my_default_administrator_rights(
    bot: Bot&, rights: ChatAdministratorRights,
    for_channels: bool = false) -> bool, TgError {
    var rights_params = params_new();
    param_bool_if(rights_params, "is_anonymous", rights.is_anonymous);
    param_bool_if(rights_params, "can_manage_chat",
                  rights.can_manage_chat);
    param_bool_if(rights_params, "can_delete_messages",
                  rights.can_delete_messages);
    param_bool_if(rights_params, "can_manage_video_chats",
                  rights.can_manage_video_chats);
    param_bool_if(rights_params, "can_restrict_members",
                  rights.can_restrict_members);
    param_bool_if(rights_params, "can_promote_members",
                  rights.can_promote_members);
    param_bool_if(rights_params, "can_change_info",
                  rights.can_change_info);
    param_bool_if(rights_params, "can_invite_users",
                  rights.can_invite_users);
    param_bool_if(rights_params, "can_post_messages",
                  rights.can_post_messages);
    param_bool_if(rights_params, "can_edit_messages",
                  rights.can_edit_messages);
    param_bool_if(rights_params, "can_pin_messages",
                  rights.can_pin_messages);
    param_bool_if(rights_params, "can_post_stories",
                  rights.can_post_stories);
    param_bool_if(rights_params, "can_edit_stories",
                  rights.can_edit_stories);
    param_bool_if(rights_params, "can_delete_stories",
                  rights.can_delete_stories);
    param_bool_if(rights_params, "can_manage_topics",
                  rights.can_manage_topics);
    let rights_json = params_finish(rights_params);
    var params = params_new();
    param_raw(params, "rights", rights_json);
    param_bool_if(params, "for_channels", for_channels);
    return call_bool_params(
        bot, "setMyDefaultAdministratorRights", params);
}
