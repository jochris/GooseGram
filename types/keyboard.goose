import json;

namespace goosegram;

struct InlineKeyboardButton {
    text:                             u8[..128]  = "",
    callback_data:                    u8[..64]   = "",
    url:                              u8[..1024] = "",
    web_app_url:                      u8[..1024] = "",
    switch_inline_query:              u8[..256]  = "",
    has_switch_inline_query:          bool       = false,
    switch_inline_query_current_chat: u8[..256]  = "",
    has_switch_inline_current:        bool       = false,
    pay:                              bool       = false,
}

struct InlineKeyboardRow {
    buttons: InlineKeyboardButton[..8] = [InlineKeyboardButton {}; 8],
    count:   i64                       = 0,
}

struct InlineKeyboard {
    rows:      InlineKeyboardRow[..32] = [InlineKeyboardRow {}; 32],
    row_count: i64                     = 0,
}

fn callback_button(text: u8[:], data: u8[:]) -> InlineKeyboardButton {
    var button = InlineKeyboardButton {};
    button.text = trunc_str(text, 128);
    button.callback_data = trunc_str(data, 64);
    return button;
}

fn url_button(text: u8[:], url: u8[:]) -> InlineKeyboardButton {
    var button = InlineKeyboardButton {};
    button.text = trunc_str(text, 128);
    button.url = trunc_str(url, 1024);
    return button;
}

fn web_app_button(text: u8[:], url: u8[:]) -> InlineKeyboardButton {
    var button = InlineKeyboardButton {};
    button.text = trunc_str(text, 128);
    button.web_app_url = trunc_str(url, 1024);
    return button;
}

fn switch_inline_button(text: u8[:],
                        query: u8[:]) -> InlineKeyboardButton {
    var button = InlineKeyboardButton {};
    button.text = trunc_str(text, 128);
    button.switch_inline_query = trunc_str(query, 256);
    button.has_switch_inline_query = true;
    return button;
}

fn switch_inline_current_button(text: u8[:],
                                query: u8[:]) -> InlineKeyboardButton {
    var button = InlineKeyboardButton {};
    button.text = trunc_str(text, 128);
    button.switch_inline_query_current_chat = trunc_str(query, 256);
    button.has_switch_inline_current = true;
    return button;
}

fn pay_button(text: u8[:]) -> InlineKeyboardButton {
    var button = InlineKeyboardButton {};
    button.text = trunc_str(text, 128);
    button.pay = true;
    return button;
}

fn inline_keyboard_new() -> InlineKeyboard {
    return InlineKeyboard {};
}

fn inline_keyboard_add_row(keyboard: InlineKeyboard&,
                           buttons: InlineKeyboardButton[:]) -> bool {
    if keyboard.row_count >= 32 || buttons.len == 0 ||
       buttons.len > 8 {
        return false;
    }
    var row = InlineKeyboardRow {};
    for i in buttons.len {
        row.buttons[i] = buttons[i];
    }
    row.count = buttons.len;
    keyboard.rows[keyboard.row_count] = row;
    keyboard.row_count += 1;
    return true;
}

fn inline_button_json(out: u8[>..]&, button: InlineKeyboardButton) {
    out.append("{");
    json::format_key(out, "text");
    json::format_string(out, button.text);
    if button.callback_data.len > 0 {
        out.append(",");
        json::format_key(out, "callback_data");
        json::format_string(out, button.callback_data);
    }
    if button.url.len > 0 {
        out.append(",");
        json::format_key(out, "url");
        json::format_string(out, button.url);
    }
    if button.web_app_url.len > 0 {
        out.append(",");
        json::format_key(out, "web_app");
        out.append("{");
        json::format_key(out, "url");
        json::format_string(out, button.web_app_url);
        out.append("}");
    }
    if button.has_switch_inline_query {
        out.append(",");
        json::format_key(out, "switch_inline_query");
        json::format_string(out, button.switch_inline_query);
    }
    if button.has_switch_inline_current {
        out.append(",");
        json::format_key(out, "switch_inline_query_current_chat");
        json::format_string(out,
                            button.switch_inline_query_current_chat);
    }
    if button.pay {
        out.append(",");
        json::format_key(out, "pay");
        json::format_bool(out, true);
    }
    out.append("}");
}

fn inline_keyboard_json(keyboard: InlineKeyboard&) -> u8[>..] {
    var out: u8[>..] = [];
    out.append("{");
    json::format_key(out, "inline_keyboard");
    out.append("[");
    for r in keyboard.row_count {
        if r > 0 { out.append(","); }
        out.append("[");
        let row = keyboard.rows[r];
        for i in row.count {
            if i > 0 { out.append(","); }
            inline_button_json(out, row.buttons[i]);
        }
        out.append("]");
    }
    out.append("]}");
    return out;
}

struct KeyboardButton {
    text:             u8[..128]  = "",
    request_contact:  bool       = false,
    request_location: bool       = false,
    web_app_url:      u8[..1024] = "",
}

struct ReplyKeyboardRow {
    buttons: KeyboardButton[..8] = [KeyboardButton {}; 8],
    count:   i64                 = 0,
}

struct ReplyKeyboard {
    rows:                    ReplyKeyboardRow[..32] = [ReplyKeyboardRow {}; 32],
    row_count:               i64                    = 0,
    resize_keyboard:         bool                   = true,
    one_time_keyboard:       bool                   = false,
    is_persistent:           bool                   = false,
    selective:               bool                   = false,
    input_field_placeholder: u8[..64]               = "",
}

fn text_button(text: u8[:]) -> KeyboardButton {
    var button = KeyboardButton {};
    button.text = trunc_str(text, 128);
    return button;
}

fn contact_button(text: u8[:]) -> KeyboardButton {
    var button = text_button(text);
    button.request_contact = true;
    return button;
}

fn location_button(text: u8[:]) -> KeyboardButton {
    var button = text_button(text);
    button.request_location = true;
    return button;
}

fn reply_keyboard_new() -> ReplyKeyboard {
    return ReplyKeyboard {};
}

fn reply_keyboard_add_row(keyboard: ReplyKeyboard&,
                          buttons: KeyboardButton[:]) -> bool {
    if keyboard.row_count >= 32 || buttons.len == 0 ||
       buttons.len > 8 {
        return false;
    }
    var row = ReplyKeyboardRow {};
    for i in buttons.len {
        row.buttons[i] = buttons[i];
    }
    row.count = buttons.len;
    keyboard.rows[keyboard.row_count] = row;
    keyboard.row_count += 1;
    return true;
}

fn reply_keyboard_json(keyboard: ReplyKeyboard&) -> u8[>..] {
    var out: u8[>..] = [];
    out.append("{");
    json::format_key(out, "keyboard");
    out.append("[");
    for r in keyboard.row_count {
        if r > 0 { out.append(","); }
        out.append("[");
        let row = keyboard.rows[r];
        for i in row.count {
            if i > 0 { out.append(","); }
            let button = row.buttons[i];
            out.append("{");
            json::format_key(out, "text");
            json::format_string(out, button.text);
            if button.request_contact {
                out.append(",");
                json::format_key(out, "request_contact");
                json::format_bool(out, true);
            }
            if button.request_location {
                out.append(",");
                json::format_key(out, "request_location");
                json::format_bool(out, true);
            }
            if button.web_app_url.len > 0 {
                out.append(",");
                json::format_key(out, "web_app");
                out.append("{");
                json::format_key(out, "url");
                json::format_string(out, button.web_app_url);
                out.append("}");
            }
            out.append("}");
        }
        out.append("]");
    }
    out.append("]");
    if keyboard.resize_keyboard {
        out.append(",");
        json::format_key(out, "resize_keyboard");
        json::format_bool(out, true);
    }
    if keyboard.one_time_keyboard {
        out.append(",");
        json::format_key(out, "one_time_keyboard");
        json::format_bool(out, true);
    }
    if keyboard.is_persistent {
        out.append(",");
        json::format_key(out, "is_persistent");
        json::format_bool(out, true);
    }
    if keyboard.selective {
        out.append(",");
        json::format_key(out, "selective");
        json::format_bool(out, true);
    }
    if keyboard.input_field_placeholder.len > 0 {
        out.append(",");
        json::format_key(out, "input_field_placeholder");
        json::format_string(out, keyboard.input_field_placeholder);
    }
    out.append("}");
    return out;
}

fn reply_keyboard_remove_json(selective: bool = false) -> u8[>..] {
    var out: u8[>..] = [];
    out.append("{");
    json::format_key(out, "remove_keyboard");
    json::format_bool(out, true);
    if selective {
        out.append(",");
        json::format_key(out, "selective");
        json::format_bool(out, true);
    }
    out.append("}");
    return out;
}

fn force_reply_json(placeholder: u8[:] = "",
                    selective: bool = false) -> u8[>..] {
    var out: u8[>..] = [];
    out.append("{");
    json::format_key(out, "force_reply");
    json::format_bool(out, true);
    if placeholder.len > 0 {
        out.append(",");
        json::format_key(out, "input_field_placeholder");
        json::format_string(out, placeholder);
    }
    if selective {
        out.append(",");
        json::format_key(out, "selective");
        json::format_bool(out, true);
    }
    out.append("}");
    return out;
}
