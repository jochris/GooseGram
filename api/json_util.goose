import json;
import std;

namespace goosegram;

fn trunc_str(text: u8[:], max_len: i64) -> u8[>..] {
    var out: u8[>..] = [];
    if max_len <= 0 { return out; }
    if text.len <= max_len {
        out.append(text);
        return out;
    }
    var end = max_len;
    while end > 0 && (text[end] & 0xC0) == 0x80 {
        end -= 1;
    }
    out.append(text[..end]);
    return out;
}

fn str_eq(a: u8[:], b: u8[:]) -> bool {
    return a == b;
}

fn str_contains(text: u8[:], needle: u8[:]) -> bool {
    if needle.len == 0 { return true; }
    return find(text, needle) >= 0;
}

struct Params {
    count: i64     = 0,
    buf:   u8[>..] = [],
}

fn params_new() -> Params {
    var params = Params {};
    params.buf.append("{");
    return params;
}

fn params_key(params: Params&, key: u8[:]) {
    if params.count > 0 {
        params.buf.append(",");
    }
    json::format_key(params.buf, key);
    params.count += 1;
}

fn param_str(params: Params&, key: u8[:], value: u8[:]) {
    params_key(params, key);
    json::format_string(params.buf, value);
}

fn param_str_if(params: Params&, key: u8[:], value: u8[:]) {
    if value.len > 0 {
        param_str(params, key, value);
    }
}

fn param_int(params: Params&, key: u8[:], value: i64) {
    params_key(params, key);
    json::format_int(params.buf, value);
}

fn param_int_if(params: Params&, key: u8[:], value: i64) {
    if value != 0 {
        param_int(params, key, value);
    }
}

fn param_bool(params: Params&, key: u8[:], value: bool) {
    params_key(params, key);
    json::format_bool(params.buf, value);
}

fn param_bool_if(params: Params&, key: u8[:], value: bool) {
    if value {
        param_bool(params, key, true);
    }
}

fn param_float(params: Params&, key: u8[:], value: f64) {
    params_key(params, key);
    json::format_number(params.buf, value);
}

fn param_raw(params: Params&, key: u8[:], raw_json: u8[:]) {
    params_key(params, key);
    params.buf.append(raw_json);
}

fn param_raw_if(params: Params&, key: u8[:], raw_json: u8[:]) {
    if raw_json.len > 0 {
        param_raw(params, key, raw_json);
    }
}

fn param_chat(params: Params&, key: u8[:], chat: ChatId) {
    params_key(params, key);
    chat_id_json(params.buf, chat);
}

fn params_finish(params: Params&) -> u8[>..] {
    var out: u8[>..] = [];
    out.append(params.buf);
    out.append("}");
    return out;
}

fn params_send_options(params: Params&, options: SendOptions) {
    param_str_if(params, "parse_mode", options.parse_mode);
    param_int_if(params, "message_thread_id",
                 options.message_thread_id);
    if options.reply_to_message_id != 0 {
        var reply: u8[>..] = [];
        reply.append("{");
        json::format_key(reply, "message_id");
        json::format_int(reply, options.reply_to_message_id);
        if options.allow_sending_without_reply {
            reply.append(",");
            json::format_key(reply, "allow_sending_without_reply");
            json::format_bool(reply, true);
        }
        reply.append("}");
        param_raw(params, "reply_parameters", reply);
    }
    param_bool_if(params, "disable_notification",
                  options.disable_notification);
    param_bool_if(params, "protect_content", options.protect_content);
    if options.disable_web_page_preview {
        param_raw(params, "link_preview_options",
                  "{\"is_disabled\":true}");
    }
    param_raw_if(params, "reply_markup", options.reply_markup);
}

fn params_media_options(params: Params&, options: MediaOptions) {
    param_str_if(params, "caption", options.caption);
    param_str_if(params, "parse_mode", options.parse_mode);
    param_int_if(params, "message_thread_id",
                 options.message_thread_id);
    if options.reply_to_message_id != 0 {
        var reply: u8[>..] = [];
        reply.append("{");
        json::format_key(reply, "message_id");
        json::format_int(reply, options.reply_to_message_id);
        if options.allow_sending_without_reply {
            reply.append(",");
            json::format_key(reply, "allow_sending_without_reply");
            json::format_bool(reply, true);
        }
        reply.append("}");
        param_raw(params, "reply_parameters", reply);
    }
    param_bool_if(params, "disable_notification",
                  options.disable_notification);
    param_bool_if(params, "protect_content", options.protect_content);
    param_bool_if(params, "has_spoiler", options.has_spoiler);
    param_int_if(params, "duration", options.duration);
    param_int_if(params, "width", options.width);
    param_int_if(params, "height", options.height);
    param_str_if(params, "performer", options.performer);
    param_str_if(params, "title", options.title);
    param_bool_if(params, "supports_streaming",
                  options.supports_streaming);
    param_str_if(params, "thumbnail", options.thumbnail);
    param_raw_if(params, "reply_markup", options.reply_markup);
}

fn json_skip_space(text: u8[:], pos: i64) -> i64 {
    var cursor = pos;
    while cursor < text.len &&
          (text[cursor] == ' ' || text[cursor] == '\n' ||
           text[cursor] == '\r' || text[cursor] == '\t') {
              cursor += 1;
          }
    return cursor;
}

fn json_value_end(text: u8[:], start: i64) -> i64 {
    var pos = json_skip_space(text, start);
    if pos >= text.len { return -1; }
    let first = text[pos];
    if first == '"' {
        pos += 1;
        while pos < text.len {
            if text[pos] == '\\' {
                pos += 2;
                continue;
            }
            if text[pos] == '"' { return pos + 1; }
            pos += 1;
        }
        return -1;
    }
    if first == '{' || first == '[' {
        var depth: i64 = 0;
        var in_string = false;
        while pos < text.len {
            let byte = text[pos];
            if in_string {
                if byte == '\\' {
                    pos += 2;
                    continue;
                }
                if byte == '"' { in_string = false; }
            } else if byte == '"' {
                in_string = true;
            } else if byte == '{' || byte == '[' {
                depth += 1;
            } else if byte == '}' || byte == ']' {
                depth -= 1;
                if depth == 0 { return pos + 1; }
                if depth < 0 { return -1; }
            }
            pos += 1;
        }
        return -1;
    }
    while pos < text.len {
        let byte = text[pos];
        if byte == ',' || byte == '}' || byte == ']' ||
           byte == ' ' || byte == '\n' || byte == '\r' ||
           byte == '\t' {
            break;
        }
        pos += 1;
    }
    if pos == start { return -1; }
    return pos;
}

fn json_member_raw(text: u8[:], wanted_key: u8[:]) -> u8[>..], bool {
    var out: u8[>..] = [];
    var pos = json_skip_space(text, 0);
    if pos >= text.len || text[pos] != '{' { return out, false; }
    pos += 1;
    loop {
        pos = json_skip_space(text, pos);
        if pos >= text.len || text[pos] == '}' { return out, false; }
        if text[pos] != '"' { return out, false; }
        let key_end = json_value_end(text, pos);
        if key_end < 0 { return out, false; }
        var key: u8[>..] = [];
        if key_end - pos >= 2 {
            key.append(text[pos + 1..key_end - 1]);
        }
        pos = json_skip_space(text, key_end);
        if pos >= text.len || text[pos] != ':' { return out, false; }
        pos += 1;
        pos = json_skip_space(text, pos);
        let value_end = json_value_end(text, pos);
        if value_end < 0 { return out, false; }
        if key == wanted_key {
            out.append(text[pos..value_end]);
            return out, true;
        }
        pos = json_skip_space(text, value_end);
        if pos < text.len && text[pos] == ',' {
            pos += 1;
            continue;
        }
        return out, false;
    }
}

struct ApiResult {
    ok:       bool    = false,
    error:    TgError = TgError {},
    no_retry: bool    = false,
    result:   u8[>..] = [],
}

fn parse_envelope(body: u8[:]) -> ApiResult {
    var result = ApiResult {};
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(body, doc, decoded);
    if parse_error.len > 0 || !root {
        result.error = tg_error(ErrorKind.Protocol,
                                "response is not valid JSON");
        return result;
    }
    let ok_value, ok_found = json::as_bool(json::member(root, "ok"));
    if !ok_found {
        result.error = tg_error(ErrorKind.Protocol,
                                "response has no ok field");
        return result;
    }
    if ok_value {
        let raw, raw_found = json_member_raw(body, "result");
        if !raw_found {
            result.error = tg_error(ErrorKind.Protocol,
                                    "response has no result field");
            return result;
        }
        result.ok = true;
        result.result = copy(raw);
        return result;
    }
    let code, _ = json::as_i64(json::member(root, "error_code"));
    let description, _ =
        json::as_string(json::member(root, "description"));
    var error = tg_error_with_code(code, description);
    let parameters = json::member(root, "parameters");
    if parameters {
        let retry_after, retry_found =
            json::as_i64(json::member(parameters, "retry_after"));
        if retry_found { error.retry_after = retry_after; }
        let migrate, migrate_found =
            json::as_i64(json::member(parameters, "migrate_to_chat_id"));
        if migrate_found { error.migrate_to_chat_id = migrate; }
    }
    if error.description.len == 0 {
        error.description = trunc_str("Telegram API error", 512);
    }
    result.error = error;
    return result;
}

fn result_as_bool(result: u8[:]) -> bool, bool {
    if result == "true" { return true, true; }
    if result == "false" { return false, true; }
    return false, false;
}

fn result_as_int(result: u8[:]) -> i64, bool {
    return parse_int(result);
}

fn result_as_string(result: u8[:]) -> u8[>..], bool {
    var out:     u8[>..]         = [];
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(result, doc, decoded);
    if parse_error.len > 0 { return out, false; }
    let value, found = json::as_string(root);
    if !found { return out, false; }
    out.append(value);
    return out, true;
}

fn allowed_updates_json(names: u8[:]) -> u8[>..] {
    var out: u8[>..] = [];
    out.append("[");
    var start: i64 = 0;
    var first = true;
    var pos: i64 = 0;
    while pos <= names.len {
        if pos == names.len || names[pos] == ',' {
            var name_start = start;
            var name_end = pos;
            while name_start < name_end && names[name_start] == ' ' {
                name_start += 1;
            }
            while name_end > name_start && names[name_end - 1] == ' ' {
                name_end -= 1;
            }
            if name_end > name_start {
                if !first { out.append(","); }
                json::format_string(out, names[name_start..name_end]);
                first = false;
            }
            start = pos + 1;
        }
        pos += 1;
    }
    out.append("]");
    return out;
}
