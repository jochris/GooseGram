import goosegram from "../";

fn contains(text: u8[:], needle: u8[:]) -> bool {
    return goosegram::str_contains(text, needle);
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
    var prices_json: u8[>..] = [];
    goosegram::labeled_prices_json(prices_json, [
        goosegram::labeled_price("Produk", 100),
        goosegram::labeled_price("Ongkir", 25),
    ]);
    assert(contains(prices_json, "\"label\":\"Produk\""));
    assert(contains(prices_json, "\"amount\":100"));
    assert(contains(prices_json, "\"label\":\"Ongkir\""));
    assert(goosegram::invoice_total([
        goosegram::labeled_price("Produk", 100),
        goosegram::labeled_price("Ongkir", 25),
    ]) == 125);

    var shipping_json: u8[>..] = [];
    goosegram::shipping_options_json(shipping_json, [
        goosegram::shipping_option("fast", "Cepat", [
            goosegram::labeled_price("Ongkir", 5000),
        ]),
        goosegram::shipping_option("slow", "Santai", [
            goosegram::labeled_price("Ongkir", 2000),
        ]),
    ]);
    assert(contains(shipping_json, "\"id\":\"fast\""));
    assert(contains(shipping_json, "\"title\":\"Cepat\""));
    assert(contains(shipping_json, "\"amount\":5000"));
    assert(contains(shipping_json, "\"id\":\"slow\""));

    goosegram::mock_reset();
    var bot, bot_ok = goosegram::new_bot_with_options(
        "123456:ABC-DEF", goosegram::mock_options());
    assert(bot_ok);
    let chat = goosegram::chat_id(42);

    var invoice_options = goosegram::InvoiceOptions {};
    invoice_options.message_thread_id = 77;
    goosegram::mock_push_ok(
        "{\"message_id\":70,\"date\":1700000000,\"chat\":{\"id\":42,\"type\":\"private\"},\"invoice\":{\"title\":\"Premium\",\"description\":\"Sebulan\",\"start_parameter\":\"premium\",\"currency\":\"XTR\",\"total_amount\":100}}");
    let invoice_message, invoice_error = goosegram::send_invoice(
        bot, chat, "Premium", "Sebulan", "payload-1", "XTR",
        [goosegram::labeled_price("Premium", 100)], invoice_options);
    assert(goosegram::error_is_none(invoice_error));
    assert(invoice_message.message_id == 70);
    assert(invoice_message.has_invoice);
    assert(invoice_message.invoice.total_amount == 100);
    assert(last_path_contains("/sendInvoice"));
    assert(last_body_contains("\"provider_token\":\"\""));
    assert(last_body_contains("\"currency\":\"XTR\""));
    assert(last_body_contains("\"label\":\"Premium\""));
    assert(last_body_contains("\"amount\":100"));
    assert(last_body_contains("\"message_thread_id\":77"));

    var subscription_options = goosegram::InvoiceOptions {};
    subscription_options.subscription_period = 2592000;
    goosegram::mock_push_ok("\"https://t.me/$invoice-link\"");
    let link, link_error = goosegram::create_invoice_link(
        bot, "Premium", "Sebulan", "payload-1", "XTR",
        [goosegram::labeled_price("Premium", 100)],
        subscription_options);
    assert(goosegram::error_is_none(link_error));
    assert(link == "https://t.me/$invoice-link");
    assert(last_path_contains("/createInvoiceLink"));
    assert(last_body_contains("\"subscription_period\":2592000"));
    assert(last_body_contains("\"provider_token\":\"\""));

    let before_invalid = goosegram::mock_request_count();
    let _, xtr_error = goosegram::send_invoice(
        bot, chat, "Premium", "Sebulan", "payload-1", "XTR", [
            goosegram::labeled_price("Premium", 100),
            goosegram::labeled_price("Bonus", 10),
        ]);
    assert(xtr_error.kind == goosegram::ErrorKind.InvalidArgument);
    var bad_subscription = goosegram::InvoiceOptions {};
    bad_subscription.subscription_period = 1000;
    let _, subscription_error = goosegram::create_invoice_link(
        bot, "Premium", "Sebulan", "payload-1", "XTR",
        [goosegram::labeled_price("Premium", 100)],
        bad_subscription);
    assert(subscription_error.kind ==
           goosegram::ErrorKind.InvalidArgument);
    var usd_subscription = goosegram::InvoiceOptions {};
    usd_subscription.subscription_period = 2592000;
    let _, usd_error = goosegram::create_invoice_link(
        bot, "Premium", "Sebulan", "payload-1", "USD",
        [goosegram::labeled_price("Premium", 100)],
        usd_subscription);
    assert(usd_error.kind == goosegram::ErrorKind.InvalidArgument);
    assert(goosegram::mock_request_count() == before_invalid);

    goosegram::mock_push_ok("true");
    let shipping_answered, shipping_answer_error =
        goosegram::answer_shipping_query_ok(bot, "sq1", [
            goosegram::shipping_option("fast", "Cepat", [
                goosegram::labeled_price("Ongkir", 5000),
            ]),
        ]);
    assert(goosegram::error_is_none(shipping_answer_error));
    assert(shipping_answered);
    assert(last_path_contains("/answerShippingQuery"));
    assert(last_body_contains("\"shipping_query_id\":\"sq1\""));
    assert(last_body_contains("\"ok\":true"));
    assert(last_body_contains("\"shipping_options\""));
    assert(last_body_contains("\"id\":\"fast\""));

    goosegram::mock_push_ok("true");
    let shipping_rejected, shipping_reject_error =
        goosegram::answer_shipping_query_error(
            bot, "sq2", "alamat tidak terjangkau");
    assert(goosegram::error_is_none(shipping_reject_error));
    assert(shipping_rejected);
    assert(last_body_contains("\"ok\":false"));
    assert(last_body_contains(
        "\"error_message\":\"alamat tidak terjangkau\""));
    assert(!last_body_contains("\"shipping_options\""));

    goosegram::mock_push_ok("true");
    let checkout_answered, checkout_error =
        goosegram::answer_pre_checkout_query_ok(bot, "pc1");
    assert(goosegram::error_is_none(checkout_error));
    assert(checkout_answered);
    assert(last_path_contains("/answerPreCheckoutQuery"));
    assert(last_body_contains("\"pre_checkout_query_id\":\"pc1\""));
    assert(last_body_contains("\"ok\":true"));
    assert(!last_body_contains("\"error_message\""));

    goosegram::mock_push_ok("true");
    let checkout_rejected, checkout_reject_error =
        goosegram::answer_pre_checkout_query_error(
            bot, "pc2", "stok habis");
    assert(goosegram::error_is_none(checkout_reject_error));
    assert(checkout_rejected);
    assert(last_body_contains("\"ok\":false"));
    assert(last_body_contains("\"error_message\":\"stok habis\""));

    goosegram::mock_push_ok("true");
    let refunded, refund_error =
        goosegram::refund_star_payment(bot, 42, "charge-1");
    assert(goosegram::error_is_none(refund_error));
    assert(refunded);
    assert(last_path_contains("/refundStarPayment"));
    assert(last_body_contains("\"user_id\":42"));
    assert(last_body_contains(
        "\"telegram_payment_charge_id\":\"charge-1\""));

    goosegram::mock_push_ok(
        "{\"transactions\":[{\"id\":\"tx1\",\"amount\":100,\"nanostar_amount\":500,\"date\":1700000000,\"source\":{\"type\":\"user\",\"user\":{\"id\":42,\"is_bot\":false,\"first_name\":\"Nathan\"},\"invoice_payload\":\"payload-1\",\"subscription_period\":2592000},\"receiver\":{\"type\":\"chat\",\"chat\":{\"id\":-1001,\"type\":\"supergroup\",\"title\":\"Grup\"}}}]}");
    let transactions, transactions_error =
        goosegram::get_star_transactions(bot, 0, 10);
    assert(goosegram::error_is_none(transactions_error));
    assert(transactions.len == 1);
    assert(transactions[0].id == "tx1");
    assert(transactions[0].amount == 100);
    assert(transactions[0].nanostar_amount == 500);
    assert(transactions[0].has_source);
    assert(transactions[0].source.type_name == "user");
    assert(transactions[0].source.has_user);
    assert(transactions[0].source.user.first_name == "Nathan");
    assert(transactions[0].source.invoice_payload == "payload-1");
    assert(transactions[0].source.subscription_period == 2592000);
    assert(transactions[0].has_receiver);
    assert(transactions[0].receiver.type_name == "chat");
    assert(transactions[0].receiver.has_chat);
    assert(transactions[0].receiver.chat.id == -1001);
    assert(last_path_contains("/getStarTransactions"));
    assert(last_body_contains("\"limit\":10"));

    goosegram::mock_push_ok(
        "{\"message_id\":80,\"date\":1700000000,\"chat\":{\"id\":42,\"type\":\"private\"},\"game\":{\"title\":\"Gameku\",\"description\":\"Seru\",\"photo\":[{\"file_id\":\"gp\",\"file_unique_id\":\"gpu\",\"width\":10,\"height\":10}]}}");
    let game_message, game_error =
        goosegram::send_game(bot, chat, "gameku");
    assert(goosegram::error_is_none(game_error));
    assert(game_message.has_game);
    assert(game_message.game.title == "Gameku");
    assert(last_path_contains("/sendGame"));
    assert(last_body_contains("\"game_short_name\":\"gameku\""));

    goosegram::mock_push_ok(
        "{\"message_id\":80,\"date\":1700000000,\"chat\":{\"id\":42,\"type\":\"private\"},\"game\":{\"title\":\"Gameku\",\"description\":\"Seru\",\"photo\":[]}}");
    let scored, score_error =
        goosegram::set_game_score(bot, 42, 900, chat, 80);
    assert(goosegram::error_is_none(score_error));
    assert(scored.message_id == 80);
    assert(last_path_contains("/setGameScore"));
    assert(last_body_contains("\"user_id\":42"));
    assert(last_body_contains("\"score\":900"));
    assert(last_body_contains("\"message_id\":80"));

    goosegram::mock_push_ok("true");
    let scored_true, score_true_error =
        goosegram::set_game_score(bot, 42, 950, chat, 80);
    assert(goosegram::error_is_none(score_true_error));
    assert(scored_true.message_id == 0);

    goosegram::mock_push_ok("true");
    let inline_scored, inline_score_error =
        goosegram::set_inline_game_score(bot, 42, 700, "inline-1");
    assert(goosegram::error_is_none(inline_score_error));
    assert(inline_scored);
    assert(last_path_contains("/setGameScore"));
    assert(last_body_contains("\"inline_message_id\":\"inline-1\""));
    assert(last_body_contains("\"score\":700"));

    goosegram::mock_push_ok(
        "[{\"position\":1,\"user\":{\"id\":42,\"is_bot\":false,\"first_name\":\"Nathan\"},\"score\":900},{\"position\":2,\"user\":{\"id\":43,\"is_bot\":false,\"first_name\":\"Celestia\"},\"score\":800}]");
    let scores, scores_error =
        goosegram::get_game_high_scores(bot, 42, chat, 80);
    assert(goosegram::error_is_none(scores_error));
    assert(scores.len == 2);
    assert(scores[0].position == 1);
    assert(scores[0].user.first_name == "Nathan");
    assert(scores[0].score == 900);
    assert(scores[1].score == 800);
    assert(last_path_contains("/getGameHighScores"));

    let game_callback, game_callback_ok = goosegram::parse_update(
        "{\"update_id\":300,\"callback_query\":{\"id\":\"cb1\",\"from\":{\"id\":42,\"is_bot\":false,\"first_name\":\"Nathan\"},\"chat_instance\":\"ci1\",\"game_short_name\":\"gameku\"}}");
    assert(game_callback_ok);
    assert(game_callback.has_callback_query);
    assert(game_callback.callback_query.game_short_name == "gameku");
    assert(goosegram::callback_is_game(
        game_callback.callback_query));
    let plain_callback, plain_callback_ok = goosegram::parse_update(
        "{\"update_id\":301,\"callback_query\":{\"id\":\"cb2\",\"from\":{\"id\":42,\"is_bot\":false,\"first_name\":\"Nathan\"},\"chat_instance\":\"ci1\",\"data\":\"menu\"}}");
    assert(plain_callback_ok);
    assert(!goosegram::callback_is_game(
        plain_callback.callback_query));

    var story_result: u8[>..] = [];
    story_result.append(
        "{\"chat\":{\"id\":42,\"type\":\"private\"},\"id\":9}");

    goosegram::mock_push_ok(story_result);
    let posted, post_error = goosegram::post_story(
        bot, "bc1", goosegram::input_story_photo("photo-id"), 86400,
        goosegram::StoryOptions {}, [
            goosegram::story_area_location(
                50.0, 50.0, 20.0, 10.0, -2.9761, 104.7754),
            goosegram::story_area_reaction(
                50.0, 80.0, 20.0, 10.0, "🔥"),
        ]);
    assert(goosegram::error_is_none(post_error));
    assert(posted.id == 9);
    assert(posted.chat.id == 42);
    assert(last_path_contains("/postStory"));
    assert(last_body_contains("\"business_connection_id\":\"bc1\""));
    assert(last_body_contains("\"type\":\"photo\""));
    assert(last_body_contains("\"photo\":\"photo-id\""));
    assert(last_body_contains("\"active_period\":86400"));
    assert(last_body_contains("\"type\":\"location\""));
    assert(last_body_contains("\"latitude\":-2.9761"));
    assert(last_body_contains("\"longitude\":104.7754"));
    assert(last_body_contains("\"type\":\"suggested_reaction\""));
    assert(last_body_contains("\"emoji\":\"🔥\""));

    goosegram::mock_push_ok(story_result);
    var upload = goosegram::input_story_photo_upload(
        "story.jpg", "fake-jpeg");
    let uploaded, upload_error =
        goosegram::post_story_upload(bot, "bc1", upload, 43200);
    assert(goosegram::error_is_none(upload_error));
    assert(uploaded.id == 9);
    assert(last_path_contains("/postStory"));
    assert(last_body_contains("attach://story_file"));
    assert(last_body_contains("name=\"story_file\""));
    assert(last_body_contains("filename=\"story.jpg\""));
    assert(last_body_contains("fake-jpeg"));
    assert(last_body_contains("name=\"active_period\""));
    assert(last_body_contains("43200"));

    goosegram::mock_push_ok(story_result);
    let file_posted, file_post_error = goosegram::post_story(
        bot, "bc1", goosegram::input_story_photo_file("README.md"),
        21600);
    assert(goosegram::error_is_none(file_post_error));
    assert(file_posted.id == 9);
    assert(last_body_contains("attach://story_file"));
    assert(last_body_contains("filename=\"README.md\""));
    assert(last_body_contains("# GooseGram"));

    goosegram::mock_push_ok(story_result);
    let edited_story, edit_story_error = goosegram::edit_story(
        bot, "bc1", 9, goosegram::input_story_photo("photo-2"));
    assert(goosegram::error_is_none(edit_story_error));
    assert(edited_story.id == 9);
    assert(last_path_contains("/editStory"));
    assert(last_body_contains("\"story_id\":9"));
    assert(last_body_contains("\"photo\":\"photo-2\""));
    assert(!last_body_contains("\"active_period\""));

    goosegram::mock_push_ok(story_result);
    let reposted, repost_error =
        goosegram::repost_story(bot, "bc1", 42, 9, 172800);
    assert(goosegram::error_is_none(repost_error));
    assert(reposted.id == 9);
    assert(last_path_contains("/repostStory"));
    assert(last_body_contains("\"from_chat_id\":42"));
    assert(last_body_contains("\"from_story_id\":9"));
    assert(last_body_contains("\"active_period\":172800"));

    goosegram::mock_push_ok("true");
    let story_deleted, delete_story_error =
        goosegram::delete_story(bot, "bc1", 9);
    assert(goosegram::error_is_none(delete_story_error));
    assert(story_deleted);
    assert(last_path_contains("/deleteStory"));
    assert(last_body_contains("\"story_id\":9"));

    let before_story_invalid = goosegram::mock_request_count();
    let _, period_error = goosegram::post_story(
        bot, "bc1", goosegram::input_story_photo("photo-id"), 3600);
    assert(period_error.kind ==
           goosegram::ErrorKind.InvalidArgument);
    let _, repost_period_error =
        goosegram::repost_story(bot, "bc1", 42, 9, 3600);
    assert(repost_period_error.kind ==
           goosegram::ErrorKind.InvalidArgument);
    assert(goosegram::mock_request_count() ==
           before_story_invalid);
    assert(goosegram::story_active_period_is_valid(86400));
    assert(!goosegram::story_active_period_is_valid(3600));

    var video_json: u8[>..] = [];
    goosegram::story_content_json(
        video_json, goosegram::input_story_video("video-id", 15),
        "story_file");
    assert(contains(video_json, "\"type\":\"video\""));
    assert(contains(video_json, "\"video\":\"attach://story_file\""));
    assert(contains(video_json, "\"duration\":15"));
    assert(!contains(video_json, "video-id"));

    var link_area_json: u8[>..] = [];
    goosegram::story_area_json(link_area_json,
        goosegram::story_area_link(
            50.0, 50.0, 20.0, 10.0, "https://example.com"));
    assert(contains(link_area_json, "\"type\":\"link\""));
    assert(contains(link_area_json,
                    "\"url\":\"https://example.com\""));
    assert(contains(link_area_json, "\"x_percentage\""));

    var gift_area_json: u8[>..] = [];
    goosegram::story_area_json(gift_area_json,
        goosegram::story_area_unique_gift(
            50.0, 50.0, 20.0, 10.0, "GiftKu"));
    assert(contains(gift_area_json, "\"type\":\"unique_gift\""));
    assert(contains(gift_area_json, "\"name\":\"GiftKu\""));

    let forum_chat = goosegram::chat_id(-1001);
    var create_options = goosegram::ForumTopicOptions {};
    create_options.icon_color = 7322096;
    goosegram::mock_push_ok(
        "{\"message_thread_id\":123,\"name\":\"Umum\",\"icon_color\":7322096,\"is_name_implicit\":false}");
    let topic, topic_error = goosegram::create_forum_topic(
        bot, forum_chat, "Umum", create_options);
    assert(goosegram::error_is_none(topic_error));
    assert(topic.message_thread_id == 123);
    assert(topic.name == "Umum");
    assert(topic.icon_color == 7322096);
    assert(last_path_contains("/createForumTopic"));
    assert(last_body_contains("\"name\":\"Umum\""));
    assert(last_body_contains("\"icon_color\":7322096"));

    var edit_options = goosegram::forum_topic_options("Baru");
    edit_options.clear_icon_custom_emoji_id = true;
    goosegram::mock_push_ok("true");
    let topic_edited, topic_edit_error = goosegram::edit_forum_topic(
        bot, forum_chat, 123, edit_options);
    assert(goosegram::error_is_none(topic_edit_error));
    assert(topic_edited);
    assert(last_path_contains("/editForumTopic"));
    assert(last_body_contains("\"message_thread_id\":123"));
    assert(last_body_contains("\"name\":\"Baru\""));
    assert(last_body_contains("\"icon_custom_emoji_id\":\"\""));

    goosegram::mock_push_ok("true");
    let topic_closed, topic_close_error =
        goosegram::close_forum_topic(bot, forum_chat, 123);
    assert(goosegram::error_is_none(topic_close_error));
    assert(topic_closed);
    assert(last_path_contains("/closeForumTopic"));
    assert(last_body_contains("\"message_thread_id\":123"));

    goosegram::mock_push_ok("true");
    let topic_reopened, topic_reopen_error =
        goosegram::reopen_forum_topic(bot, forum_chat, 123);
    assert(goosegram::error_is_none(topic_reopen_error));
    assert(topic_reopened);
    assert(last_path_contains("/reopenForumTopic"));

    goosegram::mock_push_ok("true");
    let topic_unpinned, topic_unpin_error =
        goosegram::unpin_all_forum_topic_messages(
            bot, forum_chat, 123);
    assert(goosegram::error_is_none(topic_unpin_error));
    assert(topic_unpinned);
    assert(last_path_contains("/unpinAllForumTopicMessages"));

    goosegram::mock_push_ok("true");
    let topic_deleted, topic_delete_error =
        goosegram::delete_forum_topic(bot, forum_chat, 123);
    assert(goosegram::error_is_none(topic_delete_error));
    assert(topic_deleted);
    assert(last_path_contains("/deleteForumTopic"));

    goosegram::mock_push_ok("true");
    let general_edited, general_edit_error =
        goosegram::edit_general_forum_topic(bot, forum_chat, "General");
    assert(goosegram::error_is_none(general_edit_error));
    assert(general_edited);
    assert(last_path_contains("/editGeneralForumTopic"));
    assert(last_body_contains("\"name\":\"General\""));

    goosegram::mock_push_ok("true");
    let general_closed, general_close_error =
        goosegram::close_general_forum_topic(bot, forum_chat);
    assert(goosegram::error_is_none(general_close_error));
    assert(general_closed);
    assert(last_path_contains("/closeGeneralForumTopic"));

    goosegram::mock_push_ok("true");
    let general_reopened, general_reopen_error =
        goosegram::reopen_general_forum_topic(bot, forum_chat);
    assert(goosegram::error_is_none(general_reopen_error));
    assert(general_reopened);
    assert(last_path_contains("/reopenGeneralForumTopic"));

    goosegram::mock_push_ok("true");
    let general_hidden, general_hide_error =
        goosegram::hide_general_forum_topic(bot, forum_chat);
    assert(goosegram::error_is_none(general_hide_error));
    assert(general_hidden);
    assert(last_path_contains("/hideGeneralForumTopic"));

    goosegram::mock_push_ok("true");
    let general_unhidden, general_unhide_error =
        goosegram::unhide_general_forum_topic(bot, forum_chat);
    assert(goosegram::error_is_none(general_unhide_error));
    assert(general_unhidden);
    assert(last_path_contains("/unhideGeneralForumTopic"));

    goosegram::mock_push_ok("true");
    let general_unpinned, general_unpin_error =
        goosegram::unpin_all_general_forum_topic_messages(
            bot, forum_chat);
    assert(goosegram::error_is_none(general_unpin_error));
    assert(general_unpinned);
    assert(last_path_contains(
        "/unpinAllGeneralForumTopicMessages"));

    let created_message, created_ok = goosegram::parse_message(
        "{\"message_id\":90,\"message_thread_id\":123,\"is_topic_message\":true,\"date\":1700000000,\"chat\":{\"id\":-1001,\"type\":\"supergroup\",\"is_forum\":true},\"forum_topic_created\":{\"name\":\"Umum\",\"icon_color\":7322096}}");
    assert(created_ok);
    assert(created_message.is_topic_message);
    assert(created_message.message_thread_id == 123);
    assert(created_message.has_forum_topic_created);
    assert(created_message.forum_topic_created.name == "Umum");
    assert(created_message.forum_topic_created.icon_color ==
           7322096);

    let edited_topic_message, edited_topic_ok =
        goosegram::parse_message(
            "{\"message_id\":91,\"message_thread_id\":123,\"is_topic_message\":true,\"date\":1700000000,\"chat\":{\"id\":-1001,\"type\":\"supergroup\"},\"forum_topic_edited\":{\"name\":\"Baru\"}}");
    assert(edited_topic_ok);
    assert(edited_topic_message.has_forum_topic_edited);
    assert(edited_topic_message.forum_topic_edited.has_name);
    assert(edited_topic_message.forum_topic_edited.name == "Baru");

    let closed_topic_message, closed_topic_ok =
        goosegram::parse_message(
            "{\"message_id\":92,\"message_thread_id\":123,\"date\":1700000000,\"chat\":{\"id\":-1001,\"type\":\"supergroup\"},\"forum_topic_closed\":{}}");
    assert(closed_topic_ok);
    assert(closed_topic_message.forum_topic_closed);
    let reopened_topic_message, reopened_topic_ok =
        goosegram::parse_message(
            "{\"message_id\":93,\"message_thread_id\":123,\"date\":1700000000,\"chat\":{\"id\":-1001,\"type\":\"supergroup\"},\"forum_topic_reopened\":{}}");
    assert(reopened_topic_ok);
    assert(reopened_topic_message.forum_topic_reopened);

    let hidden_message, hidden_ok = goosegram::parse_message(
        "{\"message_id\":94,\"date\":1700000000,\"chat\":{\"id\":-1001,\"type\":\"supergroup\"},\"general_forum_topic_hidden\":{}}");
    assert(hidden_ok);
    assert(hidden_message.general_forum_topic_hidden);
    assert(!hidden_message.general_forum_topic_unhidden);
    let unhidden_message, unhidden_ok = goosegram::parse_message(
        "{\"message_id\":95,\"date\":1700000000,\"chat\":{\"id\":-1001,\"type\":\"supergroup\"},\"general_forum_topic_unhidden\":{}}");
    assert(unhidden_ok);
    assert(unhidden_message.general_forum_topic_unhidden);

    let parsed_invoice_message, parsed_invoice_ok =
        goosegram::parse_message(
            "{\"message_id\":96,\"date\":1700000000,\"chat\":{\"id\":42,\"type\":\"private\"},\"invoice\":{\"title\":\"Premium\",\"description\":\"Sebulan\",\"start_parameter\":\"premium\",\"currency\":\"XTR\",\"total_amount\":100}}");
    assert(parsed_invoice_ok);
    assert(parsed_invoice_message.has_invoice);
    assert(parsed_invoice_message.invoice.title == "Premium");
    assert(parsed_invoice_message.invoice.currency == "XTR");
    assert(goosegram::message_kind(parsed_invoice_message) ==
           goosegram::MessageKind.Invoice);

    let paid_message, paid_ok = goosegram::parse_message(
        "{\"message_id\":97,\"date\":1700000000,\"chat\":{\"id\":42,\"type\":\"private\"},\"successful_payment\":{\"currency\":\"XTR\",\"total_amount\":100,\"invoice_payload\":\"payload-1\",\"telegram_payment_charge_id\":\"charge-1\",\"provider_payment_charge_id\":\"\",\"order_info\":{\"name\":\"Nathan\",\"email\":\"n@example.com\",\"shipping_address\":{\"country_code\":\"ID\",\"state\":\"Sumsel\",\"city\":\"Palembang\",\"street_line1\":\"Jl. Merdeka\",\"post_code\":\"30111\"}}}}");
    assert(paid_ok);
    assert(paid_message.has_successful_payment);
    assert(paid_message.successful_payment.currency == "XTR");
    assert(paid_message.successful_payment.total_amount == 100);
    assert(paid_message.successful_payment.invoice_payload ==
           "payload-1");
    assert(paid_message.successful_payment.has_order_info);
    assert(paid_message.successful_payment.order_info.name ==
           "Nathan");
    assert(paid_message.successful_payment.order_info.email ==
           "n@example.com");
    assert(paid_message.successful_payment.order_info
               .has_shipping_address);
    assert(paid_message.successful_payment.order_info
               .shipping_address.city == "Palembang");

    let refunded_message, refunded_ok = goosegram::parse_message(
        "{\"message_id\":98,\"date\":1700000000,\"chat\":{\"id\":42,\"type\":\"private\"},\"refunded_payment\":{\"currency\":\"XTR\",\"total_amount\":100,\"invoice_payload\":\"payload-1\",\"telegram_payment_charge_id\":\"charge-1\"}}");
    assert(refunded_ok);
    assert(refunded_message.has_refunded_payment);
    assert(refunded_message.refunded_payment.total_amount == 100);
    assert(refunded_message.refunded_payment
               .telegram_payment_charge_id == "charge-1");

    let parsed_game_message, parsed_game_ok =
        goosegram::parse_message(
            "{\"message_id\":99,\"date\":1700000000,\"chat\":{\"id\":42,\"type\":\"private\"},\"game\":{\"title\":\"Gameku\",\"description\":\"Seru\",\"photo\":[{\"file_id\":\"gp\",\"file_unique_id\":\"gpu\",\"width\":10,\"height\":10}]}}");
    assert(parsed_game_ok);
    assert(parsed_game_message.has_game);
    assert(parsed_game_message.game.title == "Gameku");
    assert(parsed_game_message.game.photo_count == 1);
    assert(goosegram::message_kind(parsed_game_message) ==
           goosegram::MessageKind.Game);

    let parsed_topic, parsed_topic_ok = goosegram::parse_forum_topic(
        "{\"message_thread_id\":123,\"name\":\"Umum\",\"icon_color\":7322096,\"icon_custom_emoji_id\":\"ce1\"}");
    assert(parsed_topic_ok);
    assert(parsed_topic.message_thread_id == 123);
    assert(parsed_topic.name == "Umum");
    assert(parsed_topic.icon_custom_emoji_id == "ce1");

    let parsed_story, parsed_story_ok = goosegram::parse_story(
        "{\"chat\":{\"id\":42,\"type\":\"private\"},\"id\":9}");
    assert(parsed_story_ok);
    assert(parsed_story.id == 9);
    assert(parsed_story.chat.id == 42);

    let parsed_invoice, parsed_invoice_direct_ok =
        goosegram::parse_invoice(
            "{\"title\":\"Premium\",\"description\":\"Sebulan\",\"currency\":\"XTR\",\"total_amount\":100}");
    assert(parsed_invoice_direct_ok);
    assert(parsed_invoice.total_amount == 100);

    let parsed_game, parsed_game_direct_ok = goosegram::parse_game(
        "{\"title\":\"Gameku\",\"description\":\"Seru\",\"photo\":[]}");
    assert(parsed_game_direct_ok);
    assert(parsed_game.title == "Gameku");
}
