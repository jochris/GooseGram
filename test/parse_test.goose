import goosegram from "../";

fn main() {
    let user, user_ok = goosegram::parse_user(
        "{\"id\":123,\"is_bot\":true,\"first_name\":\"Gowa\",\"username\":\"GowaaBot\",\"can_join_groups\":true,\"can_read_all_group_messages\":false,\"supports_inline_queries\":true}");
    assert(user_ok);
    assert(user.id == 123);
    assert(user.is_bot);
    assert(user.first_name == "Gowa");
    assert(user.username == "GowaaBot");
    assert(user.can_join_groups);
    assert(user.supports_inline_queries);

    let message, message_ok = goosegram::parse_message(
        "{\"message_id\":10,\"date\":1700000000,\"chat\":{\"id\":-1001,\"type\":\"supergroup\",\"title\":\"Astralune\"},\"from\":{\"id\":42,\"is_bot\":false,\"first_name\":\"Nathan\",\"username\":\"nathan\"},\"reply_to_message\":{\"message_id\":9},\"text\":\"/dl https://example.com\",\"entities\":[{\"type\":\"bot_command\",\"offset\":0,\"length\":3}]}");
    assert(message_ok);
    assert(message.message_id == 10);
    assert(message.chat.id == -1001);
    assert(message.chat.kind == goosegram::ChatKind.Supergroup);
    assert(message.chat.title == "Astralune");
    assert(message.has_from);
    assert(message.from.first_name == "Nathan");
    assert(message.has_reply_to);
    assert(message.reply_to_message_id == 9);
    assert(message.entity_count == 1);
    assert(message.entities[0].type_name == "bot_command");
    assert(goosegram::message_is_command(message, "dl"));

    let photo_message, photo_ok = goosegram::parse_message(
        "{\"message_id\":11,\"date\":1700000001,\"chat\":{\"id\":42,\"type\":\"private\"},\"caption\":\"halo\",\"photo\":[{\"file_id\":\"small\",\"file_unique_id\":\"s1\",\"width\":90,\"height\":90,\"file_size\":1000},{\"file_id\":\"big\",\"file_unique_id\":\"b1\",\"width\":1280,\"height\":960,\"file_size\":90000}]}");
    assert(photo_ok);
    assert(photo_message.photo_count == 2);
    assert(photo_message.caption == "halo");
    assert(goosegram::message_kind(photo_message) ==
           goosegram::MessageKind.Photo);
    let largest, largest_found = goosegram::photo_largest(
        photo_message.photo[..photo_message.photo_count]);
    assert(largest_found);
    assert(largest.file_id == "big");

    let document_message, document_ok = goosegram::parse_message(
        "{\"message_id\":12,\"date\":1700000002,\"chat\":{\"id\":42,\"type\":\"private\"},\"document\":{\"file_id\":\"doc1\",\"file_unique_id\":\"d1\",\"file_name\":\"a.zip\",\"mime_type\":\"application/zip\",\"file_size\":12345}}");
    assert(document_ok);
    assert(document_message.has_document);
    assert(document_message.document.file_name == "a.zip");
    assert(document_message.document.file_size == 12345);

    let updates, updates_ok = goosegram::parse_updates(
        "[{\"update_id\":100,\"message\":{\"message_id\":1,\"date\":1700000000,\"chat\":{\"id\":42,\"type\":\"private\"},\"text\":\"halo\"}},{\"update_id\":101,\"callback_query\":{\"id\":\"cb1\",\"from\":{\"id\":42,\"is_bot\":false,\"first_name\":\"Nathan\"},\"chat_instance\":\"ci1\",\"data\":\"menu\",\"message\":{\"message_id\":2,\"date\":1700000001,\"chat\":{\"id\":42,\"type\":\"private\"},\"text\":\"pilih\"}}},{\"update_id\":102,\"my_chat_member\":{\"chat\":{\"id\":-1001,\"type\":\"supergroup\"},\"from\":{\"id\":42,\"is_bot\":false,\"first_name\":\"Nathan\"},\"date\":1700000002,\"old_chat_member\":{\"status\":\"left\",\"user\":{\"id\":123,\"is_bot\":true,\"first_name\":\"Gowa\"}},\"new_chat_member\":{\"status\":\"member\",\"user\":{\"id\":123,\"is_bot\":true,\"first_name\":\"Gowa\"}}}}]");
    assert(updates_ok);
    assert(updates.len == 3);
    assert(updates[0].kind == goosegram::UpdateKind.Message);
    assert(updates[0].message.text == "halo");
    assert(updates[1].kind == goosegram::UpdateKind.CallbackQuery);
    assert(updates[1].callback_query.data == "menu");
    assert(updates[1].callback_query.has_message);
    assert(updates[2].kind == goosegram::UpdateKind.MyChatMember);
    assert(updates[2].my_chat_member.old_status == "left");
    assert(updates[2].my_chat_member.new_status == "member");
    let effective, effective_found =
        goosegram::update_effective_message(updates[1]);
    assert(effective_found);
    assert(effective.message_id == 2);

    let poll, poll_ok = goosegram::parse_poll(
        "{\"id\":\"poll1\",\"question\":\"Pilih?\",\"options\":[{\"text\":\"A\",\"voter_count\":3},{\"text\":\"B\",\"voter_count\":1}],\"total_voter_count\":4,\"is_closed\":false,\"is_anonymous\":true,\"type\":\"regular\",\"allows_multiple_answers\":false}");
    assert(poll_ok);
    assert(poll.question == "Pilih?");
    assert(poll.option_count == 2);
    assert(poll.options[0].voter_count == 3);
    assert(poll.correct_option_id == -1);

    let file, file_ok = goosegram::parse_file(
        "{\"file_id\":\"f1\",\"file_unique_id\":\"u1\",\"file_size\":777,\"file_path\":\"photos/x.jpg\"}");
    assert(file_ok);
    assert(file.file_path == "photos/x.jpg");
    assert(file.file_size == 777);

    let webhook, webhook_ok = goosegram::parse_webhook_info(
        "{\"url\":\"https://example.com/hook\",\"has_custom_certificate\":false,\"pending_update_count\":5,\"max_connections\":40,\"allowed_updates\":[\"message\",\"callback_query\"]}");
    assert(webhook_ok);
    assert(webhook.pending_update_count == 5);
    assert(webhook.allowed_updates == "message,callback_query");

    let member, member_ok = goosegram::parse_chat_member(
        "{\"status\":\"administrator\",\"user\":{\"id\":42,\"is_bot\":false,\"first_name\":\"Nathan\"},\"can_delete_messages\":true,\"can_pin_messages\":true}");
    assert(member_ok);
    assert(goosegram::chat_member_is_admin(member));
    assert(member.can_delete_messages);
    assert(member.can_pin_messages);

    let commands, commands_ok = goosegram::parse_bot_commands(
        "[{\"command\":\"start\",\"description\":\"Mulai\"},{\"command\":\"dl\",\"description\":\"Downloader\"}]");
    assert(commands_ok);
    assert(commands.len == 2);
    assert(commands[1].command == "dl");

    let _, broken_ok = goosegram::parse_message("{rusak");
    assert(!broken_ok);
}
