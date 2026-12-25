namespace goosegram;

struct BusinessBotRights {
    can_reply:                      bool = false,
    can_read_messages:              bool = false,
    can_delete_sent_messages:       bool = false,
    can_delete_all_messages:        bool = false,
    can_edit_name:                  bool = false,
    can_edit_bio:                   bool = false,
    can_edit_profile_photo:         bool = false,
    can_edit_username:              bool = false,
    can_change_gift_settings:       bool = false,
    can_view_gifts_and_stars:       bool = false,
    can_convert_gifts_to_stars:     bool = false,
    can_transfer_and_upgrade_gifts: bool = false,
    can_transfer_stars:             bool = false,
    can_manage_stories:             bool = false,
}

struct BusinessConnection {
    id:           u8[..128]         = "",
    user:         User              = User {},
    user_chat_id: i64               = 0,
    date:         i64               = 0,
    rights:       BusinessBotRights = BusinessBotRights {},
    has_rights:   bool              = false,
    is_enabled:   bool              = false,
}

struct BusinessMessagesDeleted {
    business_connection_id: u8[..128] = "",
    chat:                   Chat      = Chat {},
    message_ids:            i64[..64] = [0; 64],
    message_count:          i64       = 0,
}
