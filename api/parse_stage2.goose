import json;
import std;

namespace goosegram;

fn parse_invoice_node(node: json::Node?) -> Invoice {
    var invoice = Invoice {};
    if !node { return invoice; }
    invoice.title = node_str(node, "title", 128);
    invoice.description = node_str(node, "description", 512);
    invoice.start_parameter =
        node_str(node, "start_parameter", 128);
    invoice.currency = node_str(node, "currency", 16);
    invoice.total_amount = node_int(node, "total_amount");
    return invoice;
}

fn parse_successful_payment_node(node: json::Node?)
    -> SuccessfulPayment {
    var payment = SuccessfulPayment {};
    if !node { return payment; }
    payment.currency = node_str(node, "currency", 16);
    payment.total_amount = node_int(node, "total_amount");
    payment.invoice_payload =
        node_str(node, "invoice_payload", 512);
    payment.subscription_expiration_date =
        node_int(node, "subscription_expiration_date");
    payment.is_recurring = node_bool(node, "is_recurring");
    payment.is_first_recurring =
        node_bool(node, "is_first_recurring");
    payment.shipping_option_id =
        node_str(node, "shipping_option_id", 128);
    let order_info = json::member(node, "order_info");
    if order_info {
        payment.has_order_info = true;
        payment.order_info = parse_order_info_node(order_info);
    }
    payment.telegram_payment_charge_id =
        node_str(node, "telegram_payment_charge_id", 256);
    payment.provider_payment_charge_id =
        node_str(node, "provider_payment_charge_id", 256);
    return payment;
}

fn parse_refunded_payment_node(node: json::Node?)
    -> RefundedPayment {
    var payment = RefundedPayment {};
    if !node { return payment; }
    payment.currency = node_str(node, "currency", 16);
    payment.total_amount = node_int(node, "total_amount");
    payment.invoice_payload =
        node_str(node, "invoice_payload", 512);
    payment.telegram_payment_charge_id =
        node_str(node, "telegram_payment_charge_id", 256);
    payment.provider_payment_charge_id =
        node_str(node, "provider_payment_charge_id", 256);
    return payment;
}

fn parse_game_node(node: json::Node?) -> Game {
    var game = Game {};
    if !node { return game; }
    game.title = node_str(node, "title", 256);
    game.description = node_str(node, "description", 1024);
    let photo = json::member(node, "photo");
    if photo {
        var child = photo.first;
        while child && game.photo_count < 12 {
            game.photo[game.photo_count] =
                parse_photo_node(child);
            game.photo_count += 1;
            child .= child.next;
        }
    }
    game.text = node_str(node, "text", 4096);
    let animation = json::member(node, "animation");
    if animation {
        game.has_animation = true;
        game.animation = parse_animation_node(animation);
    }
    return game;
}

fn parse_game_high_score_node(node: json::Node?)
    -> GameHighScore {
    var score = GameHighScore {};
    if !node { return score; }
    score.position = node_int(node, "position");
    score.user = parse_user_node(json::member(node, "user"));
    score.score = node_int(node, "score");
    return score;
}

fn parse_story_node(node: json::Node?) -> Story {
    var story = Story {};
    if !node { return story; }
    story.chat = parse_chat_node(json::member(node, "chat"));
    story.id = node_int(node, "id");
    return story;
}

fn parse_forum_topic_node(node: json::Node?) -> ForumTopic {
    var topic = ForumTopic {};
    if !node { return topic; }
    topic.message_thread_id =
        node_int(node, "message_thread_id");
    topic.name = node_str(node, "name", 256);
    topic.icon_color = node_int(node, "icon_color");
    topic.icon_custom_emoji_id =
        node_str(node, "icon_custom_emoji_id", 64);
    topic.is_name_implicit = node_bool(node, "is_name_implicit");
    return topic;
}

fn parse_forum_topic_created_node(node: json::Node?)
    -> ForumTopicCreated {
    var created = ForumTopicCreated {};
    if !node { return created; }
    created.name = node_str(node, "name", 256);
    created.icon_color = node_int(node, "icon_color");
    created.icon_custom_emoji_id =
        node_str(node, "icon_custom_emoji_id", 64);
    created.is_name_implicit =
        node_bool(node, "is_name_implicit");
    return created;
}

fn parse_forum_topic_edited_node(node: json::Node?)
    -> ForumTopicEdited {
    var edited = ForumTopicEdited {};
    if !node { return edited; }
    edited.has_name = node_has(node, "name");
    edited.name = node_str(node, "name", 256);
    edited.has_icon_custom_emoji_id =
        node_has(node, "icon_custom_emoji_id");
    edited.icon_custom_emoji_id =
        node_str(node, "icon_custom_emoji_id", 64);
    return edited;
}

fn parse_transaction_partner_node(node: json::Node?)
    -> TransactionPartner {
    var partner = TransactionPartner {};
    if !node { return partner; }
    partner.type_name = node_str(node, "type", 32);
    let user = json::member(node, "user");
    if user {
        partner.has_user = true;
        partner.user = parse_user_node(user);
    }
    let chat = json::member(node, "chat");
    if chat {
        partner.has_chat = true;
        partner.chat = parse_chat_node(chat);
    }
    let withdrawal_state = json::member(node, "withdrawal_state");
    if withdrawal_state {
        partner.withdrawal_state_type =
            node_str(withdrawal_state, "type", 32);
    }
    partner.invoice_payload =
        node_str(node, "invoice_payload", 512);
    partner.subscription_period =
        node_int(node, "subscription_period");
    partner.paid_media_payload =
        node_str(node, "paid_media_payload", 512);
    partner.premium_subscription_duration =
        node_int(node, "premium_subscription_duration");
    let gift = json::member(node, "gift");
    if gift {
        partner.gift_name = node_str(gift, "name", 128);
    }
    return partner;
}

fn parse_star_transaction_node(node: json::Node?)
    -> StarTransaction {
    var transaction = StarTransaction {};
    if !node { return transaction; }
    transaction.id = node_str(node, "id", 256);
    transaction.amount = node_int(node, "amount");
    transaction.nanostar_amount =
        node_int(node, "nanostar_amount");
    transaction.date = node_int(node, "date");
    let source = json::member(node, "source");
    if source {
        transaction.has_source = true;
        transaction.source =
            parse_transaction_partner_node(source);
    }
    let receiver = json::member(node, "receiver");
    if receiver {
        transaction.has_receiver = true;
        transaction.receiver =
            parse_transaction_partner_node(receiver);
    }
    return transaction;
}

fn parse_invoice(text: u8[:]) -> Invoice, bool {
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root { return Invoice {}, false; }
    return parse_invoice_node(root), true;
}

fn parse_game(text: u8[:]) -> Game, bool {
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root { return Game {}, false; }
    return parse_game_node(root), true;
}

fn parse_story(text: u8[:]) -> Story, bool {
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root { return Story {}, false; }
    return parse_story_node(root), true;
}

fn parse_forum_topic(text: u8[:]) -> ForumTopic, bool {
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root {
        return ForumTopic {}, false;
    }
    return parse_forum_topic_node(root), true;
}

fn parse_star_transactions(text: u8[:])
    -> StarTransaction[>..], bool {
    var transactions: StarTransaction[>..] = [];
    var doc:          json::Node[>..]      = [];
    var decoded:      u8[>..]              = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root {
        return transactions, false;
    }
    let list = json::member(root, "transactions");
    if !list { return transactions, false; }
    var child = list.first;
    while child {
        transactions.push(parse_star_transaction_node(child));
        child .= child.next;
    }
    return transactions, true;
}

fn parse_game_high_scores(text: u8[:])
    -> GameHighScore[>..], bool {
    var scores:  GameHighScore[>..] = [];
    var doc:     json::Node[>..]    = [];
    var decoded: u8[>..]            = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root { return scores, false; }
    var child = root.first;
    while child {
        scores.push(parse_game_high_score_node(child));
        child .= child.next;
    }
    return scores, true;
}
