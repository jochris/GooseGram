import os;
import std;

namespace goosegram;

fn call_attempt(bot: Bot&, method: u8[:], body: const u8[:],
                content_type: u8[:]) -> ApiResult {
    let path = bot_api_path(bot, method);
    var status:        i64     = 0;
    var response_body: u8[>..] = [];
    if bot.options.use_mock {
        let mock_status, mock_body, mock_ok =
            mock_respond(path, body, content_type);
        if !mock_ok {
            var failed = ApiResult {};
            failed.error = tg_error(ErrorKind.Protocol,
                                    "mock response is corrupt");
            return failed;
        }
        status = mock_status;
        response_body = copy(mock_body);
    } else {
        let response = http_request(
            bot.options.host, bot.options.port, bot.options.use_tls,
            "POST", path, body, content_type, bot.options.timeout_ms);
        if !error_is_none(response.error) {
            var failed = ApiResult {};
            failed.error = response.error;
            failed.no_retry = response.ambiguous;
            return failed;
        }
        status = response.status;
        response_body = copy(response.body);
    }
    var result = parse_envelope(response_body);
    if !result.ok && result.error.code == 0 && status != 0 {
        result.error = tg_error_with_code(
            status, "Telegram API request failed");
    }
    return result;
}

fn call_with_retry(bot: Bot&, method: u8[:], body: const u8[:],
                   content_type: u8[:]) -> ApiResult {
    if !bot_is_valid(bot) {
        var failed = ApiResult {};
        failed.error = tg_error(ErrorKind.InvalidArgument,
                                "bot is not configured");
        bot_set_error(bot, failed.error);
        return failed;
    }
    var attempt: i64 = 0;
    loop {
        var result = call_attempt(bot, method, body, content_type);
        if result.ok {
            bot_clear_error(bot);
            return result;
        }
        let can_retry = error_is_retryable(result.error) &&
                        !result.no_retry &&
                        attempt < bot.options.max_retries;
        if !can_retry {
            bot_set_error(bot, result.error);
            return result;
        }
        let wait = retry_wait_ms(result.error, attempt,
                                 bot.options.retry_delay_ms,
                                 bot.options.max_retry_wait_ms);
        if wait > 0 {
            sleep_ms(wait);
        }
        attempt += 1;
    }
}

fn call_raw(bot: Bot&, method: u8[:],
            params_json: u8[:]) -> u8[>..], TgError {
    let body = if params_json.len > 0 { params_json } else { "{}" };
    var result = call_with_retry(bot, method, body,
                                 "application/json");
    if !result.ok {
        var empty: u8[>..] = [];
        return empty, result.error;
    }
    return copy(result.result), no_error();
}

fn call_params(bot: Bot&, method: u8[:],
               params: Params&) -> u8[>..], TgError {
    let body = params_finish(params);
    return call_raw(bot, method, body);
}

fn call_no_params(bot: Bot&, method: u8[:]) -> u8[>..], TgError {
    return call_raw(bot, method, "{}");
}

fn call_bool(bot: Bot&, method: u8[:],
             params_json: u8[:]) -> bool, TgError {
    let result, error = call_raw(bot, method, params_json);
    if !error_is_none(error) { return false, error; }
    let value, found = result_as_bool(result);
    if !found {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a boolean result");
        bot_set_error(bot, protocol);
        return false, protocol;
    }
    return value, no_error();
}

fn call_bool_params(bot: Bot&, method: u8[:],
                    params: Params&) -> bool, TgError {
    let body = params_finish(params);
    return call_bool(bot, method, body);
}

fn call_message(bot: Bot&, method: u8[:],
                params_json: u8[:]) -> Message, TgError {
    let result, error = call_raw(bot, method, params_json);
    if !error_is_none(error) { return Message {}, error; }
    let message, parsed = parse_message(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a message result");
        bot_set_error(bot, protocol);
        return Message {}, protocol;
    }
    return message, no_error();
}

fn call_message_params(bot: Bot&, method: u8[:],
                       params: Params&) -> Message, TgError {
    let body = params_finish(params);
    return call_message(bot, method, body);
}

fn multipart_boundary() -> u8[>..] {
    var boundary: u8[>..] = [];
    boundary.append("----GooseGram");
    format(boundary, time_ns());
    return boundary;
}

struct Multipart {
    boundary: u8[..64] = "",
    body:     u8[>..]  = [],
}

fn multipart_new() -> Multipart {
    var multipart = Multipart {};
    multipart.boundary = trunc_str(multipart_boundary(), 64);
    return multipart;
}

fn multipart_field(multipart: Multipart&, name: u8[:], value: u8[:]) {
    multipart.body.append("--");
    multipart.body.append(multipart.boundary);
    multipart.body.append(
        "\r\nContent-Disposition: form-data; name=\"");
    multipart.body.append(name);
    multipart.body.append("\"\r\n\r\n");
    multipart.body.append(value);
    multipart.body.append("\r\n");
}

fn multipart_field_if(multipart: Multipart&, name: u8[:],
                      value: u8[:]) {
    if value.len > 0 {
        multipart_field(multipart, name, value);
    }
}

fn multipart_int_if(multipart: Multipart&, name: u8[:], value: i64) {
    if value != 0 {
        var text: u8[>..] = [];
        format(text, value);
        multipart_field(multipart, name, text);
    }
}

fn multipart_bool_if(multipart: Multipart&, name: u8[:], value: bool) {
    if value {
        multipart_field(multipart, name, "true");
    }
}

fn multipart_chat(multipart: Multipart&, name: u8[:], chat: ChatId) {
    if chat.username.len > 0 {
        multipart_field(multipart, name, chat.username);
    } else {
        var text: u8[>..] = [];
        format(text, chat.id);
        multipart_field(multipart, name, text);
    }
}

fn multipart_file(multipart: Multipart&, name: u8[:],
                  filename: u8[:], content_type: u8[:],
                  data: const u8[:]) {
    multipart.body.append("--");
    multipart.body.append(multipart.boundary);
    multipart.body.append(
        "\r\nContent-Disposition: form-data; name=\"");
    multipart.body.append(name);
    multipart.body.append("\"; filename=\"");
    for i in filename.len {
        let byte = filename[i];
        if byte == '"' || byte == '\r' || byte == '\n' {
            multipart.body.push('_');
        } else {
            multipart.body.push(byte);
        }
    }
    multipart.body.append("\"\r\nContent-Type: ");
    multipart.body.append(content_type);
    multipart.body.append("\r\n\r\n");
    multipart.body.append(data);
    multipart.body.append("\r\n");
}

fn multipart_finish(multipart: Multipart&) -> u8[>..], u8[>..] {
    var body: u8[>..] = [];
    body.append(multipart.body);
    body.append("--");
    body.append(multipart.boundary);
    body.append("--\r\n");
    var content_type: u8[>..] = [];
    content_type.append("multipart/form-data; boundary=");
    content_type.append(multipart.boundary);
    return body, content_type;
}

fn call_multipart(bot: Bot&, method: u8[:],
                  multipart: Multipart&) -> u8[>..], TgError {
    let body, content_type = multipart_finish(multipart);
    var result = call_with_retry(bot, method, body, content_type);
    if !result.ok {
        var empty: u8[>..] = [];
        return empty, result.error;
    }
    return copy(result.result), no_error();
}

fn call_multipart_message(bot: Bot&, method: u8[:],
                          multipart: Multipart&)
    -> Message, TgError {
    let result, error = call_multipart(bot, method, multipart);
    if !error_is_none(error) { return Message {}, error; }
    let message, parsed = parse_message(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a message result");
        bot_set_error(bot, protocol);
        return Message {}, protocol;
    }
    return message, no_error();
}

fn multipart_send_options(multipart: Multipart&,
                          options: SendOptions) {
    multipart_field_if(multipart, "parse_mode", options.parse_mode);
    multipart_int_if(multipart, "message_thread_id",
                     options.message_thread_id);
    if options.reply_to_message_id != 0 {
        var reply: u8[>..] = [];
        reply.append("{\"message_id\":");
        format(reply, options.reply_to_message_id);
        if options.allow_sending_without_reply {
            reply.append(",\"allow_sending_without_reply\":true");
        }
        reply.append("}");
        multipart_field(multipart, "reply_parameters", reply);
    }
    multipart_bool_if(multipart, "disable_notification",
                      options.disable_notification);
    multipart_bool_if(multipart, "protect_content",
                      options.protect_content);
    if options.disable_web_page_preview {
        multipart_field(multipart, "link_preview_options",
                        "{\"is_disabled\":true}");
    }
    multipart_field_if(multipart, "reply_markup",
                       options.reply_markup);
}

fn multipart_media_options(multipart: Multipart&,
                           options: MediaOptions) {
    multipart_field_if(multipart, "caption", options.caption);
    multipart_field_if(multipart, "parse_mode", options.parse_mode);
    multipart_int_if(multipart, "message_thread_id",
                     options.message_thread_id);
    if options.reply_to_message_id != 0 {
        var reply: u8[>..] = [];
        reply.append("{\"message_id\":");
        format(reply, options.reply_to_message_id);
        if options.allow_sending_without_reply {
            reply.append(",\"allow_sending_without_reply\":true");
        }
        reply.append("}");
        multipart_field(multipart, "reply_parameters", reply);
    }
    multipart_bool_if(multipart, "disable_notification",
                      options.disable_notification);
    multipart_bool_if(multipart, "protect_content",
                      options.protect_content);
    multipart_bool_if(multipart, "has_spoiler", options.has_spoiler);
    multipart_int_if(multipart, "duration", options.duration);
    multipart_int_if(multipart, "width", options.width);
    multipart_int_if(multipart, "height", options.height);
    multipart_field_if(multipart, "performer", options.performer);
    multipart_field_if(multipart, "title", options.title);
    multipart_bool_if(multipart, "supports_streaming",
                      options.supports_streaming);
    multipart_field_if(multipart, "thumbnail", options.thumbnail);
    multipart_field_if(multipart, "reply_markup",
                       options.reply_markup);
}
