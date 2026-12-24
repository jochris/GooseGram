import json;

namespace goosegram;

fn send_message(bot: Bot&, chat: ChatId, text: u8[:],
                options: SendOptions = SendOptions {})
    -> Message, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_str(params, "text", text);
    params_send_options(params, options);
    return call_message_params(bot, "sendMessage", params);
}

fn send_message_html(bot: Bot&, chat: ChatId, text: u8[:])
    -> Message, TgError {
    return send_message(bot, chat, text, send_options_html());
}

fn send_message_markdown(bot: Bot&, chat: ChatId, text: u8[:])
    -> Message, TgError {
    return send_message(bot, chat, text, send_options_markdown());
}

fn reply_message(bot: Bot&, message: Message&, text: u8[:],
                 options: SendOptions = SendOptions {})
    -> Message, TgError {
    var reply_options = options;
    reply_options.reply_to_message_id = message.message_id;
    return send_message(bot, chat_id(message.chat.id), text,
                        reply_options);
}

fn forward_message(bot: Bot&, chat: ChatId, from_chat: ChatId,
                   message_id: i64,
                   options: SendOptions = SendOptions {})
    -> Message, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_chat(params, "from_chat_id", from_chat);
    param_int(params, "message_id", message_id);
    param_int_if(params, "message_thread_id",
                 options.message_thread_id);
    param_bool_if(params, "disable_notification",
                  options.disable_notification);
    param_bool_if(params, "protect_content", options.protect_content);
    return call_message_params(bot, "forwardMessage", params);
}

fn forward_messages(bot: Bot&, chat: ChatId, from_chat: ChatId,
                    message_ids: i64[:],
                    options: SendOptions = SendOptions {})
    -> i64[>..], TgError {
    var ids:  i64[>..] = [];
    var list: u8[>..]  = [];
    list.append("[");
    for i in message_ids.len {
        if i > 0 { list.append(","); }
        format(list, message_ids[i]);
    }
    list.append("]");
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_chat(params, "from_chat_id", from_chat);
    param_raw(params, "message_ids", list);
    param_int_if(params, "message_thread_id",
                 options.message_thread_id);
    param_bool_if(params, "disable_notification",
                  options.disable_notification);
    param_bool_if(params, "protect_content", options.protect_content);
    let result, error = call_params(bot, "forwardMessages", params);
    if !error_is_none(error) { return ids, error; }
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(result, doc, decoded);
    if parse_error.len > 0 || !root {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a message id list result");
        bot_set_error(bot, protocol);
        return ids, protocol;
    }
    var child = root.first;
    while child {
        ids.push(node_int(child, "message_id"));
        child .= child.next;
    }
    return ids, no_error();
}

fn copy_message(bot: Bot&, chat: ChatId, from_chat: ChatId,
                message_id: i64,
                options: SendOptions = SendOptions {})
    -> i64, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_chat(params, "from_chat_id", from_chat);
    param_int(params, "message_id", message_id);
    params_send_options(params, options);
    let result, error = call_params(bot, "copyMessage", params);
    if !error_is_none(error) { return 0, error; }
    let raw, found = json_member_raw(result, "message_id");
    if !found {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a message id result");
        bot_set_error(bot, protocol);
        return 0, protocol;
    }
    let value, parsed = result_as_int(raw);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a message id result");
        bot_set_error(bot, protocol);
        return 0, protocol;
    }
    return value, no_error();
}

fn copy_messages(bot: Bot&, chat: ChatId, from_chat: ChatId,
                 message_ids: i64[:],
                 options: SendOptions = SendOptions {})
    -> i64[>..], TgError {
    var ids:  i64[>..] = [];
    var list: u8[>..]  = [];
    list.append("[");
    for i in message_ids.len {
        if i > 0 { list.append(","); }
        format(list, message_ids[i]);
    }
    list.append("]");
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_chat(params, "from_chat_id", from_chat);
    param_raw(params, "message_ids", list);
    param_int_if(params, "message_thread_id",
                 options.message_thread_id);
    param_bool_if(params, "disable_notification",
                  options.disable_notification);
    param_bool_if(params, "protect_content", options.protect_content);
    let result, error = call_params(bot, "copyMessages", params);
    if !error_is_none(error) { return ids, error; }
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(result, doc, decoded);
    if parse_error.len > 0 || !root {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a message id list result");
        bot_set_error(bot, protocol);
        return ids, protocol;
    }
    var child = root.first;
    while child {
        ids.push(node_int(child, "message_id"));
        child .= child.next;
    }
    return ids, no_error();
}

fn edit_message_text(bot: Bot&, chat: ChatId, message_id: i64,
                     text: u8[:],
                     options: SendOptions = SendOptions {})
    -> Message, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "message_id", message_id);
    param_str(params, "text", text);
    param_str_if(params, "parse_mode", options.parse_mode);
    if options.disable_web_page_preview {
        param_raw(params, "link_preview_options",
                  "{\"is_disabled\":true}");
    }
    param_raw_if(params, "reply_markup", options.reply_markup);
    return call_message_params(bot, "editMessageText", params);
}

fn edit_inline_message_text(bot: Bot&, inline_message_id: u8[:],
                            text: u8[:],
                            options: SendOptions = SendOptions {})
    -> bool, TgError {
    var params = params_new();
    param_str(params, "inline_message_id", inline_message_id);
    param_str(params, "text", text);
    param_str_if(params, "parse_mode", options.parse_mode);
    if options.disable_web_page_preview {
        param_raw(params, "link_preview_options",
                  "{\"is_disabled\":true}");
    }
    param_raw_if(params, "reply_markup", options.reply_markup);
    return call_bool_params(bot, "editMessageText", params);
}

fn edit_message_caption(bot: Bot&, chat: ChatId, message_id: i64,
                        caption: u8[:],
                        options: SendOptions = SendOptions {})
    -> Message, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "message_id", message_id);
    param_str(params, "caption", caption);
    param_str_if(params, "parse_mode", options.parse_mode);
    param_raw_if(params, "reply_markup", options.reply_markup);
    return call_message_params(bot, "editMessageCaption", params);
}

fn edit_message_reply_markup(bot: Bot&, chat: ChatId,
                             message_id: i64, markup_json: u8[:])
    -> Message, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "message_id", message_id);
    param_raw_if(params, "reply_markup", markup_json);
    return call_message_params(bot, "editMessageReplyMarkup", params);
}

fn delete_message(bot: Bot&, chat: ChatId, message_id: i64)
    -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "message_id", message_id);
    return call_bool_params(bot, "deleteMessage", params);
}

fn delete_messages(bot: Bot&, chat: ChatId, message_ids: i64[:])
    -> bool, TgError {
    var list: u8[>..] = [];
    list.append("[");
    for i in message_ids.len {
        if i > 0 { list.append(","); }
        format(list, message_ids[i]);
    }
    list.append("]");
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_raw(params, "message_ids", list);
    return call_bool_params(bot, "deleteMessages", params);
}

fn pin_chat_message(bot: Bot&, chat: ChatId, message_id: i64,
                    disable_notification: bool = false)
    -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "message_id", message_id);
    param_bool_if(params, "disable_notification",
                  disable_notification);
    return call_bool_params(bot, "pinChatMessage", params);
}

fn unpin_chat_message(bot: Bot&, chat: ChatId,
                      message_id: i64 = 0) -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int_if(params, "message_id", message_id);
    return call_bool_params(bot, "unpinChatMessage", params);
}

fn unpin_all_chat_messages(bot: Bot&, chat: ChatId)
    -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    return call_bool_params(bot, "unpinAllChatMessages", params);
}

fn send_chat_action(bot: Bot&, chat: ChatId, action: ChatAction,
                    message_thread_id: i64 = 0) -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_str(params, "action", chat_action_name(action));
    param_int_if(params, "message_thread_id", message_thread_id);
    return call_bool_params(bot, "sendChatAction", params);
}

fn send_dice(bot: Bot&, chat: ChatId, emoji: u8[:] = "",
             options: SendOptions = SendOptions {})
    -> Message, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_str_if(params, "emoji", emoji);
    params_send_options(params, options);
    return call_message_params(bot, "sendDice", params);
}

fn send_location(bot: Bot&, chat: ChatId, latitude: f64,
                 longitude: f64,
                 options: SendOptions = SendOptions {})
    -> Message, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_float(params, "latitude", latitude);
    param_float(params, "longitude", longitude);
    params_send_options(params, options);
    return call_message_params(bot, "sendLocation", params);
}

fn send_venue(bot: Bot&, chat: ChatId, latitude: f64,
              longitude: f64, title: u8[:], address: u8[:],
              options: SendOptions = SendOptions {})
    -> Message, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_float(params, "latitude", latitude);
    param_float(params, "longitude", longitude);
    param_str(params, "title", title);
    param_str(params, "address", address);
    params_send_options(params, options);
    return call_message_params(bot, "sendVenue", params);
}

fn send_contact(bot: Bot&, chat: ChatId, phone_number: u8[:],
                first_name: u8[:], last_name: u8[:] = "",
                options: SendOptions = SendOptions {})
    -> Message, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_str(params, "phone_number", phone_number);
    param_str(params, "first_name", first_name);
    param_str_if(params, "last_name", last_name);
    params_send_options(params, options);
    return call_message_params(bot, "sendContact", params);
}

fn send_poll(bot: Bot&, chat: ChatId, question: u8[:],
             poll_options: u8[:][:],
             options: PollOptions = PollOptions {})
    -> Message, TgError {
    var list: u8[>..] = [];
    list.append("[");
    for i in poll_options.len {
        if i > 0 { list.append(","); }
        list.append("{");
        json::format_key(list, "text");
        json::format_string(list, poll_options[i]);
        list.append("}");
    }
    list.append("]");
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_str(params, "question", question);
    param_raw(params, "options", list);
    param_bool(params, "is_anonymous", options.is_anonymous);
    param_str_if(params, "type", options.type_name);
    param_bool_if(params, "allows_multiple_answers",
                  options.allows_multiple_answers);
    if options.correct_option_id >= 0 {
        param_int(params, "correct_option_id",
                  options.correct_option_id);
    }
    param_str_if(params, "explanation", options.explanation);
    param_str_if(params, "explanation_parse_mode",
                 options.explanation_parse_mode);
    param_int_if(params, "open_period", options.open_period);
    param_int_if(params, "close_date", options.close_date);
    param_bool_if(params, "is_closed", options.is_closed);
    param_int_if(params, "message_thread_id",
                 options.message_thread_id);
    if options.reply_to_message_id != 0 {
        var reply: u8[>..] = [];
        reply.append("{\"message_id\":");
        format(reply, options.reply_to_message_id);
        reply.append("}");
        param_raw(params, "reply_parameters", reply);
    }
    param_bool_if(params, "disable_notification",
                  options.disable_notification);
    param_bool_if(params, "protect_content", options.protect_content);
    param_raw_if(params, "reply_markup", options.reply_markup);
    return call_message_params(bot, "sendPoll", params);
}

fn stop_poll(bot: Bot&, chat: ChatId, message_id: i64,
             markup_json: u8[:] = "") -> Poll, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "message_id", message_id);
    param_raw_if(params, "reply_markup", markup_json);
    let result, error = call_params(bot, "stopPoll", params);
    if !error_is_none(error) { return Poll {}, error; }
    let poll, parsed = parse_poll(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a poll result");
        bot_set_error(bot, protocol);
        return Poll {}, protocol;
    }
    return poll, no_error();
}

fn set_message_reaction(bot: Bot&, chat: ChatId, message_id: i64,
                        emoji: u8[:], is_big: bool = false)
    -> bool, TgError {
    var reaction: u8[>..] = [];
    if emoji.len > 0 {
        reaction.append("[{\"type\":\"emoji\",\"emoji\":");
        json::format_string(reaction, emoji);
        reaction.append("}]");
    } else {
        reaction.append("[]");
    }
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "message_id", message_id);
    param_raw(params, "reaction", reaction);
    param_bool_if(params, "is_big", is_big);
    return call_bool_params(bot, "setMessageReaction", params);
}
