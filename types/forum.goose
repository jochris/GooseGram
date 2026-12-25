namespace goosegram;

struct ForumTopic {
    message_thread_id:    i64       = 0,
    name:                 u8[..256] = "",
    icon_color:           i64       = 0,
    icon_custom_emoji_id: u8[..64]  = "",
    is_name_implicit:     bool      = false,
}

struct ForumTopicCreated {
    name:                 u8[..256] = "",
    icon_color:           i64       = 0,
    icon_custom_emoji_id: u8[..64]  = "",
    is_name_implicit:     bool      = false,
}

struct ForumTopicEdited {
    name:                     u8[..256] = "",
    has_name:                 bool      = false,
    icon_custom_emoji_id:     u8[..64]  = "",
    has_icon_custom_emoji_id: bool      = false,
}

struct ForumTopicOptions {
    name:                       u8[..256] = "",
    icon_color:                 i64       = 0,
    icon_custom_emoji_id:       u8[..64]  = "",
    clear_icon_custom_emoji_id: bool      = false,
}

fn forum_topic_options(name: u8[:]) -> ForumTopicOptions {
    var options = ForumTopicOptions {};
    options.name = trunc_str(name, 256);
    return options;
}
