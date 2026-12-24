import json;
import os;
import std;

namespace goosegram;

fn send_media(bot: Bot&, method: u8[:], field: u8[:], chat: ChatId,
              media: u8[:], options: MediaOptions)
    -> Message, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_str(params, field, media);
    params_media_options(params, options);
    return call_message_params(bot, method, params);
}

fn send_media_upload(bot: Bot&, method: u8[:], field: u8[:],
                     chat: ChatId, filename: u8[:],
                     data: const u8[:], options: MediaOptions)
    -> Message, TgError {
    var multipart = multipart_new();
    multipart_chat(multipart, "chat_id", chat);
    multipart_media_options(multipart, options);
    multipart_file(multipart, field, filename,
                   mime_from_filename(filename), data);
    return call_multipart_message(bot, method, multipart);
}

fn filename_base(path: u8[:]) -> u8[>..] {
    var out:   u8[>..] = [];
    var start: i64     = 0;
    for i in path.len {
        if path[i] == '/' || path[i] == '\\' {
            start = i + 1;
        }
    }
    out.append(path[start..]);
    if out.len == 0 {
        out.append("file");
    }
    return out;
}

fn send_media_file(bot: Bot&, method: u8[:], field: u8[:],
                   chat: ChatId, path: u8[:], options: MediaOptions)
    -> Message, TgError {
    var data: u8[>..] = [];
    if !read_file(path, data) {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "media file cannot be read");
        bot_set_error(bot, failed);
        return Message {}, failed;
    }
    let filename = filename_base(path);
    return send_media_upload(bot, method, field, chat, filename,
                             data, options);
}

fn send_photo(bot: Bot&, chat: ChatId, photo: u8[:],
              options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media(bot, "sendPhoto", "photo", chat, photo,
                      options);
}

fn send_photo_upload(bot: Bot&, chat: ChatId, filename: u8[:],
                     data: const u8[:],
                     options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media_upload(bot, "sendPhoto", "photo", chat,
                             filename, data, options);
}

fn send_photo_file(bot: Bot&, chat: ChatId, path: u8[:],
                   options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media_file(bot, "sendPhoto", "photo", chat, path,
                           options);
}

fn send_video(bot: Bot&, chat: ChatId, video: u8[:],
              options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media(bot, "sendVideo", "video", chat, video,
                      options);
}

fn send_video_upload(bot: Bot&, chat: ChatId, filename: u8[:],
                     data: const u8[:],
                     options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media_upload(bot, "sendVideo", "video", chat,
                             filename, data, options);
}

fn send_video_file(bot: Bot&, chat: ChatId, path: u8[:],
                   options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media_file(bot, "sendVideo", "video", chat, path,
                           options);
}

fn send_animation(bot: Bot&, chat: ChatId, animation: u8[:],
                  options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media(bot, "sendAnimation", "animation", chat,
                      animation, options);
}

fn send_animation_upload(bot: Bot&, chat: ChatId, filename: u8[:],
                         data: const u8[:],
                         options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media_upload(bot, "sendAnimation", "animation",
                             chat, filename, data, options);
}

fn send_animation_file(bot: Bot&, chat: ChatId, path: u8[:],
                       options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media_file(bot, "sendAnimation", "animation", chat,
                           path, options);
}

fn send_audio(bot: Bot&, chat: ChatId, audio: u8[:],
              options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media(bot, "sendAudio", "audio", chat, audio,
                      options);
}

fn send_audio_upload(bot: Bot&, chat: ChatId, filename: u8[:],
                     data: const u8[:],
                     options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media_upload(bot, "sendAudio", "audio", chat,
                             filename, data, options);
}

fn send_audio_file(bot: Bot&, chat: ChatId, path: u8[:],
                   options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media_file(bot, "sendAudio", "audio", chat, path,
                           options);
}

fn send_voice(bot: Bot&, chat: ChatId, voice: u8[:],
              options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media(bot, "sendVoice", "voice", chat, voice,
                      options);
}

fn send_voice_upload(bot: Bot&, chat: ChatId, filename: u8[:],
                     data: const u8[:],
                     options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media_upload(bot, "sendVoice", "voice", chat,
                             filename, data, options);
}

fn send_voice_file(bot: Bot&, chat: ChatId, path: u8[:],
                   options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media_file(bot, "sendVoice", "voice", chat, path,
                           options);
}

fn send_document(bot: Bot&, chat: ChatId, document: u8[:],
                 options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media(bot, "sendDocument", "document", chat,
                      document, options);
}

fn send_document_upload(bot: Bot&, chat: ChatId, filename: u8[:],
                        data: const u8[:],
                        options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media_upload(bot, "sendDocument", "document", chat,
                             filename, data, options);
}

fn send_document_file(bot: Bot&, chat: ChatId, path: u8[:],
                      options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media_file(bot, "sendDocument", "document", chat,
                           path, options);
}

fn send_sticker(bot: Bot&, chat: ChatId, sticker: u8[:],
                options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_str(params, "sticker", sticker);
    param_int_if(params, "message_thread_id",
                 options.message_thread_id);
    if options.reply_to_message_id != 0 {
        var reply: u8[>..] = [];
        reply.append("{\"message_id\":");
        format(reply, options.reply_to_message_id);
        reply.append("}");
        param_raw(params, "reply_parameters", reply);
    }
    param_bool_if(params, "disable_notification",
                  options.disable_notification);
    param_bool_if(params, "protect_content", options.protect_content);
    param_raw_if(params, "reply_markup", options.reply_markup);
    return call_message_params(bot, "sendSticker", params);
}

fn send_sticker_upload(bot: Bot&, chat: ChatId, filename: u8[:],
                       data: const u8[:],
                       options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    var multipart = multipart_new();
    multipart_chat(multipart, "chat_id", chat);
    multipart_int_if(multipart, "message_thread_id",
                     options.message_thread_id);
    multipart_bool_if(multipart, "disable_notification",
                      options.disable_notification);
    multipart_bool_if(multipart, "protect_content",
                      options.protect_content);
    multipart_field_if(multipart, "reply_markup",
                       options.reply_markup);
    multipart_file(multipart, "sticker", filename,
                   mime_from_filename(filename), data);
    return call_multipart_message(bot, "sendSticker", multipart);
}

fn send_sticker_file(bot: Bot&, chat: ChatId, path: u8[:],
                     options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    var data: u8[>..] = [];
    if !read_file(path, data) {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "sticker file cannot be read");
        bot_set_error(bot, failed);
        return Message {}, failed;
    }
    let filename = filename_base(path);
    return send_sticker_upload(bot, chat, filename, data, options);
}

fn send_video_note(bot: Bot&, chat: ChatId, video_note: u8[:],
                   options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media(bot, "sendVideoNote", "video_note", chat,
                      video_note, options);
}

fn send_video_note_upload(bot: Bot&, chat: ChatId, filename: u8[:],
                          data: const u8[:],
                          options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media_upload(bot, "sendVideoNote", "video_note",
                             chat, filename, data, options);
}

fn send_video_note_file(bot: Bot&, chat: ChatId, path: u8[:],
                        options: MediaOptions = MediaOptions {})
    -> Message, TgError {
    return send_media_file(bot, "sendVideoNote", "video_note", chat,
                           path, options);
}

fn send_media_group(bot: Bot&, chat: ChatId, media: InputMedia[:],
                    options: MediaOptions = MediaOptions {})
    -> Message[>..], TgError {
    var messages: Message[>..] = [];
    if media.len < 2 || media.len > 10 {
        let failed = tg_error(
            ErrorKind.InvalidArgument,
            "media group needs between 2 and 10 items");
        bot_set_error(bot, failed);
        return messages, failed;
    }
    var list: u8[>..] = [];
    list.append("[");
    for i in media.len {
        if i > 0 { list.append(","); }
        input_media_json(list, media[i]);
    }
    list.append("]");
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_raw(params, "media", list);
    param_int_if(params, "message_thread_id",
                 options.message_thread_id);
    if options.reply_to_message_id != 0 {
        var reply: u8[>..] = [];
        reply.append("{\"message_id\":");
        format(reply, options.reply_to_message_id);
        reply.append("}");
        param_raw(params, "reply_parameters", reply);
    }
    param_bool_if(params, "disable_notification",
                  options.disable_notification);
    param_bool_if(params, "protect_content", options.protect_content);
    let result, error = call_params(bot, "sendMediaGroup", params);
    if !error_is_none(error) { return messages, error; }
    let parsed_messages, parsed = parse_messages(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a message list result");
        bot_set_error(bot, protocol);
        return messages, protocol;
    }
    return parsed_messages, no_error();
}

fn edit_message_media(bot: Bot&, chat: ChatId, message_id: i64,
                      media: InputMedia, markup_json: u8[:] = "")
    -> Message, TgError {
    var media_json: u8[>..] = [];
    input_media_json(media_json, media);
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int(params, "message_id", message_id);
    param_raw(params, "media", media_json);
    param_raw_if(params, "reply_markup", markup_json);
    return call_message_params(bot, "editMessageMedia", params);
}

fn get_user_profile_photos(bot: Bot&, user_id: i64,
                           offset: i64 = 0, limit: i64 = 0)
    -> i64, PhotoSize[>..], TgError {
    var photos: PhotoSize[>..] = [];
    var params = params_new();
    param_int(params, "user_id", user_id);
    param_int_if(params, "offset", offset);
    param_int_if(params, "limit", limit);
    let result, error =
        call_params(bot, "getUserProfilePhotos", params);
    if !error_is_none(error) { return 0, photos, error; }
    var doc:     json::Node[>..] = [];
    var decoded: u8[>..]         = [];
    let root, parse_error = json::parse(result, doc, decoded);
    if parse_error.len > 0 || !root {
        let protocol = tg_error(
            ErrorKind.Protocol, "expected profile photos result");
        bot_set_error(bot, protocol);
        return 0, photos, protocol;
    }
    let total = node_int(root, "total_count");
    let photo_sets = json::member(root, "photos");
    if photo_sets {
        var set = photo_sets.first;
        while set {
            var child = set.first;
            while child {
                photos.push(parse_photo_node(child));
                child .= child.next;
            }
            set .= set.next;
        }
    }
    return total, photos, no_error();
}
