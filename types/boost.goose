namespace goosegram;

struct ChatBoostSource {
    source:              u8[..32] = "",
    user:                User     = User {},
    has_user:            bool     = false,
    giveaway_message_id: i64      = 0,
    prize_star_count:    i64      = 0,
    is_unclaimed:        bool     = false,
}

struct ChatBoost {
    boost_id:        u8[..128]       = "",
    add_date:        i64             = 0,
    expiration_date: i64             = 0,
    source:          ChatBoostSource = ChatBoostSource {},
}

struct ChatBoostUpdated {
    chat:  Chat      = Chat {},
    boost: ChatBoost = ChatBoost {},
}

struct ChatBoostRemoved {
    chat:        Chat            = Chat {},
    boost_id:    u8[..128]       = "",
    remove_date: i64             = 0,
    source:      ChatBoostSource = ChatBoostSource {},
}
