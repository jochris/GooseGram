namespace goosegram;

struct MessageEntity {
    type_name:       u8[..32]  = "",
    offset:          i64       = 0,
    length:          i64       = 0,
    url:             u8[..512] = "",
    user:            User      = User {},
    has_user:        bool      = false,
    language:        u8[..32]  = "",
    custom_emoji_id: u8[..64]  = "",
}

struct Contact {
    phone_number: u8[..32]   = "",
    first_name:   u8[..128]  = "",
    last_name:    u8[..128]  = "",
    user_id:      i64        = 0,
    vcard:        u8[..1024] = "",
}

struct Location {
    latitude:               f64 = 0.0,
    longitude:              f64 = 0.0,
    horizontal_accuracy:    f64 = 0.0,
    live_period:            i64 = 0,
    heading:                i64 = 0,
    proximity_alert_radius: i64 = 0,
}

struct Venue {
    location:          Location  = Location {},
    title:             u8[..256] = "",
    address:           u8[..512] = "",
    foursquare_id:     u8[..64]  = "",
    foursquare_type:   u8[..64]  = "",
    google_place_id:   u8[..128] = "",
    google_place_type: u8[..64]  = "",
}

struct PollOption {
    text:        u8[..256] = "",
    voter_count: i64       = 0,
}

struct Poll {
    id:                      u8[..128]        = "",
    question:                u8[..512]        = "",
    options:                 PollOption[..12] = [PollOption {}; 12],
    option_count:            i64              = 0,
    total_voter_count:       i64              = 0,
    is_closed:               bool             = false,
    is_anonymous:            bool             = false,
    type_name:               u8[..32]         = "",
    allows_multiple_answers: bool             = false,
    correct_option_id:       i64              = -1,
    explanation:             u8[..512]        = "",
    open_period:             i64              = 0,
    close_date:              i64              = 0,
}

struct Dice {
    emoji: u8[..16] = "",
    value: i64      = 0,
}

enum MessageKind {
    Text,
    Photo,
    Video,
    Animation,
    Audio,
    Voice,
    Document,
    Sticker,
    VideoNote,
    Contact,
    Location,
    Venue,
    Poll,
    Dice,
    Game,
    Invoice,
    Service,
    Unknown,
}

let MAX_REPLY_DEPTH: i64 = 4;

struct ReplyMessage {
    message_id:              i64        = 0,
    message_thread_id:       i64        = 0,
    is_topic_message:        bool       = false,
    date:                    i64        = 0,
    edit_date:               i64        = 0,
    chat:                    Chat       = Chat {},
    from:                    User       = User {},
    has_from:                bool       = false,
    sender_chat:             Chat       = Chat {},
    has_sender_chat:         bool       = false,
    sender_business_bot:     User       = User {},
    has_sender_business_bot: bool       = false,
    business_connection_id:  u8[..128]  = "",
    author_signature:        u8[..128]  = "",
    forward_origin_type:     u8[..32]   = "",
    forward_date:            i64        = 0,
    is_automatic_forward:    bool       = false,
    is_from_offline:         bool       = false,
    reply_to_message_id:     i64        = 0,
    has_reply_to:            bool       = false,
    via_bot:                 User       = User {},
    has_via_bot:             bool       = false,
    media_group_id:          u8[..64]   = "",
    text:                    u8[..4096] = "",
    caption:                 u8[..1024] = "",
    photo:                   PhotoSize  = PhotoSize {},
    photo_count:             i64        = 0,
    audio:                   Audio      = Audio {},
    has_audio:               bool       = false,
    document:                Document   = Document {},
    has_document:            bool       = false,
    video:                   Video      = Video {},
    has_video:               bool       = false,
    animation:               Animation  = Animation {},
    has_animation:           bool       = false,
    voice:                   Voice      = Voice {},
    has_voice:               bool       = false,
    video_note:              VideoNote  = VideoNote {},
    has_video_note:          bool       = false,
    sticker:                 Sticker    = Sticker {},
    has_sticker:             bool       = false,
    contact:                 Contact    = Contact {},
    has_contact:             bool       = false,
    location:                Location   = Location {},
    has_location:            bool       = false,
    venue:                   Venue      = Venue {},
    has_venue:               bool       = false,
    poll:                    Poll       = Poll {},
    has_poll:                bool       = false,
    dice:                    Dice       = Dice {},
    has_dice:                bool       = false,
    has_invoice:             bool       = false,
    has_game:                bool       = false,
    has_successful_payment:  bool       = false,
    has_inline_keyboard:     bool       = false,
}

struct Message {
    message_id:                   i64                 = 0,
    message_thread_id:            i64                 = 0,
    is_topic_message:             bool                = false,
    date:                         i64                 = 0,
    edit_date:                    i64                 = 0,
    chat:                         Chat                = Chat {},
    from:                         User                = User {},
    has_from:                     bool                = false,
    sender_chat:                  Chat                = Chat {},
    has_sender_chat:              bool                = false,
    author_signature:             u8[..128]           = "",
    forward_origin_type:          u8[..32]            = "",
    forward_date:                 i64                 = 0,
    is_automatic_forward:         bool                = false,
    reply_to_message_id:          i64                 = 0,
    has_reply_to:                 bool                = false,
    reply_chain:                  ReplyMessage[..4]   = [ReplyMessage {}; 4],
    reply_count:                  i64                 = 0,
    reply_truncated:              bool                = false,
    business_connection_id:       u8[..128]           = "",
    sender_business_bot:          User                = User {},
    has_sender_business_bot:      bool                = false,
    is_from_offline:              bool                = false,
    via_bot:                      User                = User {},
    has_via_bot:                  bool                = false,
    media_group_id:               u8[..64]            = "",
    text:                         u8[..4096]          = "",
    entities:                     MessageEntity[..32] = [MessageEntity {}; 32],
    entity_count:                 i64                 = 0,
    caption:                      u8[..1024]          = "",
    caption_entities:             MessageEntity[..32] = [MessageEntity {}; 32],
    caption_entity_count:         i64                 = 0,
    photo:                        PhotoSize[..12]     = [PhotoSize {}; 12],
    photo_count:                  i64                 = 0,
    audio:                        Audio               = Audio {},
    has_audio:                    bool                = false,
    document:                     Document            = Document {},
    has_document:                 bool                = false,
    video:                        Video               = Video {},
    has_video:                    bool                = false,
    animation:                    Animation           = Animation {},
    has_animation:                bool                = false,
    voice:                        Voice               = Voice {},
    has_voice:                    bool                = false,
    video_note:                   VideoNote           = VideoNote {},
    has_video_note:               bool                = false,
    sticker:                      Sticker             = Sticker {},
    has_sticker:                  bool                = false,
    contact:                      Contact             = Contact {},
    has_contact:                  bool                = false,
    location:                     Location            = Location {},
    has_location:                 bool                = false,
    venue:                        Venue               = Venue {},
    has_venue:                    bool                = false,
    poll:                         Poll                = Poll {},
    has_poll:                     bool                = false,
    dice:                         Dice                = Dice {},
    has_dice:                     bool                = false,
    new_chat_member_ids:          i64[..16]           = [0; 16],
    new_chat_member_count:        i64                 = 0,
    left_chat_member_id:          i64                 = 0,
    new_chat_title:               u8[..256]           = "",
    has_new_chat_photo:           bool                = false,
    delete_chat_photo:            bool                = false,
    group_chat_created:           bool                = false,
    supergroup_chat_created:      bool                = false,
    channel_chat_created:         bool                = false,
    pinned_message_id:            i64                 = 0,
    invoice:                      Invoice             = Invoice {},
    has_invoice:                  bool                = false,
    successful_payment:           SuccessfulPayment   = SuccessfulPayment {},
    has_successful_payment:       bool                = false,
    refunded_payment:             RefundedPayment     = RefundedPayment {},
    has_refunded_payment:         bool                = false,
    game:                         Game                = Game {},
    has_game:                     bool                = false,
    forum_topic_created:          ForumTopicCreated   = ForumTopicCreated {},
    has_forum_topic_created:      bool                = false,
    forum_topic_edited:           ForumTopicEdited    = ForumTopicEdited {},
    has_forum_topic_edited:       bool                = false,
    forum_topic_closed:           bool                = false,
    forum_topic_reopened:         bool                = false,
    general_forum_topic_hidden:   bool                = false,
    general_forum_topic_unhidden: bool                = false,
    has_inline_keyboard:          bool                = false,
}

fn message_kind(message: Message&) -> MessageKind {
    if message.has_game { return MessageKind.Game; }
    if message.has_invoice { return MessageKind.Invoice; }
    if message.text.len > 0 { return MessageKind.Text; }
    if message.photo_count > 0 { return MessageKind.Photo; }
    if message.has_animation { return MessageKind.Animation; }
    if message.has_video { return MessageKind.Video; }
    if message.has_audio { return MessageKind.Audio; }
    if message.has_voice { return MessageKind.Voice; }
    if message.has_document { return MessageKind.Document; }
    if message.has_sticker { return MessageKind.Sticker; }
    if message.has_video_note { return MessageKind.VideoNote; }
    if message.has_contact { return MessageKind.Contact; }
    if message.has_location { return MessageKind.Location; }
    if message.has_venue { return MessageKind.Venue; }
    if message.has_poll { return MessageKind.Poll; }
    if message.has_dice { return MessageKind.Dice; }
    if message.new_chat_member_count > 0 ||
       message.left_chat_member_id != 0 ||
       message.new_chat_title.len > 0 ||
       message.has_new_chat_photo || message.delete_chat_photo ||
       message.group_chat_created || message.supergroup_chat_created ||
       message.channel_chat_created || message.pinned_message_id != 0 {
        return MessageKind.Service;
    }
    return MessageKind.Unknown;
}

fn message_kind_name(kind: MessageKind) -> u8[:] {
    return match kind {
        Text => "text",
        Photo => "photo",
        Video => "video",
        Animation => "animation",
        Audio => "audio",
        Voice => "voice",
        Document => "document",
        Sticker => "sticker",
        VideoNote => "video-note",
        Contact => "contact",
        Location => "location",
        Venue => "venue",
        Poll => "poll",
        Dice => "dice",
        Game => "game",
        Invoice => "invoice",
        Service => "service",
        _ => "unknown",
    };
}

fn message_reply(message: Message&) -> ReplyMessage, bool {
    if message.reply_count > 0 {
        return message.reply_chain[0], true;
    }
    return ReplyMessage {}, false;
}

fn reply_message_kind(reply: ReplyMessage&) -> MessageKind {
    if reply.has_game { return MessageKind.Game; }
    if reply.has_invoice { return MessageKind.Invoice; }
    if reply.text.len > 0 { return MessageKind.Text; }
    if reply.photo_count > 0 { return MessageKind.Photo; }
    if reply.has_animation { return MessageKind.Animation; }
    if reply.has_video { return MessageKind.Video; }
    if reply.has_audio { return MessageKind.Audio; }
    if reply.has_voice { return MessageKind.Voice; }
    if reply.has_document { return MessageKind.Document; }
    if reply.has_sticker { return MessageKind.Sticker; }
    if reply.has_video_note { return MessageKind.VideoNote; }
    if reply.has_contact { return MessageKind.Contact; }
    if reply.has_location { return MessageKind.Location; }
    if reply.has_venue { return MessageKind.Venue; }
    if reply.has_poll { return MessageKind.Poll; }
    if reply.has_dice { return MessageKind.Dice; }
    return MessageKind.Unknown;
}

fn message_command(message: Message&) -> u8[>..], u8[>..], bool {
    var command: u8[>..] = [];
    var args:    u8[>..] = [];
    if message.text.len == 0 || message.text[0] != '/' {
        return command, args, false;
    }
    var end: i64 = 1;
    while end < message.text.len {
        let byte = message.text[end];
        if byte == ' ' || byte == '\n' || byte == '\t' { break; }
        end += 1;
    }
    var name_end = end;
    for i in 1..end {
        if message.text[i] == '@' {
            name_end = i;
            break;
        }
    }
    if name_end <= 1 { return command, args, false; }
    for i in 1..name_end {
        var byte = message.text[i];
        if byte >= 'A' && byte <= 'Z' { byte += 32; }
        command.push(byte);
    }
    var start = end;
    while start < message.text.len &&
          (message.text[start] == ' ' || message.text[start] == '\t') {
        start += 1;
    }
    if start < message.text.len {
        args.append(message.text[start..]);
    }
    return command, args, true;
}

fn message_is_command(message: Message&, wanted: u8[:]) -> bool {
    let command, _, ok = message_command(message);
    return ok && command == wanted;
}
