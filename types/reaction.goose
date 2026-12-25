namespace goosegram;

struct ReactionType {
    type_name:       u8[..32] = "",
    emoji:           u8[..16] = "",
    custom_emoji_id: u8[..64] = "",
}

fn reaction_emoji(emoji: u8[:]) -> ReactionType {
    var reaction = ReactionType {};
    reaction.type_name = "emoji";
    reaction.emoji = trunc_str(emoji, 16);
    return reaction;
}

fn reaction_custom_emoji(custom_emoji_id: u8[:]) -> ReactionType {
    var reaction = ReactionType {};
    reaction.type_name = "custom_emoji";
    reaction.custom_emoji_id = trunc_str(custom_emoji_id, 64);
    return reaction;
}

fn reaction_paid() -> ReactionType {
    var reaction = ReactionType {};
    reaction.type_name = "paid";
    return reaction;
}

struct MessageReactionUpdated {
    chat:           Chat              = Chat {},
    message_id:     i64               = 0,
    user:           User              = User {},
    has_user:       bool              = false,
    actor_chat:     Chat              = Chat {},
    has_actor_chat: bool              = false,
    date:           i64               = 0,
    old_reaction:   ReactionType[..8] = [ReactionType {}; 8],
    old_count:      i64               = 0,
    new_reaction:   ReactionType[..8] = [ReactionType {}; 8],
    new_count:      i64               = 0,
}

struct ReactionCount {
    reaction:    ReactionType = ReactionType {},
    total_count: i64          = 0,
}

struct MessageReactionCountUpdated {
    chat:           Chat                = Chat {},
    message_id:     i64                 = 0,
    date:           i64                 = 0,
    reactions:      ReactionCount[..16] = [ReactionCount {}; 16],
    reaction_count: i64                 = 0,
}
