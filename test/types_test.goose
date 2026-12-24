import goosegram from "../";

fn main() {
    var user = goosegram::User {};
    user.id = 42;
    user.first_name = "Nathan";
    user.username = "nathan";
    assert(goosegram::user_display_name(user) == "Nathan");
    assert(goosegram::user_mention(user) == "@nathan");
    user.username = "";
    assert(goosegram::user_mention(user) == "tg://user?id=42");

    assert(goosegram::chat_kind_from_name("supergroup") ==
           goosegram::ChatKind.Supergroup);
    assert(goosegram::chat_kind_name(goosegram::ChatKind.Channel) ==
           "channel");
    var chat = goosegram::Chat {};
    chat.kind = goosegram::ChatKind.Group;
    chat.title = "Astralune";
    assert(goosegram::chat_is_group(chat));
    assert(goosegram::chat_display_name(chat) == "Astralune");

    let by_id = goosegram::chat_id(-100123);
    assert(goosegram::chat_id_is_valid(by_id));
    let by_name = goosegram::chat_username("astralune");
    assert(by_name.username == "@astralune");
    assert(goosegram::chat_id_is_valid(by_name));
    assert(!goosegram::chat_id_is_valid(goosegram::ChatId {}));

    assert(goosegram::chat_action_name(
        goosegram::ChatAction.UploadPhoto) == "upload_photo");
    assert(goosegram::chat_action_name(
        goosegram::ChatAction.Typing) == "typing");

    let command = goosegram::bot_command("/start", "Mulai bot");
    assert(command.command == "start");
    assert(command.description == "Mulai bot");

    let photo = goosegram::input_photo("file-id", "halo");
    assert(photo.kind == "photo");
    assert(photo.media == "file-id");
    assert(photo.caption == "halo");
    let video = goosegram::input_video("https://example.com/v.mp4");
    assert(video.kind == "video");

    assert(goosegram::mime_from_filename("a.JPG") ==
           "application/octet-stream");
    assert(goosegram::mime_from_filename("a.jpg") == "image/jpeg");
    assert(goosegram::mime_from_filename("a.webp") == "image/webp");
    assert(goosegram::mime_from_filename("a.mp4") == "video/mp4");
    assert(goosegram::mime_from_filename("a.ogg") == "audio/ogg");
    assert(goosegram::mime_from_filename("a.bin") ==
           "application/octet-stream");

    var small = goosegram::PhotoSize {};
    small.file_id = "small";
    small.width = 90;
    small.height = 90;
    var big = goosegram::PhotoSize {};
    big.file_id = "big";
    big.width = 1280;
    big.height = 960;
    let largest, found = goosegram::photo_largest([small, big]);
    assert(found);
    assert(largest.file_id == "big");

    var message = goosegram::Message {};
    message.text = "/start@GowaaBot halo dunia";
    let name, args, is_command = goosegram::message_command(message);
    assert(is_command);
    assert(name == "start");
    assert(args == "halo dunia");
    assert(goosegram::message_is_command(message, "start"));
    assert(!goosegram::message_is_command(message, "help"));
    assert(goosegram::message_kind(message) ==
           goosegram::MessageKind.Text);
    assert(goosegram::message_kind_name(
        goosegram::MessageKind.Photo) == "photo");

    var plain = goosegram::Message {};
    plain.text = "halo";
    let _, _, plain_is_command = goosegram::message_command(plain);
    assert(!plain_is_command);

    assert(goosegram::update_kind_from_name("callback_query") ==
           goosegram::UpdateKind.CallbackQuery);
    assert(goosegram::update_kind_name(
        goosegram::UpdateKind.MyChatMember) == "my_chat_member");

    var member = goosegram::ChatMember {};
    member.status = "administrator";
    assert(goosegram::chat_member_is_admin(member));
    assert(goosegram::chat_member_is_present(member));
    member.status = "left";
    assert(!goosegram::chat_member_is_present(member));

    let allowed = goosegram::allowed_updates_json(
        "message, callback_query ,poll");
    assert(allowed ==
           "[\"message\",\"callback_query\",\"poll\"]");

    assert(goosegram::webhook_secret_matches("rahasia", "rahasia"));
    assert(!goosegram::webhook_secret_matches("salah", "rahasia"));
    assert(goosegram::webhook_secret_matches("apa saja", ""));
}
