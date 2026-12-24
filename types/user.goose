namespace goosegram;

struct User {
    id:                          i64       = 0,
    is_bot:                      bool      = false,
    first_name:                  u8[..128] = "",
    last_name:                   u8[..128] = "",
    username:                    u8[..64]  = "",
    language_code:               u8[..16]  = "",
    is_premium:                  bool      = false,
    added_to_attachment_menu:    bool      = false,
    can_join_groups:             bool      = false,
    can_read_all_group_messages: bool      = false,
    supports_inline_queries:     bool      = false,
    can_connect_to_business:     bool      = false,
    has_main_web_app:            bool      = false,
}

fn user_display_name(user: User) -> u8[>..] {
    var out: u8[>..] = [];
    out.append(user.first_name);
    if user.last_name.len > 0 {
        if out.len > 0 { out.append(" "); }
        out.append(user.last_name);
    }
    if out.len == 0 && user.username.len > 0 {
        out.append("@");
        out.append(user.username);
    }
    return out;
}

fn user_mention(user: User) -> u8[>..] {
    var out: u8[>..] = [];
    if user.username.len > 0 {
        out.append("@");
        out.append(user.username);
        return out;
    }
    out.append("tg://user?id=");
    format(out, user.id);
    return out;
}
