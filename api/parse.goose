import json;
import std;

namespace goosegram;

fn node_str(node: json::Node?, key: u8[:], max_len: i64) -> u8[>..] {
    let value, found = json::as_string(json::member(node, key));
    if !found { return []; }
    return trunc_str(value, max_len);
}

fn node_int(node: json::Node?, key: u8[:]) -> i64 {
    let value, found = json::as_i64(json::member(node, key));
    if !found {
        let number, number_found =
            json::as_f64(json::member(node, key));
        if number_found { return number as! i64; }
        return 0;
    }
    return value;
}

fn node_bool(node: json::Node?, key: u8[:]) -> bool {
    let value, found = json::as_bool(json::member(node, key));
    return found && value;
}

fn node_float(node: json::Node?, key: u8[:]) -> f64 {
    let value, found = json::as_f64(json::member(node, key));
    if !found { return 0.0; }
    return value;
}

fn node_has(node: json::Node?, key: u8[:]) -> bool {
    let member = json::member(node, key);
    return member != null;
}

fn parse_user_node(node: json::Node?) -> User {
    var user = User {};
    if !node { return user; }
    user.id = node_int(node, "id");
    user.is_bot = node_bool(node, "is_bot");
    user.first_name = node_str(node, "first_name", 128);
    user.last_name = node_str(node, "last_name", 128);
    user.username = node_str(node, "username", 64);
    user.language_code = node_str(node, "language_code", 16);
    user.is_premium = node_bool(node, "is_premium");
    user.added_to_attachment_menu =
        node_bool(node, "added_to_attachment_menu");
    user.can_join_groups = node_bool(node, "can_join_groups");
    user.can_read_all_group_messages =
        node_bool(node, "can_read_all_group_messages");
    user.supports_inline_queries =
        node_bool(node, "supports_inline_queries");
    user.can_connect_to_business =
        node_bool(node, "can_connect_to_business");
    user.has_main_web_app = node_bool(node, "has_main_web_app");
    return user;
}

fn parse_permissions_node(node: json::Node?) -> ChatPermissions {
    var permissions = ChatPermissions {};
    if !node { return permissions; }
    permissions.can_send_messages =
        node_bool(node, "can_send_messages");
    permissions.can_send_audios = node_bool(node, "can_send_audios");
    permissions.can_send_documents =
        node_bool(node, "can_send_documents");
    permissions.can_send_photos = node_bool(node, "can_send_photos");
    permissions.can_send_videos = node_bool(node, "can_send_videos");
    permissions.can_send_video_notes =
        node_bool(node, "can_send_video_notes");
    permissions.can_send_voice_notes =
        node_bool(node, "can_send_voice_notes");
    permissions.can_send_polls = node_bool(node, "can_send_polls");
    permissions.can_send_other_messages =
        node_bool(node, "can_send_other_messages");
    permissions.can_add_web_page_previews =
        node_bool(node, "can_add_web_page_previews");
    permissions.can_change_info = node_bool(node, "can_change_info");
    permissions.can_invite_users =
        node_bool(node, "can_invite_users");
    permissions.can_pin_messages =
        node_bool(node, "can_pin_messages");
    permissions.can_manage_topics =
        node_bool(node, "can_manage_topics");
    return permissions;
}

fn parse_chat_node(node: json::Node?) -> Chat {
    var chat = Chat {};
    if !node { return chat; }
    chat.id = node_int(node, "id");
    chat.type_name = node_str(node, "type", 32);
    chat.kind = chat_kind_from_name(chat.type_name);
    chat.title = node_str(node, "title", 256);
    chat.username = node_str(node, "username", 64);
    chat.first_name = node_str(node, "first_name", 128);
    chat.last_name = node_str(node, "last_name", 128);
    chat.is_forum = node_bool(node, "is_forum");
    let photo = json::member(node, "photo");
    if photo {
        chat.has_photo = true;
        chat.photo.small_file_id = node_str(photo, "small_file_id", 256);
        chat.photo.small_file_unique_id =
            node_str(photo, "small_file_unique_id", 128);
        chat.photo.big_file_id = node_str(photo, "big_file_id", 256);
        chat.photo.big_file_unique_id =
            node_str(photo, "big_file_unique_id", 128);
    }
    chat.description = node_str(node, "description", 512);
    chat.invite_link = node_str(node, "invite_link", 256);
    let pinned = json::member(node, "pinned_message");
    if pinned {
        chat.pinned_message_id = node_int(pinned, "message_id");
    }
    let permissions = json::member(node, "permissions");
    if permissions {
        chat.has_permissions = true;
        chat.permissions = parse_permissions_node(permissions);
    }
    chat.slow_mode_delay = node_int(node, "slow_mode_delay");
    chat.message_auto_delete_time =
        node_int(node, "message_auto_delete_time");
    chat.has_protected_content =
        node_bool(node, "has_protected_content");
    chat.sticker_set_name = node_str(node, "sticker_set_name", 128);
    chat.can_set_sticker_set =
        node_bool(node, "can_set_sticker_set");
    chat.linked_chat_id = node_int(node, "linked_chat_id");
    return chat;
}

fn parse_photo_node(node: json::Node?) -> PhotoSize {
    var photo = PhotoSize {};
    if !node { return photo; }
    photo.file_id = node_str(node, "file_id", 256);
    photo.file_unique_id = node_str(node, "file_unique_id", 128);
    photo.width = node_int(node, "width");
    photo.height = node_int(node, "height");
    photo.file_size = node_int(node, "file_size");
    return photo;
}

fn parse_thumbnail_node(node: json::Node?,
                        photo: PhotoSize&) -> bool {
    let thumbnail = json::member(node, "thumbnail");
    if !thumbnail { return false; }
    photo = parse_photo_node(thumbnail);
    return true;
}

fn parse_audio_node(node: json::Node?) -> Audio {
    var audio = Audio {};
    if !node { return audio; }
    audio.file_id = node_str(node, "file_id", 256);
    audio.file_unique_id = node_str(node, "file_unique_id", 128);
    audio.duration = node_int(node, "duration");
    audio.performer = node_str(node, "performer", 256);
    audio.title = node_str(node, "title", 256);
    audio.file_name = node_str(node, "file_name", 256);
    audio.mime_type = node_str(node, "mime_type", 128);
    audio.file_size = node_int(node, "file_size");
    audio.has_thumbnail = parse_thumbnail_node(node, audio.thumbnail);
    return audio;
}

fn parse_document_node(node: json::Node?) -> Document {
    var document = Document {};
    if !node { return document; }
    document.file_id = node_str(node, "file_id", 256);
    document.file_unique_id = node_str(node, "file_unique_id", 128);
    document.file_name = node_str(node, "file_name", 256);
    document.mime_type = node_str(node, "mime_type", 128);
    document.file_size = node_int(node, "file_size");
    document.has_thumbnail =
        parse_thumbnail_node(node, document.thumbnail);
    return document;
}

fn parse_video_node(node: json::Node?) -> Video {
    var video = Video {};
    if !node { return video; }
    video.file_id = node_str(node, "file_id", 256);
    video.file_unique_id = node_str(node, "file_unique_id", 128);
    video.width = node_int(node, "width");
    video.height = node_int(node, "height");
    video.duration = node_int(node, "duration");
    video.file_name = node_str(node, "file_name", 256);
    video.mime_type = node_str(node, "mime_type", 128);
    video.file_size = node_int(node, "file_size");
    video.has_thumbnail = parse_thumbnail_node(node, video.thumbnail);
    return video;
}

fn parse_animation_node(node: json::Node?) -> Animation {
    var animation = Animation {};
    if !node { return animation; }
    animation.file_id = node_str(node, "file_id", 256);
    animation.file_unique_id = node_str(node, "file_unique_id", 128);
    animation.width = node_int(node, "width");
    animation.height = node_int(node, "height");
    animation.duration = node_int(node, "duration");
    animation.file_name = node_str(node, "file_name", 256);
    animation.mime_type = node_str(node, "mime_type", 128);
    animation.file_size = node_int(node, "file_size");
    animation.has_thumbnail =
        parse_thumbnail_node(node, animation.thumbnail);
    return animation;
}

fn parse_voice_node(node: json::Node?) -> Voice {
    var voice = Voice {};
    if !node { return voice; }
    voice.file_id = node_str(node, "file_id", 256);
    voice.file_unique_id = node_str(node, "file_unique_id", 128);
    voice.duration = node_int(node, "duration");
    voice.mime_type = node_str(node, "mime_type", 128);
    voice.file_size = node_int(node, "file_size");
    return voice;
}

fn parse_video_note_node(node: json::Node?) -> VideoNote {
    var note = VideoNote {};
    if !node { return note; }
    note.file_id = node_str(node, "file_id", 256);
    note.file_unique_id = node_str(node, "file_unique_id", 128);
    note.length = node_int(node, "length");
    note.duration = node_int(node, "duration");
    note.file_size = node_int(node, "file_size");
    note.has_thumbnail = parse_thumbnail_node(node, note.thumbnail);
    return note;
}

fn parse_sticker_node(node: json::Node?) -> Sticker {
    var sticker = Sticker {};
    if !node { return sticker; }
    sticker.file_id = node_str(node, "file_id", 256);
    sticker.file_unique_id = node_str(node, "file_unique_id", 128);
    sticker.type_name = node_str(node, "type", 32);
    sticker.width = node_int(node, "width");
    sticker.height = node_int(node, "height");
    sticker.is_animated = node_bool(node, "is_animated");
    sticker.is_video = node_bool(node, "is_video");
    sticker.emoji = node_str(node, "emoji", 16);
    sticker.set_name = node_str(node, "set_name", 128);
    sticker.file_size = node_int(node, "file_size");
    sticker.has_thumbnail =
        parse_thumbnail_node(node, sticker.thumbnail);
    return sticker;
}

fn parse_entity_node(node: json::Node?) -> MessageEntity {
    var entity = MessageEntity {};
    if !node { return entity; }
    entity.type_name = node_str(node, "type", 32);
    entity.offset = node_int(node, "offset");
    entity.length = node_int(node, "length");
    entity.url = node_str(node, "url", 512);
    let user = json::member(node, "user");
    if user {
        entity.has_user = true;
        entity.user = parse_user_node(user);
    }
    entity.language = node_str(node, "language", 32);
    entity.custom_emoji_id = node_str(node, "custom_emoji_id", 64);
    return entity;
}

fn parse_poll_node(node: json::Node?) -> Poll {
    var poll = Poll {};
    if !node { return poll; }
    poll.id = node_str(node, "id", 128);
    poll.question = node_str(node, "question", 512);
    let options = json::member(node, "options");
    if options {
        var child = options.first;
        while child && poll.option_count < 12 {
            var option = PollOption {};
            option.text = node_str(child, "text", 256);
            option.voter_count = node_int(child, "voter_count");
            poll.options[poll.option_count] = option;
            poll.option_count += 1;
            child .= child.next;
        }
    }
    poll.total_voter_count = node_int(node, "total_voter_count");
    poll.is_closed = node_bool(node, "is_closed");
    poll.is_anonymous = node_bool(node, "is_anonymous");
    poll.type_name = node_str(node, "type", 32);
    poll.allows_multiple_answers =
        node_bool(node, "allows_multiple_answers");
    if node_has(node, "correct_option_id") {
        poll.correct_option_id = node_int(node, "correct_option_id");
    }
    poll.explanation = node_str(node, "explanation", 512);
    poll.open_period = node_int(node, "open_period");
    poll.close_date = node_int(node, "close_date");
    return poll;
}

fn reply_from_message(message: Message&) -> ReplyMessage {
    var reply = ReplyMessage {};
    reply.message_id = message.message_id;
    reply.message_thread_id = message.message_thread_id;
    reply.is_topic_message = message.is_topic_message;
    reply.date = message.date;
    reply.edit_date = message.edit_date;
    reply.chat = message.chat;
    reply.from = message.from;
    reply.has_from = message.has_from;
    reply.sender_chat = message.sender_chat;
    reply.has_sender_chat = message.has_sender_chat;
    reply.sender_business_bot = message.sender_business_bot;
    reply.has_sender_business_bot =
        message.has_sender_business_bot;
    reply.business_connection_id = message.business_connection_id;
    reply.author_signature = message.author_signature;
    reply.forward_origin_type = message.forward_origin_type;
    reply.forward_date = message.forward_date;
    reply.is_automatic_forward = message.is_automatic_forward;
    reply.is_from_offline = message.is_from_offline;
    reply.reply_to_message_id = message.reply_to_message_id;
    reply.has_reply_to = message.has_reply_to;
    reply.via_bot = message.via_bot;
    reply.has_via_bot = message.has_via_bot;
    reply.media_group_id = message.media_group_id;
    reply.text = message.text;
    reply.caption = message.caption;
    reply.photo_count = message.photo_count;
    if message.photo_count > 0 {
        let largest, found = photo_largest(
            message.photo[..message.photo_count]);
        if found { reply.photo = largest; }
    }
    reply.audio = message.audio;
    reply.has_audio = message.has_audio;
    reply.document = message.document;
    reply.has_document = message.has_document;
    reply.video = message.video;
    reply.has_video = message.has_video;
    reply.animation = message.animation;
    reply.has_animation = message.has_animation;
    reply.voice = message.voice;
    reply.has_voice = message.has_voice;
    reply.video_note = message.video_note;
    reply.has_video_note = message.has_video_note;
    reply.sticker = message.sticker;
    reply.has_sticker = message.has_sticker;
    reply.contact = message.contact;
    reply.has_contact = message.has_contact;
    reply.location = message.location;
    reply.has_location = message.has_location;
    reply.venue = message.venue;
    reply.has_venue = message.has_venue;
    reply.poll = message.poll;
    reply.has_poll = message.has_poll;
    reply.dice = message.dice;
    reply.has_dice = message.has_dice;
    reply.has_invoice = message.has_invoice;
    reply.has_game = message.has_game;
    reply.has_successful_payment = message.has_successful_payment;
    reply.has_inline_keyboard = message.has_inline_keyboard;
    return reply;
}

recursive fn parse_message_node_depth(node: json::Node?, depth: i64)
    -> Message {
    var message = Message {};
    if !node { return message; }
    message.message_id = node_int(node, "message_id");
    message.message_thread_id = node_int(node, "message_thread_id");
    message.is_topic_message = node_bool(node, "is_topic_message");
    message.date = node_int(node, "date");
    message.edit_date = node_int(node, "edit_date");
    message.chat = parse_chat_node(json::member(node, "chat"));
    let from = json::member(node, "from");
    if from {
        message.has_from = true;
        message.from = parse_user_node(from);
    }
    let sender_chat = json::member(node, "sender_chat");
    if sender_chat {
        message.has_sender_chat = true;
        message.sender_chat = parse_chat_node(sender_chat);
    }
    message.author_signature =
        node_str(node, "author_signature", 128);
    let forward_origin = json::member(node, "forward_origin");
    if forward_origin {
        message.forward_origin_type =
            node_str(forward_origin, "type", 32);
        message.forward_date = node_int(forward_origin, "date");
    }
    message.is_automatic_forward =
        node_bool(node, "is_automatic_forward");
    message.business_connection_id =
        node_str(node, "business_connection_id", 128);
    let sender_business_bot =
        json::member(node, "sender_business_bot");
    if sender_business_bot {
        message.has_sender_business_bot = true;
        message.sender_business_bot =
            parse_user_node(sender_business_bot);
    }
    message.is_from_offline = node_bool(node, "is_from_offline");
    let reply = json::member(node, "reply_to_message");
    if reply {
        message.has_reply_to = true;
        message.reply_to_message_id = node_int(reply, "message_id");
        if depth >= MAX_REPLY_DEPTH {
            message.reply_truncated = true;
        } else {
            let reply_message =
                parse_message_node_depth(reply, depth + 1);
            message.reply_chain[0] =
                reply_from_message(reply_message);
            message.reply_count = 1;
            var nested_count = reply_message.reply_count;
            if nested_count > MAX_REPLY_DEPTH - 1 {
                nested_count = MAX_REPLY_DEPTH - 1;
            }
            for i in nested_count {
                message.reply_chain[i + 1] =
                    reply_message.reply_chain[i];
                message.reply_count += 1;
            }
            message.reply_truncated =
                reply_message.reply_truncated ||
                reply_message.reply_count > nested_count;
        }
    }
    let via_bot = json::member(node, "via_bot");
    if via_bot {
        message.has_via_bot = true;
        message.via_bot = parse_user_node(via_bot);
    }
    message.media_group_id = node_str(node, "media_group_id", 64);
    message.text = node_str(node, "text", 4096);
    let entities = json::member(node, "entities");
    if entities {
        var child = entities.first;
        while child && message.entity_count < 32 {
            message.entities[message.entity_count] =
                parse_entity_node(child);
            message.entity_count += 1;
            child .= child.next;
        }
    }
    message.caption = node_str(node, "caption", 1024);
    let caption_entities = json::member(node, "caption_entities");
    if caption_entities {
        var child = caption_entities.first;
        while child && message.caption_entity_count < 32 {
            message.caption_entities[message.caption_entity_count] =
                parse_entity_node(child);
            message.caption_entity_count += 1;
            child .= child.next;
        }
    }
    let photo = json::member(node, "photo");
    if photo {
        var child = photo.first;
        while child && message.photo_count < 12 {
            message.photo[message.photo_count] =
                parse_photo_node(child);
            message.photo_count += 1;
            child .= child.next;
        }
    }
    let audio = json::member(node, "audio");
    if audio {
        message.has_audio = true;
        message.audio = parse_audio_node(audio);
    }
    let document = json::member(node, "document");
    if document {
        message.has_document = true;
        message.document = parse_document_node(document);
    }
    let video = json::member(node, "video");
    if video {
        message.has_video = true;
        message.video = parse_video_node(video);
    }
    let animation = json::member(node, "animation");
    if animation {
        message.has_animation = true;
        message.animation = parse_animation_node(animation);
    }
    let voice = json::member(node, "voice");
    if voice {
        message.has_voice = true;
        message.voice = parse_voice_node(voice);
    }
    let video_note = json::member(node, "video_note");
    if video_note {
        message.has_video_note = true;
        message.video_note = parse_video_note_node(video_note);
    }
    let sticker = json::member(node, "sticker");
    if sticker {
        message.has_sticker = true;
        message.sticker = parse_sticker_node(sticker);
    }
    let contact = json::member(node, "contact");
    if contact {
        message.has_contact = true;
        message.contact.phone_number =
            node_str(contact, "phone_number", 32);
        message.contact.first_name =
            node_str(contact, "first_name", 128);
        message.contact.last_name =
            node_str(contact, "last_name", 128);
        message.contact.user_id = node_int(contact, "user_id");
        message.contact.vcard = node_str(contact, "vcard", 1024);
    }
    let location = json::member(node, "location");
    if location {
        message.has_location = true;
        message.location.latitude = node_float(location, "latitude");
        message.location.longitude = node_float(location, "longitude");
        message.location.horizontal_accuracy =
            node_float(location, "horizontal_accuracy");
        message.location.live_period =
            node_int(location, "live_period");
        message.location.heading = node_int(location, "heading");
        message.location.proximity_alert_radius =
            node_int(location, "proximity_alert_radius");
    }
    let venue = json::member(node, "venue");
    if venue {
        message.has_venue = true;
        let venue_location = json::member(venue, "location");
        if venue_location {
            message.venue.location.latitude =
                node_float(venue_location, "latitude");
            message.venue.location.longitude =
                node_float(venue_location, "longitude");
        }
        message.venue.title = node_str(venue, "title", 256);
        message.venue.address = node_str(venue, "address", 512);
        message.venue.foursquare_id =
            node_str(venue, "foursquare_id", 64);
        message.venue.foursquare_type =
            node_str(venue, "foursquare_type", 64);
        message.venue.google_place_id =
            node_str(venue, "google_place_id", 128);
        message.venue.google_place_type =
            node_str(venue, "google_place_type", 64);
    }
    let poll = json::member(node, "poll");
    if poll {
        message.has_poll = true;
        message.poll = parse_poll_node(poll);
    }
    let dice = json::member(node, "dice");
    if dice {
        message.has_dice = true;
        message.dice.emoji = node_str(dice, "emoji", 16);
        message.dice.value = node_int(dice, "value");
    }
    let invoice = json::member(node, "invoice");
    if invoice {
        message.has_invoice = true;
        message.invoice = parse_invoice_node(invoice);
    }
    let successful_payment =
        json::member(node, "successful_payment");
    if successful_payment {
        message.has_successful_payment = true;
        message.successful_payment =
            parse_successful_payment_node(successful_payment);
    }
    let refunded_payment = json::member(node, "refunded_payment");
    if refunded_payment {
        message.has_refunded_payment = true;
        message.refunded_payment =
            parse_refunded_payment_node(refunded_payment);
    }
    let game = json::member(node, "game");
    if game {
        message.has_game = true;
        message.game = parse_game_node(game);
    }
    let forum_topic_created =
        json::member(node, "forum_topic_created");
    if forum_topic_created {
        message.has_forum_topic_created = true;
        message.forum_topic_created =
            parse_forum_topic_created_node(forum_topic_created);
    }
    let forum_topic_edited =
        json::member(node, "forum_topic_edited");
    if forum_topic_edited {
        message.has_forum_topic_edited = true;
        message.forum_topic_edited =
            parse_forum_topic_edited_node(forum_topic_edited);
    }
    message.forum_topic_closed =
        node_has(node, "forum_topic_closed");
    message.forum_topic_reopened =
        node_has(node, "forum_topic_reopened");
    message.general_forum_topic_hidden =
        node_has(node, "general_forum_topic_hidden");
    message.general_forum_topic_unhidden =
        node_has(node, "general_forum_topic_unhidden");
    let new_members = json::member(node, "new_chat_members");
    if new_members {
        var child = new_members.first;
        while child && message.new_chat_member_count < 16 {
            message.new_chat_member_ids[message.new_chat_member_count] =
                node_int(child, "id");
            message.new_chat_member_count += 1;
            child .= child.next;
        }
    }
    let left_member = json::member(node, "left_chat_member");
    if left_member {
        message.left_chat_member_id = node_int(left_member, "id");
    }
    message.new_chat_title = node_str(node, "new_chat_title", 256);
    message.has_new_chat_photo = node_has(node, "new_chat_photo");
    message.delete_chat_photo = node_bool(node, "delete_chat_photo");
    message.group_chat_created =
        node_bool(node, "group_chat_created");
    message.supergroup_chat_created =
        node_bool(node, "supergroup_chat_created");
    message.channel_chat_created =
        node_bool(node, "channel_chat_created");
    let pinned = json::member(node, "pinned_message");
    if pinned {
        message.pinned_message_id = node_int(pinned, "message_id");
    }
    message.has_inline_keyboard = node_has(node, "reply_markup");
    return message;
}

fn parse_message_node(node: json::Node?) -> Message {
    return parse_message_node_depth(node, 0);
}

fn parse_chat_member_node(node: json::Node?) -> ChatMember {
    var member = ChatMember {};
    if !node { return member; }
    member.status = node_str(node, "status", 32);
    member.user = parse_user_node(json::member(node, "user"));
    member.custom_title = node_str(node, "custom_title", 64);
    member.is_anonymous = node_bool(node, "is_anonymous");
    member.until_date = node_int(node, "until_date");
    member.can_be_edited = node_bool(node, "can_be_edited");
    member.can_manage_chat = node_bool(node, "can_manage_chat");
    member.can_delete_messages =
        node_bool(node, "can_delete_messages");
    member.can_manage_video_chats =
        node_bool(node, "can_manage_video_chats");
    member.can_restrict_members =
        node_bool(node, "can_restrict_members");
    member.can_promote_members =
        node_bool(node, "can_promote_members");
    member.can_change_info = node_bool(node, "can_change_info");
    member.can_invite_users = node_bool(node, "can_invite_users");
    member.can_post_messages = node_bool(node, "can_post_messages");
    member.can_edit_messages = node_bool(node, "can_edit_messages");
    member.can_pin_messages = node_bool(node, "can_pin_messages");
    member.can_manage_topics = node_bool(node, "can_manage_topics");
    member.is_member = node_bool(node, "is_member");
    member.permissions = parse_permissions_node(node);
    return member;
}

fn parse_file_node(node: json::Node?) -> TgFile {
    var file = TgFile {};
    if !node { return file; }
    file.file_id = node_str(node, "file_id", 256);
    file.file_unique_id = node_str(node, "file_unique_id", 128);
    file.file_size = node_int(node, "file_size");
    file.file_path = node_str(node, "file_path", 512);
    return file;
}

fn parse_webhook_info_node(node: json::Node?) -> WebhookInfo {
    var info = WebhookInfo {};
    if !node { return info; }
    info.url = node_str(node, "url", 512);
    info.has_custom_certificate =
        node_bool(node, "has_custom_certificate");
    info.pending_update_count = node_int(node, "pending_update_count");
    info.ip_address = node_str(node, "ip_address", 64);
    info.last_error_date = node_int(node, "last_error_date");
    info.last_error_message = node_str(node, "last_error_message", 512);
    info.last_synchronization_error_date =
        node_int(node, "last_synchronization_error_date");
    info.max_connections = node_int(node, "max_connections");
    let allowed = json::member(node, "allowed_updates");
    if allowed {
        var joined: u8[>..] = [];
        var child = allowed.first;
        var first = true;
        while child {
            let value, found = json::as_string(child);
            if found {
                if !first { joined.append(","); }
                joined.append(value);
                first = false;
            }
            child .= child.next;
        }
        info.allowed_updates = trunc_str(joined, 512);
    }
    return info;
}

fn parse_invite_link_node(node: json::Node?) -> ChatInviteLink {
    var link = ChatInviteLink {};
    if !node { return link; }
    link.invite_link = node_str(node, "invite_link", 256);
    link.creator = parse_user_node(json::member(node, "creator"));
    link.creates_join_request =
        node_bool(node, "creates_join_request");
    link.is_primary = node_bool(node, "is_primary");
    link.is_revoked = node_bool(node, "is_revoked");
    link.name = node_str(node, "name", 64);
    link.expire_date = node_int(node, "expire_date");
    link.member_limit = node_int(node, "member_limit");
    link.pending_join_request_count =
        node_int(node, "pending_join_request_count");
    return link;
}

fn parse_user(text: u8[:]) -> User, bool {
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root { return User {}, false; }
    return parse_user_node(root), true;
}

fn parse_chat(text: u8[:]) -> Chat, bool {
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root { return Chat {}, false; }
    return parse_chat_node(root), true;
}

fn parse_message(text: u8[:]) -> Message, bool {
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root { return Message {}, false; }
    return parse_message_node(root), true;
}

fn parse_update(text: u8[:]) -> Update, bool {
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root { return Update {}, false; }
    return parse_update_node(root), true;
}

fn parse_updates(text: u8[:]) -> Update[>..], bool {
    var updates: Update[>..]     = [];
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root { return updates, false; }
    var child = root.first;
    while child {
        updates.push(parse_update_node(child));
        child .= child.next;
    }
    return updates, true;
}

fn parse_messages(text: u8[:]) -> Message[>..], bool {
    var messages: Message[>..]    = [];
    var doc:      json::Node[>..] = [];
    var decoded:  u8[>..]         = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root { return messages, false; }
    var child = root.first;
    while child {
        messages.push(parse_message_node(child));
        child .= child.next;
    }
    return messages, true;
}

fn parse_chat_members(text: u8[:]) -> ChatMember[>..], bool {
    var members: ChatMember[>..] = [];
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root { return members, false; }
    var child = root.first;
    while child {
        members.push(parse_chat_member_node(child));
        child .= child.next;
    }
    return members, true;
}

fn parse_bot_commands(text: u8[:]) -> BotCommand[>..], bool {
    var commands: BotCommand[>..] = [];
    var doc:      json::Node[>..] = [];
    var decoded:  u8[>..]         = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root { return commands, false; }
    var child = root.first;
    while child {
        var command = BotCommand {};
        command.command = node_str(child, "command", 32);
        command.description = node_str(child, "description", 256);
        commands.push(command);
        child .= child.next;
    }
    return commands, true;
}

fn parse_file(text: u8[:]) -> TgFile, bool {
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root { return TgFile {}, false; }
    return parse_file_node(root), true;
}

fn parse_webhook_info(text: u8[:]) -> WebhookInfo, bool {
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root { return WebhookInfo {}, false; }
    return parse_webhook_info_node(root), true;
}

fn parse_invite_link(text: u8[:]) -> ChatInviteLink, bool {
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root {
        return ChatInviteLink {}, false;
    }
    return parse_invite_link_node(root), true;
}

fn parse_poll(text: u8[:]) -> Poll, bool {
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root { return Poll {}, false; }
    return parse_poll_node(root), true;
}

fn parse_chat_member(text: u8[:]) -> ChatMember, bool {
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(text, doc, decoded);
    if parse_error.len > 0 || !root { return ChatMember {}, false; }
    return parse_chat_member_node(root), true;
}
