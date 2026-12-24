namespace goosegram;

enum ChatKind {
    Private,
    Group,
    Supergroup,
    Channel,
    Unknown,
}

struct ChatPhoto {
    small_file_id:        u8[..256] = "",
    small_file_unique_id: u8[..128] = "",
    big_file_id:          u8[..256] = "",
    big_file_unique_id:   u8[..128] = "",
}

struct ChatPermissions {
    can_send_messages:         bool = false,
    can_send_audios:           bool = false,
    can_send_documents:        bool = false,
    can_send_photos:           bool = false,
    can_send_videos:           bool = false,
    can_send_video_notes:      bool = false,
    can_send_voice_notes:      bool = false,
    can_send_polls:            bool = false,
    can_send_other_messages:   bool = false,
    can_add_web_page_previews: bool = false,
    can_change_info:           bool = false,
    can_invite_users:          bool = false,
    can_pin_messages:          bool = false,
    can_manage_topics:         bool = false,
}

struct Chat {
    id:                       i64             = 0,
    kind:                     ChatKind        = ChatKind.Unknown,
    type_name:                u8[..32]        = "",
    title:                    u8[..256]       = "",
    username:                 u8[..64]        = "",
    first_name:               u8[..128]       = "",
    last_name:                u8[..128]       = "",
    is_forum:                 bool            = false,
    photo:                    ChatPhoto       = ChatPhoto {},
    has_photo:                bool            = false,
    description:              u8[..512]       = "",
    invite_link:              u8[..256]       = "",
    pinned_message_id:        i64             = 0,
    permissions:              ChatPermissions = ChatPermissions {},
    has_permissions:          bool            = false,
    slow_mode_delay:          i64             = 0,
    message_auto_delete_time: i64             = 0,
    has_protected_content:    bool            = false,
    sticker_set_name:         u8[..128]       = "",
    can_set_sticker_set:      bool            = false,
    linked_chat_id:           i64             = 0,
}

fn chat_kind_from_name(name: u8[:]) -> ChatKind {
    if name == "private" { return ChatKind.Private; }
    if name == "group" { return ChatKind.Group; }
    if name == "supergroup" { return ChatKind.Supergroup; }
    if name == "channel" { return ChatKind.Channel; }
    return ChatKind.Unknown;
}

fn chat_kind_name(kind: ChatKind) -> u8[:] {
    return match kind {
        Private => "private",
        Group => "group",
        Supergroup => "supergroup",
        Channel => "channel",
        _ => "unknown",
    };
}

fn chat_is_group(chat: Chat) -> bool {
    return chat.kind == ChatKind.Group ||
           chat.kind == ChatKind.Supergroup;
}

fn chat_display_name(chat: Chat) -> u8[>..] {
    var out: u8[>..] = [];
    if chat.title.len > 0 {
        out.append(chat.title);
        return out;
    }
    out.append(chat.first_name);
    if chat.last_name.len > 0 {
        if out.len > 0 { out.append(" "); }
        out.append(chat.last_name);
    }
    if out.len == 0 && chat.username.len > 0 {
        out.append("@");
        out.append(chat.username);
    }
    return out;
}

struct ChatMember {
    status:                 u8[..32]        = "",
    user:                   User            = User {},
    custom_title:           u8[..64]        = "",
    is_anonymous:           bool            = false,
    until_date:             i64             = 0,
    can_be_edited:          bool            = false,
    can_manage_chat:        bool            = false,
    can_delete_messages:    bool            = false,
    can_manage_video_chats: bool            = false,
    can_restrict_members:   bool            = false,
    can_promote_members:    bool            = false,
    can_change_info:        bool            = false,
    can_invite_users:       bool            = false,
    can_post_messages:      bool            = false,
    can_edit_messages:      bool            = false,
    can_pin_messages:       bool            = false,
    can_manage_topics:      bool            = false,
    is_member:              bool            = false,
    permissions:            ChatPermissions = ChatPermissions {},
}

fn chat_member_is_admin(member: ChatMember) -> bool {
    return member.status == "creator" ||
           member.status == "administrator";
}

fn chat_member_is_present(member: ChatMember) -> bool {
    return member.status == "creator" ||
           member.status == "administrator" ||
           member.status == "member" ||
           (member.status == "restricted" && member.is_member);
}

struct ChatInviteLink {
    invite_link:                u8[..256] = "",
    creator:                    User      = User {},
    creates_join_request:       bool      = false,
    is_primary:                 bool      = false,
    is_revoked:                 bool      = false,
    name:                       u8[..64]  = "",
    expire_date:                i64       = 0,
    member_limit:               i64       = 0,
    pending_join_request_count: i64       = 0,
}

struct ChatAdministratorRights {
    is_anonymous:           bool = false,
    can_manage_chat:        bool = false,
    can_delete_messages:    bool = false,
    can_manage_video_chats: bool = false,
    can_restrict_members:   bool = false,
    can_promote_members:    bool = false,
    can_change_info:        bool = false,
    can_invite_users:       bool = false,
    can_post_messages:      bool = false,
    can_edit_messages:      bool = false,
    can_pin_messages:       bool = false,
    can_post_stories:       bool = false,
    can_edit_stories:       bool = false,
    can_delete_stories:     bool = false,
    can_manage_topics:      bool = false,
}
