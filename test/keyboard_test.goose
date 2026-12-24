import goosegram from "../";

fn main() {
    var keyboard = goosegram::inline_keyboard_new();
    assert(goosegram::inline_keyboard_add_row(keyboard, [
        goosegram::callback_button("Menu", "menu"),
        goosegram::url_button("Web", "https://astralune.cv"),
    ]));
    assert(goosegram::inline_keyboard_add_row(keyboard, [
        goosegram::web_app_button("Buka", "https://example.com/app"),
        goosegram::switch_inline_button("Bagikan", "halo"),
        goosegram::switch_inline_current_button("Di sini", "tes"),
    ]));
    let encoded = goosegram::inline_keyboard_json(keyboard);
    assert(goosegram::str_contains(encoded, "\"inline_keyboard\""));
    assert(goosegram::str_contains(
        encoded, "\"callback_data\":\"menu\""));
    assert(goosegram::str_contains(
        encoded, "\"url\":\"https://astralune.cv\""));
    assert(goosegram::str_contains(encoded, "\"web_app\""));
    assert(goosegram::str_contains(
        encoded, "\"switch_inline_query\":\"halo\""));
    assert(goosegram::str_contains(
        encoded, "\"switch_inline_query_current_chat\":\"tes\""));

    var options = goosegram::options_with_markup(
        goosegram::send_options_html(), encoded);
    assert(options.parse_mode == "HTML");
    assert(options.reply_markup.len == encoded.len);

    var reply = goosegram::reply_keyboard_new();
    reply.one_time_keyboard = true;
    reply.input_field_placeholder = "Pilih menu";
    assert(goosegram::reply_keyboard_add_row(reply, [
        goosegram::text_button("Menu"),
        goosegram::contact_button("Kontak"),
        goosegram::location_button("Lokasi"),
    ]));
    let reply_json = goosegram::reply_keyboard_json(reply);
    assert(goosegram::str_contains(reply_json, "\"keyboard\""));
    assert(goosegram::str_contains(
        reply_json, "\"request_contact\":true"));
    assert(goosegram::str_contains(
        reply_json, "\"request_location\":true"));
    assert(goosegram::str_contains(
        reply_json, "\"resize_keyboard\":true"));
    assert(goosegram::str_contains(
        reply_json, "\"one_time_keyboard\":true"));
    assert(goosegram::str_contains(
        reply_json, "\"input_field_placeholder\":\"Pilih menu\""));

    let removed = goosegram::reply_keyboard_remove_json(true);
    assert(goosegram::str_contains(
        removed, "\"remove_keyboard\":true"));
    assert(goosegram::str_contains(removed, "\"selective\":true"));

    let forced = goosegram::force_reply_json("Jawab di sini");
    assert(goosegram::str_contains(forced, "\"force_reply\":true"));
    assert(goosegram::str_contains(
        forced, "\"input_field_placeholder\":\"Jawab di sini\""));

    var empty = goosegram::inline_keyboard_new();
    var no_buttons: goosegram::InlineKeyboardButton[>..] = [];
    assert(!goosegram::inline_keyboard_add_row(empty, no_buttons));
}
