import json;
import std;

namespace goosegram;

fn parse_reaction_type_node(node: json::Node?) -> ReactionType {
    var reaction = ReactionType {};
    if !node { return reaction; }
    reaction.type_name = node_str(node, "type", 32);
    reaction.emoji = node_str(node, "emoji", 16);
    reaction.custom_emoji_id =
        node_str(node, "custom_emoji_id", 64);
    return reaction;
}

fn parse_reaction_list(node: json::Node?,
                       reactions: ReactionType[..8]&,
                       count: i64&) {
    count = 0;
    if !node { return; }
    var child = node.first;
    while child && count < 8 {
        reactions[count] = parse_reaction_type_node(child);
        count += 1;
        child .= child.next;
    }
}

fn parse_message_reaction_node(node: json::Node?)
    -> MessageReactionUpdated {
    var updated = MessageReactionUpdated {};
    if !node { return updated; }
    updated.chat = parse_chat_node(json::member(node, "chat"));
    updated.message_id = node_int(node, "message_id");
    let user = json::member(node, "user");
    if user {
        updated.has_user = true;
        updated.user = parse_user_node(user);
    }
    let actor_chat = json::member(node, "actor_chat");
    if actor_chat {
        updated.has_actor_chat = true;
        updated.actor_chat = parse_chat_node(actor_chat);
    }
    updated.date = node_int(node, "date");
    parse_reaction_list(json::member(node, "old_reaction"),
                        updated.old_reaction, updated.old_count);
    parse_reaction_list(json::member(node, "new_reaction"),
                        updated.new_reaction, updated.new_count);
    return updated;
}

fn parse_message_reaction_count_node(node: json::Node?)
    -> MessageReactionCountUpdated {
    var updated = MessageReactionCountUpdated {};
    if !node { return updated; }
    updated.chat = parse_chat_node(json::member(node, "chat"));
    updated.message_id = node_int(node, "message_id");
    updated.date = node_int(node, "date");
    let reactions = json::member(node, "reactions");
    if reactions {
        var child = reactions.first;
        while child && updated.reaction_count < 16 {
            var count = ReactionCount {};
            count.reaction = parse_reaction_type_node(
                json::member(child, "type"));
            count.total_count = node_int(child, "total_count");
            updated.reactions[updated.reaction_count] = count;
            updated.reaction_count += 1;
            child .= child.next;
        }
    }
    return updated;
}

fn parse_business_rights_node(node: json::Node?)
    -> BusinessBotRights {
    var rights = BusinessBotRights {};
    if !node { return rights; }
    rights.can_reply = node_bool(node, "can_reply");
    rights.can_read_messages =
        node_bool(node, "can_read_messages");
    rights.can_delete_sent_messages =
        node_bool(node, "can_delete_sent_messages");
    rights.can_delete_all_messages =
        node_bool(node, "can_delete_all_messages");
    rights.can_edit_name = node_bool(node, "can_edit_name");
    rights.can_edit_bio = node_bool(node, "can_edit_bio");
    rights.can_edit_profile_photo =
        node_bool(node, "can_edit_profile_photo");
    rights.can_edit_username =
        node_bool(node, "can_edit_username");
    rights.can_change_gift_settings =
        node_bool(node, "can_change_gift_settings");
    rights.can_view_gifts_and_stars =
        node_bool(node, "can_view_gifts_and_stars");
    rights.can_convert_gifts_to_stars =
        node_bool(node, "can_convert_gifts_to_stars");
    rights.can_transfer_and_upgrade_gifts =
        node_bool(node, "can_transfer_and_upgrade_gifts");
    rights.can_transfer_stars =
        node_bool(node, "can_transfer_stars");
    rights.can_manage_stories =
        node_bool(node, "can_manage_stories");
    return rights;
}

fn parse_business_connection_node(node: json::Node?)
    -> BusinessConnection {
    var connection = BusinessConnection {};
    if !node { return connection; }
    connection.id = node_str(node, "id", 128);
    connection.user = parse_user_node(json::member(node, "user"));
    connection.user_chat_id = node_int(node, "user_chat_id");
    connection.date = node_int(node, "date");
    let rights = json::member(node, "rights");
    if rights {
        connection.has_rights = true;
        connection.rights = parse_business_rights_node(rights);
    }
    connection.is_enabled = node_bool(node, "is_enabled");
    return connection;
}

fn parse_business_deleted_node(node: json::Node?)
    -> BusinessMessagesDeleted {
    var deleted = BusinessMessagesDeleted {};
    if !node { return deleted; }
    deleted.business_connection_id =
        node_str(node, "business_connection_id", 128);
    deleted.chat = parse_chat_node(json::member(node, "chat"));
    let message_ids = json::member(node, "message_ids");
    if message_ids {
        var child = message_ids.first;
        while child && deleted.message_count < 64 {
            let value, found = json::as_i64(child);
            if found {
                deleted.message_ids[deleted.message_count] = value;
                deleted.message_count += 1;
            }
            child .= child.next;
        }
    }
    return deleted;
}

fn parse_boost_source_node(node: json::Node?) -> ChatBoostSource {
    var source = ChatBoostSource {};
    if !node { return source; }
    source.source = node_str(node, "source", 32);
    let user = json::member(node, "user");
    if user {
        source.has_user = true;
        source.user = parse_user_node(user);
    }
    source.giveaway_message_id =
        node_int(node, "giveaway_message_id");
    source.prize_star_count = node_int(node, "prize_star_count");
    source.is_unclaimed = node_bool(node, "is_unclaimed");
    return source;
}

fn parse_chat_boost_node(node: json::Node?) -> ChatBoost {
    var boost = ChatBoost {};
    if !node { return boost; }
    boost.boost_id = node_str(node, "boost_id", 128);
    boost.add_date = node_int(node, "add_date");
    boost.expiration_date = node_int(node, "expiration_date");
    boost.source =
        parse_boost_source_node(json::member(node, "source"));
    return boost;
}

fn parse_chat_boost_updated_node(node: json::Node?)
    -> ChatBoostUpdated {
    var updated = ChatBoostUpdated {};
    if !node { return updated; }
    updated.chat = parse_chat_node(json::member(node, "chat"));
    updated.boost =
        parse_chat_boost_node(json::member(node, "boost"));
    return updated;
}

fn parse_chat_boost_removed_node(node: json::Node?)
    -> ChatBoostRemoved {
    var removed = ChatBoostRemoved {};
    if !node { return removed; }
    removed.chat = parse_chat_node(json::member(node, "chat"));
    removed.boost_id = node_str(node, "boost_id", 128);
    removed.remove_date = node_int(node, "remove_date");
    removed.source =
        parse_boost_source_node(json::member(node, "source"));
    return removed;
}

fn parse_paid_media_purchased_node(node: json::Node?)
    -> PaidMediaPurchased {
    var purchased = PaidMediaPurchased {};
    if !node { return purchased; }
    purchased.from = parse_user_node(json::member(node, "from"));
    purchased.paid_media_payload =
        node_str(node, "paid_media_payload", 512);
    return purchased;
}

fn parse_shipping_address_node(node: json::Node?)
    -> ShippingAddress {
    var address = ShippingAddress {};
    if !node { return address; }
    address.country_code = node_str(node, "country_code", 8);
    address.state = node_str(node, "state", 128);
    address.city = node_str(node, "city", 128);
    address.street_line1 = node_str(node, "street_line1", 256);
    address.street_line2 = node_str(node, "street_line2", 256);
    address.post_code = node_str(node, "post_code", 32);
    return address;
}

fn parse_order_info_node(node: json::Node?) -> OrderInfo {
    var info = OrderInfo {};
    if !node { return info; }
    info.name = node_str(node, "name", 256);
    info.phone_number = node_str(node, "phone_number", 32);
    info.email = node_str(node, "email", 256);
    let address = json::member(node, "shipping_address");
    if address {
        info.has_shipping_address = true;
        info.shipping_address =
            parse_shipping_address_node(address);
    }
    return info;
}

fn parse_shipping_query_node(node: json::Node?) -> ShippingQuery {
    var query = ShippingQuery {};
    if !node { return query; }
    query.id = node_str(node, "id", 128);
    query.from = parse_user_node(json::member(node, "from"));
    query.invoice_payload = node_str(node, "invoice_payload", 512);
    query.shipping_address = parse_shipping_address_node(
        json::member(node, "shipping_address"));
    return query;
}

fn parse_pre_checkout_query_node(node: json::Node?)
    -> PreCheckoutQuery {
    var query = PreCheckoutQuery {};
    if !node { return query; }
    query.id = node_str(node, "id", 128);
    query.from = parse_user_node(json::member(node, "from"));
    query.currency = node_str(node, "currency", 16);
    query.total_amount = node_int(node, "total_amount");
    query.invoice_payload = node_str(node, "invoice_payload", 512);
    query.shipping_option_id =
        node_str(node, "shipping_option_id", 128);
    let order_info = json::member(node, "order_info");
    if order_info {
        query.has_order_info = true;
        query.order_info = parse_order_info_node(order_info);
    }
    return query;
}

fn parse_callback_node(node: json::Node?) -> CallbackQuery {
    var query = CallbackQuery {};
    if !node { return query; }
    query.id = node_str(node, "id", 128);
    query.from = parse_user_node(json::member(node, "from"));
    let message = json::member(node, "message");
    if message {
        query.has_message = true;
        query.message = parse_message_node(message);
    }
    query.inline_message_id = node_str(node, "inline_message_id", 128);
    query.chat_instance = node_str(node, "chat_instance", 128);
    query.data = node_str(node, "data", 256);
    query.game_short_name = node_str(node, "game_short_name", 64);
    return query;
}

fn parse_chat_member_updated_node(node: json::Node?)
    -> ChatMemberUpdated {
    var updated = ChatMemberUpdated {};
    if !node { return updated; }
    updated.chat = parse_chat_node(json::member(node, "chat"));
    updated.from = parse_user_node(json::member(node, "from"));
    updated.date = node_int(node, "date");
    let old_member = json::member(node, "old_chat_member");
    if old_member {
        updated.old_status = node_str(old_member, "status", 32);
    }
    let new_member = json::member(node, "new_chat_member");
    if new_member {
        updated.new_status = node_str(new_member, "status", 32);
        updated.user =
            parse_user_node(json::member(new_member, "user"));
    }
    let invite = json::member(node, "invite_link");
    if invite {
        updated.invite_link = node_str(invite, "invite_link", 256);
    }
    updated.via_join_request = node_bool(node, "via_join_request");
    updated.via_chat_folder_invite_link =
        node_bool(node, "via_chat_folder_invite_link");
    return updated;
}

fn parse_update_node(node: json::Node?) -> Update {
    var update = Update {};
    if !node { return update; }
    update.update_id = node_int(node, "update_id");
    let message = json::member(node, "message");
    if message {
        update.kind = UpdateKind.Message;
        update.has_message = true;
        update.message = parse_message_node(message);
        return update;
    }
    let edited = json::member(node, "edited_message");
    if edited {
        update.kind = UpdateKind.EditedMessage;
        update.has_edited_message = true;
        update.edited_message = parse_message_node(edited);
        return update;
    }
    let channel_post = json::member(node, "channel_post");
    if channel_post {
        update.kind = UpdateKind.ChannelPost;
        update.has_channel_post = true;
        update.channel_post = parse_message_node(channel_post);
        return update;
    }
    let edited_channel = json::member(node, "edited_channel_post");
    if edited_channel {
        update.kind = UpdateKind.EditedChannelPost;
        update.has_edited_channel_post = true;
        update.edited_channel_post =
            parse_message_node(edited_channel);
        return update;
    }
    let business_connection =
        json::member(node, "business_connection");
    if business_connection {
        update.kind = UpdateKind.BusinessConnection;
        update.has_business_connection = true;
        update.business_connection =
            parse_business_connection_node(business_connection);
        return update;
    }
    let business = json::member(node, "business_message");
    if business {
        update.kind = UpdateKind.BusinessMessage;
        update.has_business_message = true;
        update.business_message = parse_message_node(business);
        update.has_message = true;
        update.message = update.business_message;
        return update;
    }
    let edited_business = json::member(node, "edited_business_message");
    if edited_business {
        update.kind = UpdateKind.EditedBusinessMessage;
        update.has_edited_business_message = true;
        update.edited_business_message =
            parse_message_node(edited_business);
        update.has_edited_message = true;
        update.edited_message = update.edited_business_message;
        return update;
    }
    let deleted_business =
        json::member(node, "deleted_business_messages");
    if deleted_business {
        update.kind = UpdateKind.DeletedBusinessMessages;
        update.has_deleted_business_messages = true;
        update.deleted_business_messages =
            parse_business_deleted_node(deleted_business);
        return update;
    }
    let callback = json::member(node, "callback_query");
    if callback {
        update.kind = UpdateKind.CallbackQuery;
        update.has_callback_query = true;
        update.callback_query = parse_callback_node(callback);
        return update;
    }
    let inline = json::member(node, "inline_query");
    if inline {
        update.kind = UpdateKind.InlineQuery;
        update.has_inline_query = true;
        update.inline_query.id = node_str(inline, "id", 128);
        update.inline_query.from =
            parse_user_node(json::member(inline, "from"));
        update.inline_query.query = node_str(inline, "query", 512);
        update.inline_query.offset = node_str(inline, "offset", 128);
        update.inline_query.chat_type =
            node_str(inline, "chat_type", 32);
        return update;
    }
    let chosen = json::member(node, "chosen_inline_result");
    if chosen {
        update.kind = UpdateKind.ChosenInlineResult;
        update.has_chosen_inline_result = true;
        update.chosen_inline_result.result_id =
            node_str(chosen, "result_id", 128);
        update.chosen_inline_result.from =
            parse_user_node(json::member(chosen, "from"));
        update.chosen_inline_result.query =
            node_str(chosen, "query", 512);
        update.chosen_inline_result.inline_message_id =
            node_str(chosen, "inline_message_id", 128);
        return update;
    }
    let my_member = json::member(node, "my_chat_member");
    if my_member {
        update.kind = UpdateKind.MyChatMember;
        update.has_my_chat_member = true;
        update.my_chat_member =
            parse_chat_member_updated_node(my_member);
        return update;
    }
    let member = json::member(node, "chat_member");
    if member {
        update.kind = UpdateKind.ChatMember;
        update.has_chat_member = true;
        update.chat_member = parse_chat_member_updated_node(member);
        return update;
    }
    let join_request = json::member(node, "chat_join_request");
    if join_request {
        update.kind = UpdateKind.ChatJoinRequest;
        update.has_chat_join_request = true;
        update.chat_join_request.chat =
            parse_chat_node(json::member(join_request, "chat"));
        update.chat_join_request.from =
            parse_user_node(json::member(join_request, "from"));
        update.chat_join_request.user_chat_id =
            node_int(join_request, "user_chat_id");
        update.chat_join_request.date =
            node_int(join_request, "date");
        update.chat_join_request.bio =
            node_str(join_request, "bio", 512);
        let invite = json::member(join_request, "invite_link");
        if invite {
            update.chat_join_request.invite_link =
                node_str(invite, "invite_link", 256);
        }
        return update;
    }
    let poll = json::member(node, "poll");
    if poll {
        update.kind = UpdateKind.Poll;
        update.has_poll = true;
        update.poll = parse_poll_node(poll);
        return update;
    }
    let poll_answer = json::member(node, "poll_answer");
    if poll_answer {
        update.kind = UpdateKind.PollAnswer;
        update.has_poll_answer = true;
        update.poll_answer.poll_id =
            node_str(poll_answer, "poll_id", 128);
        let user = json::member(poll_answer, "user");
        if user {
            update.poll_answer.has_user = true;
            update.poll_answer.user = parse_user_node(user);
        }
        let voter_chat = json::member(poll_answer, "voter_chat");
        if voter_chat {
            update.poll_answer.has_voter_chat = true;
            update.poll_answer.voter_chat =
                parse_chat_node(voter_chat);
        }
        let option_ids = json::member(poll_answer, "option_ids");
        if option_ids {
            var child = option_ids.first;
            while child && update.poll_answer.option_count < 12 {
                let value, found = json::as_i64(child);
                if found {
                    update.poll_answer.option_ids[
                        update.poll_answer.option_count] = value;
                    update.poll_answer.option_count += 1;
                }
                child .= child.next;
            }
        }
        return update;
    }
    let shipping_query = json::member(node, "shipping_query");
    if shipping_query {
        update.kind = UpdateKind.ShippingQuery;
        update.has_shipping_query = true;
        update.shipping_query =
            parse_shipping_query_node(shipping_query);
        return update;
    }
    let pre_checkout = json::member(node, "pre_checkout_query");
    if pre_checkout {
        update.kind = UpdateKind.PreCheckoutQuery;
        update.has_pre_checkout_query = true;
        update.pre_checkout_query =
            parse_pre_checkout_query_node(pre_checkout);
        return update;
    }
    let purchased = json::member(node, "purchased_paid_media");
    if purchased {
        update.kind = UpdateKind.PurchasedPaidMedia;
        update.has_purchased_paid_media = true;
        update.purchased_paid_media =
            parse_paid_media_purchased_node(purchased);
        return update;
    }
    let message_reaction = json::member(node, "message_reaction");
    if message_reaction {
        update.kind = UpdateKind.MessageReaction;
        update.has_message_reaction = true;
        update.message_reaction =
            parse_message_reaction_node(message_reaction);
        return update;
    }
    let reaction_count =
        json::member(node, "message_reaction_count");
    if reaction_count {
        update.kind = UpdateKind.MessageReactionCount;
        update.has_message_reaction_count = true;
        update.message_reaction_count =
            parse_message_reaction_count_node(reaction_count);
        return update;
    }
    let chat_boost = json::member(node, "chat_boost");
    if chat_boost {
        update.kind = UpdateKind.ChatBoost;
        update.has_chat_boost = true;
        update.chat_boost =
            parse_chat_boost_updated_node(chat_boost);
        return update;
    }
    let removed_boost = json::member(node, "removed_chat_boost");
    if removed_boost {
        update.kind = UpdateKind.RemovedChatBoost;
        update.has_removed_chat_boost = true;
        update.removed_chat_boost =
            parse_chat_boost_removed_node(removed_boost);
        return update;
    }
    return update;
}
