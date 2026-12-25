import goosegram from "../";

fn result_json(result: goosegram::InlineQueryResult) -> u8[>..] {
    var out: u8[>..] = [];
    goosegram::inline_result_json(out, result);
    return out;
}

fn contains(text: u8[:], needle: u8[:]) -> bool {
    return goosegram::str_contains(text, needle);
}

fn last_body_contains(needle: u8[:]) -> bool {
    let body, found = goosegram::mock_last_request_body();
    return found && goosegram::str_contains(body, needle);
}

fn main() {
    let article = result_json(goosegram::inline_article(
        "a1", "Judul", "isi", "desc"));
    assert(contains(article, "\"type\":\"article\""));
    assert(contains(article, "\"message_text\":\"isi\""));

    let photo = result_json(goosegram::inline_result_with_caption(
        goosegram::inline_photo("p1", "https://x/p.jpg",
                                "https://x/t.jpg", "Foto"),
        "cap", "HTML"));
    assert(contains(photo, "\"photo_url\":\"https://x/p.jpg\""));
    assert(contains(photo, "\"caption\":\"cap\""));

    let gif = result_json(goosegram::inline_gif(
        "g1", "https://x/a.gif", "https://x/t.jpg"));
    assert(contains(gif, "\"gif_url\""));
    let mpeg4 = result_json(goosegram::inline_mpeg4_gif(
        "m1", "https://x/a.mp4", "https://x/t.jpg"));
    assert(contains(mpeg4, "\"type\":\"mpeg4_gif\""));
    assert(contains(mpeg4, "\"mpeg4_url\""));

    let video = result_json(goosegram::inline_video(
        "v1", "https://x/v.mp4", "video/mp4", "https://x/t.jpg",
        "Video"));
    assert(contains(video, "\"video_url\""));
    assert(contains(video, "\"mime_type\":\"video/mp4\""));

    let audio = result_json(goosegram::inline_audio(
        "au1", "https://x/a.mp3", "Lagu"));
    assert(contains(audio, "\"audio_url\""));
    let voice = result_json(goosegram::inline_voice(
        "vo1", "https://x/v.ogg", "Suara"));
    assert(contains(voice, "\"voice_url\""));
    let document = result_json(goosegram::inline_document(
        "d1", "https://x/a.pdf", "Dokumen", "application/pdf"));
    assert(contains(document, "\"document_url\""));

    let location = result_json(goosegram::inline_location(
        "l1", -2.9761, 104.7754, "Palembang"));
    assert(contains(location, "\"latitude\":-2.9761"));
    assert(contains(location, "\"longitude\":104.7754"));
    let venue = result_json(goosegram::inline_venue(
        "ve1", -2.9761, 104.7754, "Tempat", "Jl. Merdeka"));
    assert(contains(venue, "\"address\":\"Jl. Merdeka\""));
    let contact = result_json(goosegram::inline_contact(
        "c1", "+628123", "Nathan"));
    assert(contains(contact, "\"phone_number\":\"+628123\""));
    let game = result_json(goosegram::inline_game("ga1", "gameku"));
    assert(contains(game, "\"game_short_name\":\"gameku\""));

    let cached_photo = result_json(
        goosegram::inline_cached_photo("cp1", "photo-id"));
    assert(contains(cached_photo, "\"photo_file_id\":\"photo-id\""));
    let cached_gif = result_json(
        goosegram::inline_cached_gif("cg1", "gif-id"));
    assert(contains(cached_gif, "\"gif_file_id\":\"gif-id\""));
    let cached_mpeg4 = result_json(
        goosegram::inline_cached_mpeg4_gif("cm1", "mpeg4-id"));
    assert(contains(cached_mpeg4, "\"mpeg4_file_id\":\"mpeg4-id\""));
    let cached_video = result_json(
        goosegram::inline_cached_video("cv1", "video-id", "Video"));
    assert(contains(cached_video, "\"video_file_id\":\"video-id\""));
    let cached_audio = result_json(
        goosegram::inline_cached_audio("ca1", "audio-id"));
    assert(contains(cached_audio, "\"audio_file_id\":\"audio-id\""));
    let cached_voice = result_json(
        goosegram::inline_cached_voice("cvo1", "voice-id", "Suara"));
    assert(contains(cached_voice, "\"voice_file_id\":\"voice-id\""));
    let cached_document = result_json(
        goosegram::inline_cached_document("cd1", "doc-id", "Doc"));
    assert(contains(cached_document,
                    "\"document_file_id\":\"doc-id\""));
    let sticker = result_json(
        goosegram::inline_sticker("s1", "sticker-id"));
    assert(contains(sticker, "\"sticker_file_id\":\"sticker-id\""));

    assert(goosegram::inline_result_is_valid(
        goosegram::inline_photo("ok", "https://x/p.jpg")));
    assert(!goosegram::inline_result_is_valid(
        goosegram::inline_photo("bad", "")));
    assert(!goosegram::inline_result_is_valid(
        goosegram::inline_video("bad2", "https://x/v.mp4", "",
                                "", "")));

    let with_content = result_json(
        goosegram::inline_result_with_content(
            goosegram::inline_photo("wc1", "https://x/p.jpg"),
            goosegram::inline_location_content(-2.9761, 104.7754)));
    assert(contains(with_content, "\"input_message_content\""));
    assert(contains(with_content, "\"latitude\":-2.9761"));

    goosegram::mock_reset();
    var bot, bot_ok = goosegram::new_bot_with_options(
        "123456:ABC-DEF", goosegram::mock_options());
    assert(bot_ok);
    let chat = goosegram::chat_id(42);

    goosegram::mock_push_ok("true");
    let answered, answer_error = goosegram::answer_inline_query(
        bot, "iq1", [
            goosegram::inline_photo("p1", "https://x/p.jpg"),
            goosegram::inline_cached_sticker("s1", "sticker-id"),
            goosegram::inline_game("g1", "gameku"),
        ]);
    assert(goosegram::error_is_none(answer_error));
    assert(answered);
    assert(last_body_contains("\"photo_url\""));
    assert(last_body_contains("\"sticker_file_id\""));
    assert(last_body_contains("\"game_short_name\""));

    let before = goosegram::mock_request_count();
    let _, duplicate_error = goosegram::answer_inline_query(
        bot, "iq2", [
            goosegram::inline_photo("same", "https://x/p.jpg"),
            goosegram::inline_photo("same", "https://x/q.jpg"),
        ]);
    assert(duplicate_error.kind ==
           goosegram::ErrorKind.InvalidArgument);
    assert(goosegram::mock_request_count() == before);

    var group_json: u8[>..] = [];
    group_json.append(
        "[{\"message_id\":30,\"date\":1700000000,\"chat\":{\"id\":42,\"type\":\"private\"},\"photo\":[{\"file_id\":\"p\",\"file_unique_id\":\"pu\",\"width\":10,\"height\":10}]},");
    group_json.append(
        "{\"message_id\":31,\"date\":1700000000,\"chat\":{\"id\":42,\"type\":\"private\"},\"video\":{\"file_id\":\"v\",\"file_unique_id\":\"vu\",\"width\":10,\"height\":10,\"duration\":3}}]");
    goosegram::mock_push_ok(group_json);
    var uploads = goosegram::media_group_uploads_new();
    assert(goosegram::media_group_uploads_add_photo(
        uploads, "satu.jpg", "fake-jpeg", "satu"));
    assert(goosegram::media_group_uploads_add_video(
        uploads, "dua.mp4", "fake-mp4", "dua"));
    let group, group_error =
        goosegram::send_media_group_uploads(bot, chat, uploads);
    assert(goosegram::error_is_none(group_error));
    assert(group.len == 2);
    assert(last_body_contains("attach://media0"));
    assert(last_body_contains("attach://media1"));
    assert(last_body_contains("name=\"media0\""));
    assert(last_body_contains("filename=\"satu.jpg\""));
    assert(last_body_contains("fake-jpeg"));
    assert(last_body_contains("filename=\"dua.mp4\""));
    assert(last_body_contains("fake-mp4"));

    goosegram::mock_push_ok(group_json);
    let file_group, file_group_error = goosegram::send_media_group(
        bot, chat, [
            goosegram::input_document_file("test/mock_server.goose",
                                           "satu"),
            goosegram::input_document_file("README.md", "dua"),
        ]);
    assert(goosegram::error_is_none(file_group_error));
    assert(file_group.len == 2);
    assert(last_body_contains("attach://media0"));
    assert(last_body_contains("filename=\"mock_server.goose\""));
    assert(last_body_contains("filename=\"README.md\""));

    let request_before = goosegram::mock_request_count();
    let _, mix_error = goosegram::send_media_group(bot, chat, [
        goosegram::input_audio("audio-id"),
        goosegram::input_photo("photo-id"),
    ]);
    assert(mix_error.kind == goosegram::ErrorKind.InvalidArgument);
    let _, document_mix_error = goosegram::send_media_group(
        bot, chat, [
            goosegram::input_document("doc-id"),
            goosegram::input_video("video-id"),
        ]);
    assert(document_mix_error.kind ==
           goosegram::ErrorKind.InvalidArgument);
    assert(goosegram::mock_request_count() == request_before);

    goosegram::mock_push_ok(group_json);
    var audio_uploads = goosegram::media_group_uploads_new();
    assert(goosegram::media_group_uploads_add_audio(
        audio_uploads, "a.mp3", "fake-audio"));
    assert(goosegram::media_group_uploads_add(
        audio_uploads, goosegram::input_audio("audio-id"), "", ""));
    let audio_group, audio_error =
        goosegram::send_media_group_uploads(bot, chat,
                                            audio_uploads);
    assert(goosegram::error_is_none(audio_error));
    assert(audio_group.len == 2);
    assert(last_body_contains("\"media\":\"audio-id\""));
    assert(last_body_contains("attach://media0"));

    let message, message_ok = goosegram::parse_message(
        "{\"message_id\":10,\"date\":1700000000,\"chat\":{\"id\":42,\"type\":\"private\"},\"text\":\"luar\",\"reply_to_message\":{\"message_id\":9,\"date\":1699999999,\"chat\":{\"id\":42,\"type\":\"private\"},\"from\":{\"id\":7,\"is_bot\":false,\"first_name\":\"Celestia\"},\"text\":\"tengah\",\"reply_to_message\":{\"message_id\":8,\"date\":1699999998,\"chat\":{\"id\":42,\"type\":\"private\"},\"caption\":\"dalam\",\"photo\":[{\"file_id\":\"small\",\"file_unique_id\":\"s\",\"width\":10,\"height\":10},{\"file_id\":\"big\",\"file_unique_id\":\"b\",\"width\":100,\"height\":100}],\"reply_to_message\":{\"message_id\":7,\"date\":1699999997,\"chat\":{\"id\":42,\"type\":\"private\"},\"text\":\"paling dalam\",\"reply_to_message\":{\"message_id\":6,\"date\":1699999996,\"chat\":{\"id\":42,\"type\":\"private\"},\"text\":\"kelewat\",\"reply_to_message\":{\"message_id\":5,\"date\":1699999995,\"chat\":{\"id\":42,\"type\":\"private\"},\"text\":\"tidak tersimpan\"}}}}}}");
    assert(message_ok);
    assert(message.reply_count == 4);
    assert(message.reply_truncated);
    assert(message.reply_chain[0].message_id == 9);
    assert(message.reply_chain[0].text == "tengah");
    assert(message.reply_chain[0].from.first_name == "Celestia");
    assert(message.reply_chain[1].caption == "dalam");
    assert(message.reply_chain[1].photo.file_id == "big");
    assert(message.reply_chain[1].photo_count == 2);
    assert(message.reply_chain[3].text == "kelewat");
    let reply, reply_found = goosegram::message_reply(message);
    assert(reply_found);
    assert(reply.message_id == 9);
    assert(goosegram::reply_message_kind(reply) ==
           goosegram::MessageKind.Text);

    let reaction, reaction_ok = goosegram::parse_update(
        "{\"update_id\":200,\"message_reaction\":{\"chat\":{\"id\":-1001,\"type\":\"supergroup\"},\"message_id\":55,\"user\":{\"id\":42,\"is_bot\":false,\"first_name\":\"Nathan\"},\"date\":1700000000,\"old_reaction\":[{\"type\":\"emoji\",\"emoji\":\"👍\"}],\"new_reaction\":[{\"type\":\"custom_emoji\",\"custom_emoji_id\":\"ce1\"},{\"type\":\"paid\"}]}}");
    assert(reaction_ok);
    assert(reaction.kind == goosegram::UpdateKind.MessageReaction);
    assert(reaction.has_message_reaction);
    assert(reaction.message_reaction.message_id == 55);
    assert(reaction.message_reaction.user.first_name == "Nathan");
    assert(reaction.message_reaction.old_count == 1);
    assert(reaction.message_reaction.new_count == 2);
    assert(reaction.message_reaction.new_reaction[0]
               .custom_emoji_id == "ce1");
    assert(reaction.message_reaction.new_reaction[1].type_name ==
           "paid");

    let reaction_count, count_ok = goosegram::parse_update(
        "{\"update_id\":201,\"message_reaction_count\":{\"chat\":{\"id\":-1002,\"type\":\"channel\"},\"message_id\":56,\"date\":1700000001,\"reactions\":[{\"type\":{\"type\":\"emoji\",\"emoji\":\"🔥\"},\"total_count\":12}]}}");
    assert(count_ok);
    assert(reaction_count.has_message_reaction_count);
    assert(reaction_count.message_reaction_count.reaction_count ==
           1);
    assert(reaction_count.message_reaction_count.reactions[0]
               .total_count == 12);

    let connection, connection_ok = goosegram::parse_update(
        "{\"update_id\":202,\"business_connection\":{\"id\":\"bc1\",\"user\":{\"id\":42,\"is_bot\":false,\"first_name\":\"Nathan\"},\"user_chat_id\":42,\"date\":1700000002,\"rights\":{\"can_reply\":true,\"can_read_messages\":true},\"is_enabled\":true}}");
    assert(connection_ok);
    assert(connection.kind ==
           goosegram::UpdateKind.BusinessConnection);
    assert(connection.business_connection.id == "bc1");
    assert(connection.business_connection.is_enabled);
    assert(connection.business_connection.rights.can_reply);

    let business, business_ok = goosegram::parse_update(
        "{\"update_id\":203,\"business_message\":{\"message_id\":60,\"date\":1700000003,\"chat\":{\"id\":43,\"type\":\"private\"},\"business_connection_id\":\"bc1\",\"text\":\"halo bisnis\"}}");
    assert(business_ok);
    assert(business.has_business_message);
    assert(business.business_message.text == "halo bisnis");
    assert(business.business_message.business_connection_id ==
           "bc1");
    assert(business.has_message);
    assert(business.message.message_id == 60);

    let edited_business, edited_ok = goosegram::parse_update(
        "{\"update_id\":204,\"edited_business_message\":{\"message_id\":60,\"date\":1700000003,\"edit_date\":1700000004,\"chat\":{\"id\":43,\"type\":\"private\"},\"business_connection_id\":\"bc1\",\"text\":\"edit\"}}");
    assert(edited_ok);
    assert(edited_business.has_edited_business_message);
    assert(edited_business.edited_message.text == "edit");

    let deleted, deleted_ok = goosegram::parse_update(
        "{\"update_id\":205,\"deleted_business_messages\":{\"business_connection_id\":\"bc1\",\"chat\":{\"id\":43,\"type\":\"private\"},\"message_ids\":[60,61,62]}}");
    assert(deleted_ok);
    assert(deleted.has_deleted_business_messages);
    assert(deleted.deleted_business_messages.message_count == 3);
    assert(deleted.deleted_business_messages.message_ids[2] == 62);

    let boost, boost_ok = goosegram::parse_update(
        "{\"update_id\":206,\"chat_boost\":{\"chat\":{\"id\":-1001,\"type\":\"supergroup\"},\"boost\":{\"boost_id\":\"boost1\",\"add_date\":1700000000,\"expiration_date\":1701000000,\"source\":{\"source\":\"premium\",\"user\":{\"id\":42,\"is_bot\":false,\"first_name\":\"Nathan\"}}}}}");
    assert(boost_ok);
    assert(boost.has_chat_boost);
    assert(boost.chat_boost.boost.boost_id == "boost1");
    assert(boost.chat_boost.boost.source.user.first_name ==
           "Nathan");

    let removed, removed_ok = goosegram::parse_update(
        "{\"update_id\":207,\"removed_chat_boost\":{\"chat\":{\"id\":-1001,\"type\":\"supergroup\"},\"boost_id\":\"boost1\",\"remove_date\":1702000000,\"source\":{\"source\":\"giveaway\",\"giveaway_message_id\":99,\"prize_star_count\":500,\"is_unclaimed\":true}}}");
    assert(removed_ok);
    assert(removed.has_removed_chat_boost);
    assert(removed.removed_chat_boost.source
               .giveaway_message_id == 99);
    assert(removed.removed_chat_boost.source.prize_star_count ==
           500);

    let purchased, purchased_ok = goosegram::parse_update(
        "{\"update_id\":208,\"purchased_paid_media\":{\"from\":{\"id\":42,\"is_bot\":false,\"first_name\":\"Nathan\"},\"paid_media_payload\":\"payload-1\"}}");
    assert(purchased_ok);
    assert(purchased.has_purchased_paid_media);
    assert(purchased.purchased_paid_media.paid_media_payload ==
           "payload-1");

    let shipping, shipping_ok = goosegram::parse_update(
        "{\"update_id\":209,\"shipping_query\":{\"id\":\"sq1\",\"from\":{\"id\":42,\"is_bot\":false,\"first_name\":\"Nathan\"},\"invoice_payload\":\"inv1\",\"shipping_address\":{\"country_code\":\"ID\",\"state\":\"Sumsel\",\"city\":\"Palembang\",\"street_line1\":\"Jl. Merdeka\",\"post_code\":\"30111\"}}}");
    assert(shipping_ok);
    assert(shipping.has_shipping_query);
    assert(shipping.shipping_query.shipping_address.city ==
           "Palembang");

    let pre_checkout, pre_ok = goosegram::parse_update(
        "{\"update_id\":210,\"pre_checkout_query\":{\"id\":\"pc1\",\"from\":{\"id\":42,\"is_bot\":false,\"first_name\":\"Nathan\"},\"currency\":\"XTR\",\"total_amount\":100,\"invoice_payload\":\"inv1\",\"order_info\":{\"name\":\"Nathan\",\"email\":\"n@example.com\"}}}");
    assert(pre_ok);
    assert(pre_checkout.has_pre_checkout_query);
    assert(pre_checkout.pre_checkout_query.total_amount == 100);
    assert(pre_checkout.pre_checkout_query.order_info.name ==
           "Nathan");

    assert(goosegram::update_kind_from_name("business_connection") ==
           goosegram::UpdateKind.BusinessConnection);
    assert(goosegram::update_kind_name(
        goosegram::UpdateKind.PurchasedPaidMedia) ==
           "purchased_paid_media");
}
