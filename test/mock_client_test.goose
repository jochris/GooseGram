import goosegram from "../";

fn message_json(id: i64, text: u8[:]) -> u8[>..] {
    var out: u8[>..] = [];
    out.append("{\"message_id\":");
    format(out, id);
    out.append(",\"date\":1700000000,\"chat\":{\"id\":42,");
    out.append("\"type\":\"private\",\"first_name\":\"Nathan\"},");
    out.append("\"from\":{\"id\":123,\"is_bot\":true,");
    out.append("\"first_name\":\"Gowa\",\"username\":\"GowaaBot\"},");
    out.append("\"text\":\"");
    out.append(text);
    out.append("\"}");
    return out;
}

fn last_body_contains(needle: u8[:]) -> bool {
    let body, found = goosegram::mock_last_request_body();
    return found && goosegram::str_contains(body, needle);
}

fn last_path_contains(needle: u8[:]) -> bool {
    let path, found = goosegram::mock_last_request_path();
    return found && goosegram::str_contains(path, needle);
}

fn main() {
    goosegram::mock_reset();
    var bot, bot_ok = goosegram::new_bot_with_options(
        "123456:ABC-DEF", goosegram::mock_options());
    assert(bot_ok);
    let chat = goosegram::chat_id(42);

    goosegram::mock_push_ok(
        "{\"id\":123,\"is_bot\":true,\"first_name\":\"Gowa\",\"username\":\"GowaaBot\",\"can_join_groups\":true}");
    let me, me_error = goosegram::get_me(bot);
    assert(goosegram::error_is_none(me_error));
    assert(me.username == "GowaaBot");
    assert(bot.has_me);
    assert(last_path_contains("/getMe"));

    var keyboard = goosegram::inline_keyboard_new();
    assert(goosegram::inline_keyboard_add_row(keyboard, [
        goosegram::callback_button("Menu", "menu"),
    ]));
    var send_options = goosegram::options_with_markup(
        goosegram::send_options_html(),
        goosegram::inline_keyboard_json(keyboard));
    goosegram::mock_push_ok(message_json(10, "halo"));
    let sent, send_error = goosegram::send_message(
        bot, chat, "<b>halo</b>", send_options);
    assert(goosegram::error_is_none(send_error));
    assert(sent.message_id == 10);
    assert(last_path_contains("/sendMessage"));
    assert(last_body_contains("\"chat_id\":42"));
    assert(last_body_contains("\"parse_mode\":\"HTML\""));
    assert(last_body_contains("\"callback_data\":\"menu\""));

    goosegram::mock_push_ok(message_json(10, "halo baru"));
    let edited, edit_error = goosegram::edit_message_text(
        bot, chat, 10, "halo baru");
    assert(goosegram::error_is_none(edit_error));
    assert(edited.text == "halo baru");
    assert(last_path_contains("/editMessageText"));

    goosegram::mock_push_ok("true");
    let deleted, delete_error =
        goosegram::delete_message(bot, chat, 10);
    assert(goosegram::error_is_none(delete_error));
    assert(deleted);

    goosegram::mock_push_ok(message_json(11, "terusan"));
    let forwarded, forward_error = goosegram::forward_message(
        bot, chat, goosegram::chat_id(-1001), 5);
    assert(goosegram::error_is_none(forward_error));
    assert(forwarded.message_id == 11);
    assert(last_body_contains("\"from_chat_id\":-1001"));

    goosegram::mock_push_ok("{\"message_id\":12}");
    let copied_id, copy_error = goosegram::copy_message(
        bot, chat, goosegram::chat_id(-1001), 5);
    assert(goosegram::error_is_none(copy_error));
    assert(copied_id == 12);

    goosegram::mock_push_ok("true");
    let pinned, pin_error = goosegram::pin_chat_message(bot, chat, 11);
    assert(goosegram::error_is_none(pin_error));
    assert(pinned);

    goosegram::mock_push_ok("true");
    let action_ok, action_error = goosegram::send_chat_action(
        bot, chat, goosegram::ChatAction.Typing);
    assert(goosegram::error_is_none(action_error));
    assert(action_ok);
    assert(last_body_contains("\"action\":\"typing\""));

    goosegram::mock_push_ok(message_json(13, ""));
    var photo_options = goosegram::media_options_caption("keterangan");
    let photo, photo_error = goosegram::send_photo(
        bot, chat, "photo-file-id", photo_options);
    assert(goosegram::error_is_none(photo_error));
    assert(photo.message_id == 13);
    assert(last_body_contains("\"photo\":\"photo-file-id\""));
    assert(last_body_contains("\"caption\":\"keterangan\""));

    goosegram::mock_push_ok(message_json(14, ""));
    let uploaded, upload_error = goosegram::send_photo_upload(
        bot, chat, "gambar.jpg", "fake-jpeg-bytes", photo_options);
    assert(goosegram::error_is_none(upload_error));
    assert(uploaded.message_id == 14);
    assert(last_body_contains("name=\"photo\""));
    assert(last_body_contains("filename=\"gambar.jpg\""));
    assert(last_body_contains("fake-jpeg-bytes"));
    let content_type, type_found =
        goosegram::mock_request_content_type(
            goosegram::mock_request_count() - 1);
    assert(type_found);
    assert(goosegram::str_contains(
        content_type, "multipart/form-data; boundary="));

    var group_json: u8[>..] = [];
    group_json.append("[");
    group_json.append(message_json(15, ""));
    group_json.append(",");
    group_json.append(message_json(16, ""));
    group_json.append("]");
    goosegram::mock_push_ok(group_json);
    let group, group_error = goosegram::send_media_group(bot, chat, [
        goosegram::input_photo("photo-1", "satu"),
        goosegram::input_video("video-1", "dua"),
    ]);
    assert(goosegram::error_is_none(group_error));
    assert(group.len == 2);
    assert(last_body_contains("\"type\":\"photo\""));
    assert(last_body_contains("\"type\":\"video\""));

    goosegram::mock_push_ok(message_json(17, ""));
    let sticker, sticker_error =
        goosegram::send_sticker(bot, chat, "sticker-id");
    assert(goosegram::error_is_none(sticker_error));
    assert(sticker.message_id == 17);
    assert(last_path_contains("/sendSticker"));

    goosegram::mock_push_ok(message_json(18, ""));
    let document, document_error = goosegram::send_document_upload(
        bot, chat, "laporan.pdf", "fake-pdf", photo_options);
    assert(goosegram::error_is_none(document_error));
    assert(document.message_id == 18);
    assert(last_body_contains("filename=\"laporan.pdf\""));
    assert(last_body_contains("application/pdf"));

    var updates_json: u8[>..] = [];
    updates_json.append("[{\"update_id\":100,\"message\":");
    updates_json.append(message_json(20, "/start"));
    updates_json.append("},{\"update_id\":101,\"callback_query\":{\"id\":\"cb1\",\"from\":{\"id\":42,\"is_bot\":false,\"first_name\":\"Nathan\"},\"chat_instance\":\"ci\",\"data\":\"menu\"}}]");
    goosegram::mock_push_ok(updates_json);
    let updates, updates_error = goosegram::poll_updates(bot);
    assert(goosegram::error_is_none(updates_error));
    assert(updates.len == 2);
    assert(bot.offset == 102);
    assert(last_body_contains("\"offset\":0"));
    assert(last_body_contains("\"timeout\":30"));

    goosegram::mock_push_ok("true");
    let answered, answer_error =
        goosegram::answer_callback_text(bot, "cb1", "Siap");
    assert(goosegram::error_is_none(answer_error));
    assert(answered);
    assert(last_body_contains("\"callback_query_id\":\"cb1\""));

    goosegram::mock_push_ok("true");
    var webhook = goosegram::WebhookOptions {};
    webhook.url = "https://example.com/hook";
    webhook.secret_token = "rahasia";
    webhook.allowed_updates = "message,callback_query";
    webhook.drop_pending_updates = true;
    let webhook_set, webhook_error =
        goosegram::set_webhook(bot, webhook);
    assert(goosegram::error_is_none(webhook_error));
    assert(webhook_set);
    assert(last_body_contains("\"secret_token\":\"rahasia\""));
    assert(last_body_contains(
        "\"allowed_updates\":[\"message\",\"callback_query\"]"));

    goosegram::mock_push_ok(
        "{\"url\":\"https://example.com/hook\",\"has_custom_certificate\":false,\"pending_update_count\":2,\"max_connections\":40}");
    let webhook_info, info_error = goosegram::get_webhook_info(bot);
    assert(goosegram::error_is_none(info_error));
    assert(webhook_info.pending_update_count == 2);

    goosegram::mock_push_ok("true");
    let webhook_deleted, delete_webhook_error =
        goosegram::delete_webhook(bot, true);
    assert(goosegram::error_is_none(delete_webhook_error));
    assert(webhook_deleted);

    goosegram::mock_push_ok("true");
    let commands_set, commands_error = goosegram::set_my_commands(
        bot, [
            goosegram::bot_command("start", "Mulai"),
            goosegram::bot_command("dl", "Downloader"),
        ]);
    assert(goosegram::error_is_none(commands_error));
    assert(commands_set);
    assert(last_body_contains("\"command\":\"dl\""));

    goosegram::mock_push_ok(
        "[{\"command\":\"start\",\"description\":\"Mulai\"}]");
    let commands, get_commands_error =
        goosegram::get_my_commands(bot);
    assert(goosegram::error_is_none(get_commands_error));
    assert(commands.len == 1);
    assert(commands[0].command == "start");

    goosegram::mock_push_ok(
        "{\"id\":-1001,\"type\":\"supergroup\",\"title\":\"Astralune\"}");
    let group_chat, chat_error =
        goosegram::get_chat(bot, goosegram::chat_id(-1001));
    assert(goosegram::error_is_none(chat_error));
    assert(group_chat.title == "Astralune");

    goosegram::mock_push_ok("321");
    let member_count, count_error = goosegram::get_chat_member_count(
        bot, goosegram::chat_id(-1001));
    assert(goosegram::error_is_none(count_error));
    assert(member_count == 321);

    goosegram::mock_push_ok(
        "{\"status\":\"administrator\",\"user\":{\"id\":42,\"is_bot\":false,\"first_name\":\"Nathan\"},\"can_delete_messages\":true}");
    let member, member_error = goosegram::get_chat_member(
        bot, goosegram::chat_id(-1001), 42);
    assert(goosegram::error_is_none(member_error));
    assert(goosegram::chat_member_is_admin(member));

    goosegram::mock_push_ok("true");
    let banned, ban_error = goosegram::ban_chat_member(
        bot, goosegram::chat_id(-1001), 99, 0, true);
    assert(goosegram::error_is_none(ban_error));
    assert(banned);
    assert(last_body_contains("\"revoke_messages\":true"));

    goosegram::mock_push_ok("true");
    let unbanned, unban_error = goosegram::unban_chat_member(
        bot, goosegram::chat_id(-1001), 99, true);
    assert(goosegram::error_is_none(unban_error));
    assert(unbanned);

    var permissions = goosegram::ChatPermissions {};
    permissions.can_send_messages = true;
    goosegram::mock_push_ok("true");
    let restricted, restrict_error = goosegram::restrict_chat_member(
        bot, goosegram::chat_id(-1001), 99, permissions);
    assert(goosegram::error_is_none(restrict_error));
    assert(restricted);
    assert(last_body_contains("\"can_send_messages\":true"));
    assert(last_body_contains("\"can_send_photos\":false"));

    var promote = goosegram::PromoteOptions {};
    promote.can_delete_messages = true;
    promote.can_pin_messages = true;
    goosegram::mock_push_ok("true");
    let promoted, promote_error = goosegram::promote_chat_member(
        bot, goosegram::chat_id(-1001), 42, promote);
    assert(goosegram::error_is_none(promote_error));
    assert(promoted);
    assert(last_body_contains("\"can_pin_messages\":true"));

    goosegram::mock_push_ok(
        "{\"invite_link\":\"https://t.me/+abc\",\"creator\":{\"id\":42,\"is_bot\":false,\"first_name\":\"Nathan\"},\"creates_join_request\":false,\"is_primary\":false,\"is_revoked\":false}");
    let invite, invite_error = goosegram::create_chat_invite_link(
        bot, goosegram::chat_id(-1001));
    assert(goosegram::error_is_none(invite_error));
    assert(invite.invite_link == "https://t.me/+abc");

    goosegram::mock_push_ok(
        "{\"file_id\":\"f1\",\"file_unique_id\":\"u1\",\"file_size\":5,\"file_path\":\"photos/x.jpg\"}");
    goosegram::mock_push(200, "hello");
    let downloaded, download_error =
        goosegram::download_file(bot, "f1");
    assert(goosegram::error_is_none(download_error));
    assert(downloaded == "hello");
    assert(last_path_contains("/file/bot123456:ABC-DEF/photos/x.jpg"));

    let before_error = goosegram::mock_request_count();
    goosegram::mock_push_error(403, "Forbidden: bot was blocked");
    let _, blocked_error = goosegram::send_message(bot, chat, "halo");
    assert(blocked_error.code == 403);
    assert(blocked_error.kind == goosegram::ErrorKind.Forbidden);
    assert(goosegram::mock_request_count() == before_error + 1);
    assert(bot.last_error.code == 403);

    assert(goosegram::mock_remaining() == 0);
}
