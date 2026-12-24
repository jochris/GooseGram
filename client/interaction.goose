namespace goosegram;

struct CallbackAnswerOptions {
    text:       u8[..200] = "",
    show_alert: bool      = false,
    url:        u8[..512] = "",
    cache_time: i64       = 0,
}

fn answer_callback_query(bot: Bot&, callback_query_id: u8[:],
                         options: CallbackAnswerOptions =
                             CallbackAnswerOptions {})
    -> bool, TgError {
    var params = params_new();
    param_str(params, "callback_query_id", callback_query_id);
    param_str_if(params, "text", options.text);
    param_bool_if(params, "show_alert", options.show_alert);
    param_str_if(params, "url", options.url);
    param_int_if(params, "cache_time", options.cache_time);
    return call_bool_params(bot, "answerCallbackQuery", params);
}

fn answer_callback_text(bot: Bot&, callback_query_id: u8[:],
                        text: u8[:]) -> bool, TgError {
    var options = CallbackAnswerOptions {};
    options.text = trunc_str(text, 200);
    return answer_callback_query(bot, callback_query_id, options);
}

fn answer_callback_alert(bot: Bot&, callback_query_id: u8[:],
                         text: u8[:]) -> bool, TgError {
    var options = CallbackAnswerOptions {};
    options.text = trunc_str(text, 200);
    options.show_alert = true;
    return answer_callback_query(bot, callback_query_id, options);
}

struct InlineQueryResult {
    kind:          u8[..32]   = "article",
    id:            u8[..64]   = "",
    title:         u8[..256]  = "",
    description:   u8[..512]  = "",
    message_text:  u8[..4096] = "",
    parse_mode:    u8[..16]   = "",
    url:           u8[..512]  = "",
    thumbnail_url: u8[..512]  = "",
    reply_markup:  u8[..8192] = "",
}

fn inline_article(id: u8[:], title: u8[:], message_text: u8[:],
                  description: u8[:] = "") -> InlineQueryResult {
    var result = InlineQueryResult {};
    result.kind = "article";
    result.id = trunc_str(id, 64);
    result.title = trunc_str(title, 256);
    result.message_text = trunc_str(message_text, 4096);
    result.description = trunc_str(description, 512);
    return result;
}

fn inline_result_json(out: u8[>..]&, result: InlineQueryResult) {
    var params = params_new();
    param_str(params, "type", result.kind);
    param_str(params, "id", result.id);
    param_str_if(params, "title", result.title);
    param_str_if(params, "description", result.description);
    param_str_if(params, "url", result.url);
    param_str_if(params, "thumbnail_url", result.thumbnail_url);
    if result.message_text.len > 0 {
        var content = params_new();
        param_str(content, "message_text", result.message_text);
        param_str_if(content, "parse_mode", result.parse_mode);
        let content_json = params_finish(content);
        param_raw(params, "input_message_content", content_json);
    }
    param_raw_if(params, "reply_markup", result.reply_markup);
    let encoded = params_finish(params);
    out.append(encoded);
}

struct AnswerInlineOptions {
    cache_time:             i64       = 0,
    is_personal:            bool      = false,
    next_offset:            u8[..64]  = "",
    button_text:            u8[..128] = "",
    button_start_parameter: u8[..64]  = "",
}

fn answer_inline_query(bot: Bot&, inline_query_id: u8[:],
                       results: InlineQueryResult[:],
                       options: AnswerInlineOptions =
                           AnswerInlineOptions {})
    -> bool, TgError {
    var list: u8[>..] = [];
    list.append("[");
    for i in results.len {
        if i > 0 { list.append(","); }
        inline_result_json(list, results[i]);
    }
    list.append("]");
    var params = params_new();
    param_str(params, "inline_query_id", inline_query_id);
    param_raw(params, "results", list);
    param_int_if(params, "cache_time", options.cache_time);
    param_bool_if(params, "is_personal", options.is_personal);
    param_str_if(params, "next_offset", options.next_offset);
    if options.button_text.len > 0 {
        var button = params_new();
        param_str(button, "text", options.button_text);
        param_str_if(button, "start_parameter",
                     options.button_start_parameter);
        let button_json = params_finish(button);
        param_raw(params, "button", button_json);
    }
    return call_bool_params(bot, "answerInlineQuery", params);
}

fn answer_web_app_query(bot: Bot&, web_app_query_id: u8[:],
                        result: InlineQueryResult)
    -> u8[>..], TgError {
    var empty:       u8[>..] = [];
    var result_json: u8[>..] = [];
    inline_result_json(result_json, result);
    var params = params_new();
    param_str(params, "web_app_query_id", web_app_query_id);
    param_raw(params, "result", result_json);
    let response, error = call_params(bot, "answerWebAppQuery",
                                      params);
    if !error_is_none(error) { return empty, error; }
    let raw, found = json_member_raw(response, "inline_message_id");
    if !found { return empty, no_error(); }
    let value, parsed = result_as_string(raw);
    if !parsed { return empty, no_error(); }
    return value, no_error();
}
