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
    if results.len > 50 {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "inline query allows at most 50 results");
        bot_set_error(bot, failed);
        return false, failed;
    }
    for i in results.len {
        if !inline_result_is_valid(results[i]) {
            let failed = tg_error(
                ErrorKind.InvalidArgument,
                "inline result is missing required fields");
            bot_set_error(bot, failed);
            return false, failed;
        }
        for j in i {
            if results[j].id == results[i].id {
                let failed = tg_error(
                    ErrorKind.InvalidArgument,
                    "inline result ids must be unique");
                bot_set_error(bot, failed);
                return false, failed;
            }
        }
    }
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
