import json;
import os;

namespace goosegram;

fn get_chat(bot: Bot&, chat: ChatId) -> Chat, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    let result, error = call_params(bot, "getChat", params);
    if !error_is_none(error) { return Chat {}, error; }
    let parsed_chat, parsed = parse_chat(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a chat result");
        bot_set_error(bot, protocol);
        return Chat {}, protocol;
    }
    return parsed_chat, no_error();
}

fn get_chat_member_count(bot: Bot&, chat: ChatId) -> i64, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    let result, error = call_params(bot, "getChatMemberCount",
                                    params);
    if !error_is_none(error) { return 0, error; }
    let value, parsed = result_as_int(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a count result");
        bot_set_error(bot, protocol);
        return 0, protocol;
    }
    return value, no_error();
}

fn get_chat_member(bot: Bot&, chat: ChatId, user_id: i64)
    -> ChatMember, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "user_id", user_id);
    let result, error = call_params(bot, "getChatMember", params);
    if !error_is_none(error) { return ChatMember {}, error; }
    let member, parsed = parse_chat_member(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a chat member result");
        bot_set_error(bot, protocol);
        return ChatMember {}, protocol;
    }
    return member, no_error();
}

fn get_chat_administrators(bot: Bot&, chat: ChatId)
    -> ChatMember[>..], TgError {
    var members: ChatMember[>..] = [];
    var params = params_new();
    param_chat(params, "chat_id", chat);
    let result, error =
        call_params(bot, "getChatAdministrators", params);
    if !error_is_none(error) { return members, error; }
    let parsed_members, parsed = parse_chat_members(result);
    if !parsed {
        let protocol = tg_error(
            ErrorKind.Protocol, "expected a chat member list result");
        bot_set_error(bot, protocol);
        return members, protocol;
    }
    return parsed_members, no_error();
}

fn leave_chat(bot: Bot&, chat: ChatId) -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    return call_bool_params(bot, "leaveChat", params);
}

fn ban_chat_member(bot: Bot&, chat: ChatId, user_id: i64,
                   until_date: i64 = 0,
                   revoke_messages: bool = false) -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "user_id", user_id);
    param_int_if(params, "until_date", until_date);
    param_bool_if(params, "revoke_messages", revoke_messages);
    return call_bool_params(bot, "banChatMember", params);
}

fn unban_chat_member(bot: Bot&, chat: ChatId, user_id: i64,
                     only_if_banned: bool = false) -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "user_id", user_id);
    param_bool_if(params, "only_if_banned", only_if_banned);
    return call_bool_params(bot, "unbanChatMember", params);
}

fn permissions_json(permissions: ChatPermissions) -> u8[>..] {
    var params = params_new();
    param_bool(params, "can_send_messages",
               permissions.can_send_messages);
    param_bool(params, "can_send_audios",
               permissions.can_send_audios);
    param_bool(params, "can_send_documents",
               permissions.can_send_documents);
    param_bool(params, "can_send_photos",
               permissions.can_send_photos);
    param_bool(params, "can_send_videos",
               permissions.can_send_videos);
    param_bool(params, "can_send_video_notes",
               permissions.can_send_video_notes);
    param_bool(params, "can_send_voice_notes",
               permissions.can_send_voice_notes);
    param_bool(params, "can_send_polls",
               permissions.can_send_polls);
    param_bool(params, "can_send_other_messages",
               permissions.can_send_other_messages);
    param_bool(params, "can_add_web_page_previews",
               permissions.can_add_web_page_previews);
    param_bool(params, "can_change_info",
               permissions.can_change_info);
    param_bool(params, "can_invite_users",
               permissions.can_invite_users);
    param_bool(params, "can_pin_messages",
               permissions.can_pin_messages);
    param_bool(params, "can_manage_topics",
               permissions.can_manage_topics);
    return params_finish(params);
}

fn all_permissions() -> ChatPermissions {
    var permissions = ChatPermissions {};
    permissions.can_send_messages = true;
    permissions.can_send_audios = true;
    permissions.can_send_documents = true;
    permissions.can_send_photos = true;
    permissions.can_send_videos = true;
    permissions.can_send_video_notes = true;
    permissions.can_send_voice_notes = true;
    permissions.can_send_polls = true;
    permissions.can_send_other_messages = true;
    permissions.can_add_web_page_previews = true;
    permissions.can_change_info = true;
    permissions.can_invite_users = true;
    permissions.can_pin_messages = true;
    permissions.can_manage_topics = true;
    return permissions;
}

fn restrict_chat_member(bot: Bot&, chat: ChatId, user_id: i64,
                        permissions: ChatPermissions,
                        options: RestrictOptions = RestrictOptions {})
    -> bool, TgError {
    let encoded = permissions_json(permissions);
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "user_id", user_id);
    param_raw(params, "permissions", encoded);
    param_bool_if(params, "use_independent_chat_permissions",
                  options.use_independent_chat_permissions);
    param_int_if(params, "until_date", options.until_date);
    return call_bool_params(bot, "restrictChatMember", params);
}

fn promote_chat_member(bot: Bot&, chat: ChatId, user_id: i64,
                       options: PromoteOptions) -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "user_id", user_id);
    param_bool_if(params, "is_anonymous", options.is_anonymous);
    param_bool_if(params, "can_manage_chat", options.can_manage_chat);
    param_bool_if(params, "can_delete_messages",
                  options.can_delete_messages);
    param_bool_if(params, "can_manage_video_chats",
                  options.can_manage_video_chats);
    param_bool_if(params, "can_restrict_members",
                  options.can_restrict_members);
    param_bool_if(params, "can_promote_members",
                  options.can_promote_members);
    param_bool_if(params, "can_change_info", options.can_change_info);
    param_bool_if(params, "can_invite_users",
                  options.can_invite_users);
    param_bool_if(params, "can_post_messages",
                  options.can_post_messages);
    param_bool_if(params, "can_edit_messages",
                  options.can_edit_messages);
    param_bool_if(params, "can_pin_messages",
                  options.can_pin_messages);
    param_bool_if(params, "can_post_stories",
                  options.can_post_stories);
    param_bool_if(params, "can_edit_stories",
                  options.can_edit_stories);
    param_bool_if(params, "can_delete_stories",
                  options.can_delete_stories);
    param_bool_if(params, "can_manage_topics",
                  options.can_manage_topics);
    return call_bool_params(bot, "promoteChatMember", params);
}

fn set_chat_administrator_custom_title(bot: Bot&, chat: ChatId,
                                       user_id: i64,
                                       custom_title: u8[:])
    -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "user_id", user_id);
    param_str(params, "custom_title", custom_title);
    return call_bool_params(
        bot, "setChatAdministratorCustomTitle", params);
}

fn ban_chat_sender_chat(bot: Bot&, chat: ChatId,
                        sender_chat_id: i64) -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "sender_chat_id", sender_chat_id);
    return call_bool_params(bot, "banChatSenderChat", params);
}

fn unban_chat_sender_chat(bot: Bot&, chat: ChatId,
                          sender_chat_id: i64) -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "sender_chat_id", sender_chat_id);
    return call_bool_params(bot, "unbanChatSenderChat", params);
}

fn set_chat_permissions(bot: Bot&, chat: ChatId,
                        permissions: ChatPermissions,
                        use_independent: bool = false)
    -> bool, TgError {
    let encoded = permissions_json(permissions);
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_raw(params, "permissions", encoded);
    param_bool_if(params, "use_independent_chat_permissions",
                  use_independent);
    return call_bool_params(bot, "setChatPermissions", params);
}

fn export_chat_invite_link(bot: Bot&, chat: ChatId)
    -> u8[>..], TgError {
    var empty: u8[>..] = [];
    var params = params_new();
    param_chat(params, "chat_id", chat);
    let result, error =
        call_params(bot, "exportChatInviteLink", params);
    if !error_is_none(error) { return empty, error; }
    let value, parsed = result_as_string(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected an invite link result");
        bot_set_error(bot, protocol);
        return empty, protocol;
    }
    return value, no_error();
}

fn create_chat_invite_link(bot: Bot&, chat: ChatId,
                           options: InviteLinkOptions =
                               InviteLinkOptions {})
    -> ChatInviteLink, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_str_if(params, "name", options.name);
    param_int_if(params, "expire_date", options.expire_date);
    param_int_if(params, "member_limit", options.member_limit);
    param_bool_if(params, "creates_join_request",
                  options.creates_join_request);
    let result, error =
        call_params(bot, "createChatInviteLink", params);
    if !error_is_none(error) { return ChatInviteLink {}, error; }
    let link, parsed = parse_invite_link(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected an invite link result");
        bot_set_error(bot, protocol);
        return ChatInviteLink {}, protocol;
    }
    return link, no_error();
}

fn edit_chat_invite_link(bot: Bot&, chat: ChatId,
                         invite_link: u8[:],
                         options: InviteLinkOptions)
    -> ChatInviteLink, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_str(params, "invite_link", invite_link);
    param_str_if(params, "name", options.name);
    param_int_if(params, "expire_date", options.expire_date);
    param_int_if(params, "member_limit", options.member_limit);
    param_bool_if(params, "creates_join_request",
                  options.creates_join_request);
    let result, error = call_params(bot, "editChatInviteLink", params);
    if !error_is_none(error) { return ChatInviteLink {}, error; }
    let link, parsed = parse_invite_link(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected an invite link result");
        bot_set_error(bot, protocol);
        return ChatInviteLink {}, protocol;
    }
    return link, no_error();
}

fn revoke_chat_invite_link(bot: Bot&, chat: ChatId,
                           invite_link: u8[:])
    -> ChatInviteLink, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_str(params, "invite_link", invite_link);
    let result, error =
        call_params(bot, "revokeChatInviteLink", params);
    if !error_is_none(error) { return ChatInviteLink {}, error; }
    let link, parsed = parse_invite_link(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected an invite link result");
        bot_set_error(bot, protocol);
        return ChatInviteLink {}, protocol;
    }
    return link, no_error();
}

fn approve_chat_join_request(bot: Bot&, chat: ChatId, user_id: i64)
    -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "user_id", user_id);
    return call_bool_params(bot, "approveChatJoinRequest", params);
}

fn decline_chat_join_request(bot: Bot&, chat: ChatId, user_id: i64)
    -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "user_id", user_id);
    return call_bool_params(bot, "declineChatJoinRequest", params);
}

fn set_chat_title(bot: Bot&, chat: ChatId, title: u8[:])
    -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_str(params, "title", title);
    return call_bool_params(bot, "setChatTitle", params);
}

fn set_chat_description(bot: Bot&, chat: ChatId,
                        description: u8[:] = "") -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_str(params, "description", description);
    return call_bool_params(bot, "setChatDescription", params);
}

fn set_chat_photo_upload(bot: Bot&, chat: ChatId, filename: u8[:],
                         data: const u8[:]) -> bool, TgError {
    var multipart = multipart_new();
    multipart_chat(multipart, "chat_id", chat);
    multipart_file(multipart, "photo", filename,
                   mime_from_filename(filename), data);
    let result, error = call_multipart(bot, "setChatPhoto",
                                       multipart);
    if !error_is_none(error) { return false, error; }
    let value, found = result_as_bool(result);
    return found && value, no_error();
}

fn set_chat_photo_file(bot: Bot&, chat: ChatId, path: u8[:])
    -> bool, TgError {
    var data: u8[>..] = [];
    if !read_file(path, data) {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "chat photo file cannot be read");
        bot_set_error(bot, failed);
        return false, failed;
    }
    let filename = filename_base(path);
    return set_chat_photo_upload(bot, chat, filename, data);
}

fn delete_chat_photo(bot: Bot&, chat: ChatId) -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    return call_bool_params(bot, "deleteChatPhoto", params);
}

fn set_chat_sticker_set(bot: Bot&, chat: ChatId,
                        sticker_set_name: u8[:]) -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_str(params, "sticker_set_name", sticker_set_name);
    return call_bool_params(bot, "setChatStickerSet", params);
}

fn delete_chat_sticker_set(bot: Bot&, chat: ChatId)
    -> bool, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    return call_bool_params(bot, "deleteChatStickerSet", params);
}
