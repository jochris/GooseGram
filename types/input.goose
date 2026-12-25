import json;

namespace goosegram;

struct ChatId {
    id:       i64      = 0,
    username: u8[..64] = "",
}

fn chat_id(id: i64) -> ChatId {
    return ChatId { id: id, .. };
}

fn chat_username(username: u8[:]) -> ChatId {
    var result = ChatId {};
    if username.len > 0 && username[0] == '@' {
        result.username = trunc_str(username, 64);
    } else {
        var with_at: u8[>..] = [];
        with_at.append("@");
        with_at.append(username);
        result.username = trunc_str(with_at, 64);
    }
    return result;
}

fn chat_id_is_valid(chat: ChatId) -> bool {
    return chat.id != 0 || chat.username.len > 1;
}

fn chat_id_json(out: u8[>..]&, chat: ChatId) {
    if chat.username.len > 0 {
        json::format_string(out, chat.username);
    } else {
        json::format_int(out, chat.id);
    }
}

struct SendOptions {
    parse_mode:                  u8[..16]   = "",
    message_thread_id:           i64        = 0,
    reply_to_message_id:         i64        = 0,
    allow_sending_without_reply: bool       = false,
    disable_notification:        bool       = false,
    protect_content:             bool       = false,
    disable_web_page_preview:    bool       = false,
    reply_markup:                u8[..8192] = "",
}

fn send_options_html() -> SendOptions {
    var options = SendOptions {};
    options.parse_mode = "HTML";
    return options;
}

fn send_options_markdown() -> SendOptions {
    var options = SendOptions {};
    options.parse_mode = "MarkdownV2";
    return options;
}

fn options_with_markup(options: SendOptions,
                       markup_json: u8[:]) -> SendOptions {
    var out = options;
    out.reply_markup = trunc_str(markup_json, 8192);
    return out;
}

struct MediaOptions {
    caption:                     u8[..1024] = "",
    parse_mode:                  u8[..16]   = "",
    message_thread_id:           i64        = 0,
    reply_to_message_id:         i64        = 0,
    allow_sending_without_reply: bool       = false,
    disable_notification:        bool       = false,
    protect_content:             bool       = false,
    has_spoiler:                 bool       = false,
    duration:                    i64        = 0,
    width:                       i64        = 0,
    height:                      i64        = 0,
    performer:                   u8[..256]  = "",
    title:                       u8[..256]  = "",
    supports_streaming:          bool       = false,
    thumbnail:                   u8[..256]  = "",
    reply_markup:                u8[..8192] = "",
}

fn media_options_caption(caption: u8[:]) -> MediaOptions {
    var options = MediaOptions {};
    options.caption = trunc_str(caption, 1024);
    return options;
}

fn media_options_with_markup(options: MediaOptions,
                             markup_json: u8[:]) -> MediaOptions {
    var out = options;
    out.reply_markup = trunc_str(markup_json, 8192);
    return out;
}

enum ChatAction {
    Typing,
    UploadPhoto,
    RecordVideo,
    UploadVideo,
    RecordVoice,
    UploadVoice,
    UploadDocument,
    ChooseSticker,
    FindLocation,
    RecordVideoNote,
    UploadVideoNote,
}

fn chat_action_name(action: ChatAction) -> u8[:] {
    return match action {
        Typing => "typing",
        UploadPhoto => "upload_photo",
        RecordVideo => "record_video",
        UploadVideo => "upload_video",
        RecordVoice => "record_voice",
        UploadVoice => "upload_voice",
        UploadDocument => "upload_document",
        ChooseSticker => "choose_sticker",
        FindLocation => "find_location",
        RecordVideoNote => "record_video_note",
        UploadVideoNote => "upload_video_note",
    };
}

struct InputMedia {
    kind:                     u8[..16]   = "photo",
    media:                    u8[..512]  = "",
    caption:                  u8[..1024] = "",
    parse_mode:               u8[..16]   = "",
    caption_entities:         u8[..8192] = "",
    show_caption_above_media: bool       = false,
    has_spoiler:              bool       = false,
    width:                    i64        = 0,
    height:                   i64        = 0,
    duration:                 i64        = 0,
    supports_streaming:       bool       = false,
    start_timestamp:          i64        = 0,
    performer:                u8[..256]  = "",
    title:                    u8[..256]  = "",
    thumbnail:                u8[..512]  = "",
    upload_path:              u8[..512]  = "",
    upload_filename:          u8[..256]  = "",
    thumbnail_path:           u8[..512]  = "",
    has_upload_data:          bool       = false,
}

struct InputMediaUpload {
    media:    InputMedia = InputMedia {},
    filename: u8[..256]  = "",
    data:     u8[>..]    = [],
}

fn input_media_upload(media: InputMedia, filename: u8[:],
                      data: const u8[:]) -> InputMediaUpload {
    var upload = InputMediaUpload {};
    upload.media = media;
    upload.media.has_upload_data = true;
    upload.filename = trunc_str(filename, 256);
    upload.data.append(data);
    return upload;
}

struct MediaGroupUploads {
    media:     InputMedia[..10] = [InputMedia {}; 10],
    filenames: u8[..256][..10]  = [""; 10],
    starts:    i64[..10]        = [0; 10],
    lengths:   i64[..10]        = [0; 10],
    count:     i64              = 0,
    data:      u8[>..]          = [],
}

fn media_group_uploads_new() -> MediaGroupUploads {
    return MediaGroupUploads {};
}

fn media_group_uploads_add(uploads: MediaGroupUploads&,
                           media: InputMedia, filename: u8[:],
                           data: const u8[:]) -> bool {
    if uploads.count >= 10 { return false; }
    var item = media;
    if data.len > 0 { item.has_upload_data = true; }
    uploads.media[uploads.count] = item;
    uploads.filenames[uploads.count] = trunc_str(filename, 256);
    uploads.starts[uploads.count] = uploads.data.len;
    uploads.lengths[uploads.count] = data.len;
    uploads.data.append(data);
    uploads.count += 1;
    return true;
}

fn media_group_uploads_add_item(uploads: MediaGroupUploads&,
                                upload: InputMediaUpload&) -> bool {
    return media_group_uploads_add(uploads, upload.media,
                                   upload.filename, upload.data);
}

fn media_group_uploads_add_photo(uploads: MediaGroupUploads&,
                                 filename: u8[:],
                                 data:     const u8[:],
                                 caption: u8[:] = "") -> bool {
    return media_group_uploads_add(
        uploads, input_photo("", caption), filename, data);
}

fn media_group_uploads_add_video(uploads: MediaGroupUploads&,
                                 filename: u8[:],
                                 data:     const u8[:],
                                 caption: u8[:] = "") -> bool {
    return media_group_uploads_add(
        uploads, input_video("", caption), filename, data);
}

fn media_group_uploads_add_audio(uploads: MediaGroupUploads&,
                                 filename: u8[:],
                                 data:     const u8[:],
                                 caption: u8[:] = "") -> bool {
    return media_group_uploads_add(
        uploads, input_audio("", caption), filename, data);
}

fn media_group_uploads_add_document(uploads: MediaGroupUploads&,
                                    filename: u8[:],
                                    data:     const u8[:],
                                    caption: u8[:] = "") -> bool {
    return media_group_uploads_add(
        uploads, input_document("", caption), filename, data);
}

fn input_photo(media: u8[:], caption: u8[:] = "") -> InputMedia {
    var item = InputMedia {};
    item.kind = "photo";
    item.media = trunc_str(media, 512);
    item.caption = trunc_str(caption, 1024);
    return item;
}

fn input_video(media: u8[:], caption: u8[:] = "") -> InputMedia {
    var item = input_photo(media, caption);
    item.kind = "video";
    return item;
}

fn input_audio(media: u8[:], caption: u8[:] = "") -> InputMedia {
    var item = input_photo(media, caption);
    item.kind = "audio";
    return item;
}

fn input_document(media: u8[:], caption: u8[:] = "") -> InputMedia {
    var item = input_photo(media, caption);
    item.kind = "document";
    return item;
}

fn input_media_file(kind: u8[:], path: u8[:],
                    caption: u8[:] = "") -> InputMedia {
    var item = InputMedia {};
    item.kind = trunc_str(kind, 16);
    item.upload_path = trunc_str(path, 512);
    item.caption = trunc_str(caption, 1024);
    return item;
}

fn input_photo_file(path: u8[:], caption: u8[:] = "")
    -> InputMedia {
    return input_media_file("photo", path, caption);
}

fn input_video_file(path: u8[:], caption: u8[:] = "")
    -> InputMedia {
    return input_media_file("video", path, caption);
}

fn input_audio_file(path: u8[:], caption: u8[:] = "")
    -> InputMedia {
    return input_media_file("audio", path, caption);
}

fn input_document_file(path: u8[:], caption: u8[:] = "")
    -> InputMedia {
    return input_media_file("document", path, caption);
}

fn input_photo_upload(filename: u8[:], data: const u8[:],
                      caption: u8[:] = "") -> InputMediaUpload {
    return input_media_upload(input_photo("", caption), filename,
                              data);
}

fn input_video_upload(filename: u8[:], data: const u8[:],
                      caption: u8[:] = "") -> InputMediaUpload {
    return input_media_upload(input_video("", caption), filename,
                              data);
}

fn input_audio_upload(filename: u8[:], data: const u8[:],
                      caption: u8[:] = "") -> InputMediaUpload {
    return input_media_upload(input_audio("", caption), filename,
                              data);
}

fn input_document_upload(filename: u8[:], data: const u8[:],
                         caption: u8[:] = "")
    -> InputMediaUpload {
    return input_media_upload(input_document("", caption), filename,
                              data);
}

fn input_media_json(out: u8[>..]&, item: InputMedia) {
    out.append("{");
    json::format_key(out, "type");
    json::format_string(out, item.kind);
    out.append(",");
    json::format_key(out, "media");
    json::format_string(out, item.media);
    if item.thumbnail.len > 0 && item.kind != "photo" {
        out.append(",");
        json::format_key(out, "thumbnail");
        json::format_string(out, item.thumbnail);
    }
    if item.caption.len > 0 {
        out.append(",");
        json::format_key(out, "caption");
        json::format_string(out, item.caption);
    }
    if item.parse_mode.len > 0 {
        out.append(",");
        json::format_key(out, "parse_mode");
        json::format_string(out, item.parse_mode);
    }
    if item.caption_entities.len > 0 {
        out.append(",");
        json::format_key(out, "caption_entities");
        out.append(item.caption_entities);
    }
    if item.show_caption_above_media {
        out.append(",");
        json::format_key(out, "show_caption_above_media");
        json::format_bool(out, true);
    }
    if item.has_spoiler &&
       (item.kind == "photo" || item.kind == "video") {
        out.append(",");
        json::format_key(out, "has_spoiler");
        json::format_bool(out, true);
    }
    if item.kind == "video" {
        if item.width > 0 {
            out.append(",");
            json::format_key(out, "width");
            json::format_int(out, item.width);
        }
        if item.height > 0 {
            out.append(",");
            json::format_key(out, "height");
            json::format_int(out, item.height);
        }
        if item.duration > 0 {
            out.append(",");
            json::format_key(out, "duration");
            json::format_int(out, item.duration);
        }
        if item.supports_streaming {
            out.append(",");
            json::format_key(out, "supports_streaming");
            json::format_bool(out, true);
        }
        if item.start_timestamp > 0 {
            out.append(",");
            json::format_key(out, "start_timestamp");
            json::format_int(out, item.start_timestamp);
        }
    }
    if item.kind == "audio" {
        if item.duration > 0 {
            out.append(",");
            json::format_key(out, "duration");
            json::format_int(out, item.duration);
        }
        if item.performer.len > 0 {
            out.append(",");
            json::format_key(out, "performer");
            json::format_string(out, item.performer);
        }
        if item.title.len > 0 {
            out.append(",");
            json::format_key(out, "title");
            json::format_string(out, item.title);
        }
    }
    out.append("}");
}

struct BotCommand {
    command:     u8[..32]  = "",
    description: u8[..256] = "",
}

fn bot_command(command: u8[:], description: u8[:]) -> BotCommand {
    var result = BotCommand {};
    var name = command;
    if name.len > 0 && name[0] == '/' {
        name = name[1..];
    }
    result.command = trunc_str(name, 32);
    result.description = trunc_str(description, 256);
    return result;
}

struct GetUpdatesOptions {
    offset:          i64       = 0,
    limit:           i64       = 100,
    timeout_s:       i64       = -1,
    allowed_updates: u8[..512] = "",
}

struct WebhookOptions {
    url:                  u8[..512] = "",
    certificate_path:     u8[..512] = "",
    ip_address:           u8[..64]  = "",
    max_connections:      i64       = 0,
    allowed_updates:      u8[..512] = "",
    drop_pending_updates: bool      = false,
    secret_token:         u8[..256] = "",
}

struct WebhookInfo {
    url:                             u8[..512] = "",
    has_custom_certificate:          bool      = false,
    pending_update_count:            i64       = 0,
    ip_address:                      u8[..64]  = "",
    last_error_date:                 i64       = 0,
    last_error_message:              u8[..512] = "",
    last_synchronization_error_date: i64       = 0,
    max_connections:                 i64       = 0,
    allowed_updates:                 u8[..512] = "",
}

struct PollOptions {
    is_anonymous:            bool       = true,
    type_name:               u8[..16]   = "",
    allows_multiple_answers: bool       = false,
    correct_option_id:       i64        = -1,
    explanation:             u8[..512]  = "",
    explanation_parse_mode:  u8[..16]   = "",
    open_period:             i64        = 0,
    close_date:              i64        = 0,
    is_closed:               bool       = false,
    message_thread_id:       i64        = 0,
    reply_to_message_id:     i64        = 0,
    disable_notification:    bool       = false,
    protect_content:         bool       = false,
    reply_markup:            u8[..8192] = "",
}

struct RestrictOptions {
    until_date:                       i64  = 0,
    use_independent_chat_permissions: bool = false,
}

struct PromoteOptions {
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

struct InviteLinkOptions {
    name:                 u8[..64] = "",
    expire_date:          i64      = 0,
    member_limit:         i64      = 0,
    creates_join_request: bool     = false,
}
