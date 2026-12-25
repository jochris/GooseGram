namespace goosegram;

struct CallbackQuery {
    id:                u8[..128] = "",
    from:              User      = User {},
    message:           Message   = Message {},
    has_message:       bool      = false,
    inline_message_id: u8[..128] = "",
    chat_instance:     u8[..128] = "",
    data:              u8[..256] = "",
    game_short_name:   u8[..64]  = "",
}

struct InlineQuery {
    id:        u8[..128] = "",
    from:      User      = User {},
    query:     u8[..512] = "",
    offset:    u8[..128] = "",
    chat_type: u8[..32]  = "",
}

struct ChosenInlineResult {
    result_id:         u8[..128] = "",
    from:              User      = User {},
    query:             u8[..512] = "",
    inline_message_id: u8[..128] = "",
}

struct ChatMemberUpdated {
    chat:                        Chat      = Chat {},
    from:                        User      = User {},
    date:                        i64       = 0,
    old_status:                  u8[..32]  = "",
    new_status:                  u8[..32]  = "",
    user:                        User      = User {},
    invite_link:                 u8[..256] = "",
    via_join_request:            bool      = false,
    via_chat_folder_invite_link: bool      = false,
}

struct ChatJoinRequest {
    chat:         Chat      = Chat {},
    from:         User      = User {},
    user_chat_id: i64       = 0,
    date:         i64       = 0,
    bio:          u8[..512] = "",
    invite_link:  u8[..256] = "",
}

struct PollAnswer {
    poll_id:        u8[..128] = "",
    user:           User      = User {},
    has_user:       bool      = false,
    voter_chat:     Chat      = Chat {},
    has_voter_chat: bool      = false,
    option_ids:     i64[..12] = [0; 12],
    option_count:   i64       = 0,
}

enum UpdateKind {
    Message,
    EditedMessage,
    ChannelPost,
    EditedChannelPost,
    BusinessConnection,
    BusinessMessage,
    EditedBusinessMessage,
    DeletedBusinessMessages,
    CallbackQuery,
    InlineQuery,
    ChosenInlineResult,
    MyChatMember,
    ChatMember,
    ChatJoinRequest,
    Poll,
    PollAnswer,
    ShippingQuery,
    PreCheckoutQuery,
    PurchasedPaidMedia,
    MessageReaction,
    MessageReactionCount,
    ChatBoost,
    RemovedChatBoost,
    Unknown,
}

struct Update {
    update_id:                     i64                         = 0,
    kind:                          UpdateKind                  = UpdateKind.Unknown,
    message:                       Message                     = Message {},
    has_message:                   bool                        = false,
    edited_message:                Message                     = Message {},
    has_edited_message:            bool                        = false,
    channel_post:                  Message                     = Message {},
    has_channel_post:              bool                        = false,
    edited_channel_post:           Message                     = Message {},
    has_edited_channel_post:       bool                        = false,
    business_connection:           BusinessConnection          = BusinessConnection {},
    has_business_connection:       bool                        = false,
    business_message:              Message                     = Message {},
    has_business_message:          bool                        = false,
    edited_business_message:       Message                     = Message {},
    has_edited_business_message:   bool                        = false,
    deleted_business_messages:     BusinessMessagesDeleted     = BusinessMessagesDeleted {},
    has_deleted_business_messages: bool                        = false,
    message_reaction:              MessageReactionUpdated      = MessageReactionUpdated {},
    has_message_reaction:          bool                        = false,
    message_reaction_count:        MessageReactionCountUpdated = MessageReactionCountUpdated {},
    has_message_reaction_count:    bool                        = false,
    shipping_query:                ShippingQuery               = ShippingQuery {},
    has_shipping_query:            bool                        = false,
    pre_checkout_query:            PreCheckoutQuery            = PreCheckoutQuery {},
    has_pre_checkout_query:        bool                        = false,
    purchased_paid_media:          PaidMediaPurchased          = PaidMediaPurchased {},
    has_purchased_paid_media:      bool                        = false,
    chat_boost:                    ChatBoostUpdated            = ChatBoostUpdated {},
    has_chat_boost:                bool                        = false,
    removed_chat_boost:            ChatBoostRemoved            = ChatBoostRemoved {},
    has_removed_chat_boost:        bool                        = false,
    callback_query:                CallbackQuery               = CallbackQuery {},
    has_callback_query:            bool                        = false,
    inline_query:                  InlineQuery                 = InlineQuery {},
    has_inline_query:              bool                        = false,
    chosen_inline_result:          ChosenInlineResult          = ChosenInlineResult {},
    has_chosen_inline_result:      bool                        = false,
    my_chat_member:                ChatMemberUpdated           = ChatMemberUpdated {},
    has_my_chat_member:            bool                        = false,
    chat_member:                   ChatMemberUpdated           = ChatMemberUpdated {},
    has_chat_member:               bool                        = false,
    chat_join_request:             ChatJoinRequest             = ChatJoinRequest {},
    has_chat_join_request:         bool                        = false,
    poll:                          Poll                        = Poll {},
    has_poll:                      bool                        = false,
    poll_answer:                   PollAnswer                  = PollAnswer {},
    has_poll_answer:               bool                        = false,
}

fn update_kind_name(kind: UpdateKind) -> u8[:] {
    return match kind {
        Message => "message",
        EditedMessage => "edited_message",
        ChannelPost => "channel_post",
        EditedChannelPost => "edited_channel_post",
        BusinessConnection => "business_connection",
        BusinessMessage => "business_message",
        EditedBusinessMessage => "edited_business_message",
        DeletedBusinessMessages => "deleted_business_messages",
        CallbackQuery => "callback_query",
        InlineQuery => "inline_query",
        ChosenInlineResult => "chosen_inline_result",
        MyChatMember => "my_chat_member",
        ChatMember => "chat_member",
        ChatJoinRequest => "chat_join_request",
        Poll => "poll",
        PollAnswer => "poll_answer",
        ShippingQuery => "shipping_query",
        PreCheckoutQuery => "pre_checkout_query",
        PurchasedPaidMedia => "purchased_paid_media",
        MessageReaction => "message_reaction",
        MessageReactionCount => "message_reaction_count",
        ChatBoost => "chat_boost",
        RemovedChatBoost => "removed_chat_boost",
        _ => "unknown",
    };
}

fn update_kind_from_name(name: u8[:]) -> UpdateKind {
    if name == "message" { return UpdateKind.Message; }
    if name == "edited_message" { return UpdateKind.EditedMessage; }
    if name == "channel_post" { return UpdateKind.ChannelPost; }
    if name == "edited_channel_post" {
        return UpdateKind.EditedChannelPost;
    }
    if name == "business_connection" {
        return UpdateKind.BusinessConnection;
    }
    if name == "business_message" { return UpdateKind.BusinessMessage; }
    if name == "edited_business_message" {
        return UpdateKind.EditedBusinessMessage;
    }
    if name == "deleted_business_messages" {
        return UpdateKind.DeletedBusinessMessages;
    }
    if name == "callback_query" { return UpdateKind.CallbackQuery; }
    if name == "inline_query" { return UpdateKind.InlineQuery; }
    if name == "chosen_inline_result" {
        return UpdateKind.ChosenInlineResult;
    }
    if name == "my_chat_member" { return UpdateKind.MyChatMember; }
    if name == "chat_member" { return UpdateKind.ChatMember; }
    if name == "chat_join_request" { return UpdateKind.ChatJoinRequest; }
    if name == "poll" { return UpdateKind.Poll; }
    if name == "poll_answer" { return UpdateKind.PollAnswer; }
    if name == "shipping_query" { return UpdateKind.ShippingQuery; }
    if name == "pre_checkout_query" {
        return UpdateKind.PreCheckoutQuery;
    }
    if name == "purchased_paid_media" {
        return UpdateKind.PurchasedPaidMedia;
    }
    if name == "message_reaction" { return UpdateKind.MessageReaction; }
    if name == "message_reaction_count" {
        return UpdateKind.MessageReactionCount;
    }
    if name == "chat_boost" { return UpdateKind.ChatBoost; }
    if name == "removed_chat_boost" {
        return UpdateKind.RemovedChatBoost;
    }
    return UpdateKind.Unknown;
}

fn update_effective_message(update: Update&) -> Message, bool {
    if update.has_message { return update.message, true; }
    if update.has_edited_message { return update.edited_message, true; }
    if update.has_channel_post { return update.channel_post, true; }
    if update.has_edited_channel_post {
        return update.edited_channel_post, true;
    }
    if update.has_business_message {
        return update.business_message, true;
    }
    if update.has_edited_business_message {
        return update.edited_business_message, true;
    }
    if update.has_callback_query && update.callback_query.has_message {
        return update.callback_query.message, true;
    }
    return Message {}, false;
}
