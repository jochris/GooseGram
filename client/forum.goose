namespace goosegram;

fn forum_topic_invalid(bot: Bot&, message: u8[:])
    -> ForumTopic, TgError {
    let failed = tg_error(ErrorKind.InvalidArgument, message);
    bot_set_error(bot, failed);
    return ForumTopic {}, failed;
}

fn forum_invalid(bot: Bot&, message: u8[:]) -> bool, TgError {
    let failed = tg_error(ErrorKind.InvalidArgument, message);
    bot_set_error(bot, failed);
    return false, failed;
}

fn create_forum_topic(bot: Bot&, chat: ChatId, name: u8[:],
                      options: ForumTopicOptions =
                          ForumTopicOptions {})
    -> ForumTopic, TgError {
    var topic_name: u8[>..] = [];
    if name.len > 0 {
        topic_name.append(name);
    } else {
        topic_name.append(options.name);
    }
    if topic_name.len == 0 {
        return forum_topic_invalid(bot,
                                   "forum topic name is required");
    }
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_str(params, "name", topic_name);
    param_int_if(params, "icon_color", options.icon_color);
    param_str_if(params, "icon_custom_emoji_id",
                 options.icon_custom_emoji_id);
    let result, error =
        call_params(bot, "createForumTopic", params);
    if !error_is_none(error) { return ForumTopic {}, error; }
    let topic, parsed = parse_forum_topic(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a forum topic result");
        bot_set_error(bot, protocol);
        return ForumTopic {}, protocol;
    }
    return topic, no_error();
}

fn edit_forum_topic(bot: Bot&, chat: ChatId,
                    message_thread_id: i64,
                    options: ForumTopicOptions) -> bool, TgError {
    if message_thread_id == 0 {
        return forum_invalid(bot,
                             "message_thread_id is required");
    }
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "message_thread_id", message_thread_id);
    param_str_if(params, "name", options.name);
    if options.clear_icon_custom_emoji_id {
        param_str(params, "icon_custom_emoji_id", "");
    } else {
        param_str_if(params, "icon_custom_emoji_id",
                     options.icon_custom_emoji_id);
    }
    return call_bool_params(bot, "editForumTopic", params);
}

fn forum_topic_call(bot: Bot&, method: u8[:], chat: ChatId,
                    message_thread_id: i64) -> bool, TgError {
    if message_thread_id == 0 {
        return forum_invalid(bot,
                             "message_thread_id is required");
    }
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "message_thread_id", message_thread_id);
    return call_bool_params(bot, method, params);
}

fn close_forum_topic(bot: Bot&, chat: ChatId,
                     message_thread_id: i64) -> bool, TgError {
    return forum_topic_call(bot, "closeForumTopic", chat,
                            message_thread_id);
}

fn reopen_forum_topic(bot: Bot&, chat: ChatId,
                      message_thread_id: i64) -> bool, TgError {
    return forum_topic_call(bot, "reopenForumTopic", chat,
                            message_thread_id);
}

fn delete_forum_topic(bot: Bot&, chat: ChatId,
                      message_thread_id: i64) -> bool, TgError {
    return forum_topic_call(bot, "deleteForumTopic", chat,
                            message_thread_id);
}

fn unpin_all_forum_topic_messages(bot: Bot&, chat: ChatId,
                                  message_thread_id: i64)
    -> bool, TgError {
    return forum_topic_call(bot, "unpinAllForumTopicMessages",
                            chat, message_thread_id);
}

fn edit_general_forum_topic(bot: Bot&, chat: ChatId, name: u8[:])
    -> bool, TgError {
    if name.len == 0 {
        return forum_invalid(bot,
                             "forum topic name is required");
    }
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_str(params, "name", name);
    return call_bool_params(bot, "editGeneralForumTopic", params);
}

fn general_forum_topic_call(bot: Bot&, method: u8[:],
                            chat: ChatId) -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    return call_bool_params(bot, method, params);
}

fn close_general_forum_topic(bot: Bot&, chat: ChatId)
    -> bool, TgError {
    return general_forum_topic_call(bot, "closeGeneralForumTopic",
                                    chat);
}

fn reopen_general_forum_topic(bot: Bot&, chat: ChatId)
    -> bool, TgError {
    return general_forum_topic_call(bot,
                                    "reopenGeneralForumTopic", chat);
}

fn hide_general_forum_topic(bot: Bot&, chat: ChatId)
    -> bool, TgError {
    return general_forum_topic_call(bot, "hideGeneralForumTopic",
                                    chat);
}

fn unhide_general_forum_topic(bot: Bot&, chat: ChatId)
    -> bool, TgError {
    return general_forum_topic_call(bot, "unhideGeneralForumTopic",
                                    chat);
}

fn unpin_all_general_forum_topic_messages(bot: Bot&, chat: ChatId)
    -> bool, TgError {
    return general_forum_topic_call(
        bot, "unpinAllGeneralForumTopicMessages", chat);
}
