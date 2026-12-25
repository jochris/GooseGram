import json;
import os;
import std;

namespace goosegram;

fn media_group_error(bot: Bot&, message: u8[:])
    -> Message[>..], TgError {
    var messages: Message[>..] = [];
    let failed = tg_error(ErrorKind.InvalidArgument, message);
    bot_set_error(bot, failed);
    return messages, failed;
}

fn media_group_validate(media: InputMedia[:]) -> u8[:] {
    if media.len < 2 || media.len > 10 {
        return "media group needs between 2 and 10 items";
    }
    var has_photo_or_video = false;
    var has_audio = false;
    var has_document = false;
    for i in media.len {
        let item = media[i];
        if item.kind == "photo" || item.kind == "video" {
            has_photo_or_video = true;
        } else if item.kind == "audio" {
            has_audio = true;
        } else if item.kind == "document" {
            has_document = true;
        } else {
            return "media group items must be photo, video, audio or document";
        }
        if item.media.len == 0 && item.upload_path.len == 0 &&
           !item.has_upload_data {
            return "media group item has no media";
        }
    }
    if has_audio && (has_photo_or_video || has_document) {
        return "audio can only be grouped with audio";
    }
    if has_document && (has_photo_or_video || has_audio) {
        return "documents can only be grouped with documents";
    }
    return "";
}

fn media_group_attach_name(prefix: u8[:], index: i64) -> u8[>..] {
    var name: u8[>..] = [];
    name.append(prefix);
    format(name, index);
    return name;
}

fn media_group_default_filename(item: InputMedia,
                                index: i64) -> u8[>..] {
    var name: u8[>..] = [];
    name.append(item.kind);
    format(name, index);
    if item.kind == "photo" {
        name.append(".jpg");
    } else if item.kind == "video" {
        name.append(".mp4");
    } else if item.kind == "audio" {
        name.append(".mp3");
    } else {
        name.append(".bin");
    }
    return name;
}

fn media_group_prepared(media: InputMedia[:]) -> InputMedia[>..] {
    var prepared: InputMedia[>..] = [];
    for i in media.len {
        var item = media[i];
        if item.upload_path.len > 0 || item.has_upload_data {
            var attach: u8[>..] = [];
            attach.append("attach://");
            attach.append(media_group_attach_name("media", i));
            item.media = trunc_str(attach, 512);
        }
        if item.thumbnail_path.len > 0 {
            var thumb_attach: u8[>..] = [];
            thumb_attach.append("attach://");
            thumb_attach.append(media_group_attach_name("thumb", i));
            item.thumbnail = trunc_str(thumb_attach, 512);
        }
        prepared.push(item);
    }
    return prepared;
}

fn media_group_list_json(media: InputMedia[:]) -> u8[>..] {
    var list: u8[>..] = [];
    list.append("[");
    for i in media.len {
        if i > 0 { list.append(","); }
        input_media_json(list, media[i]);
    }
    list.append("]");
    return list;
}

fn media_group_needs_upload(media: InputMedia[:]) -> bool {
    for i in media.len {
        if media[i].upload_path.len > 0 ||
           media[i].thumbnail_path.len > 0 ||
           media[i].has_upload_data {
            return true;
        }
    }
    return false;
}

fn media_group_reply_json(options: MediaOptions) -> u8[>..] {
    var reply: u8[>..] = [];
    if options.reply_to_message_id == 0 { return reply; }
    reply.append("{\"message_id\":");
    format(reply, options.reply_to_message_id);
    if options.allow_sending_without_reply {
        reply.append(",\"allow_sending_without_reply\":true");
    }
    reply.append("}");
    return reply;
}

fn send_media_group_internal(bot: Bot&, chat: ChatId,
                             media:   InputMedia[:],
                             uploads: MediaGroupUploads&,
                             options: MediaOptions)
    -> Message[>..], TgError {
    let invalid = media_group_validate(media);
    if invalid.len > 0 {
        var invalid_messages: Message[>..] = [];
        let failed = tg_error(ErrorKind.InvalidArgument, invalid);
        bot_set_error(bot, failed);
        return invalid_messages, failed;
    }
    let prepared = media_group_prepared(media);
    let list = media_group_list_json(prepared);
    if !media_group_needs_upload(media) {
        var params = params_new();
        param_chat(params, "chat_id", chat);
        param_raw(params, "media", list);
        param_int_if(params, "message_thread_id",
                     options.message_thread_id);
        let reply = media_group_reply_json(options);
        param_raw_if(params, "reply_parameters", reply);
        param_bool_if(params, "disable_notification",
                      options.disable_notification);
        param_bool_if(params, "protect_content",
                      options.protect_content);
        let result, error = call_params(bot, "sendMediaGroup",
                                        params);
        if !error_is_none(error) {
            var messages: Message[>..] = [];
            return messages, error;
        }
        let parsed_messages, parsed = parse_messages(result);
        if !parsed {
            var messages: Message[>..] = [];
            let protocol = tg_error(
                ErrorKind.Protocol,
                "expected a message list result");
            bot_set_error(bot, protocol);
            return messages, protocol;
        }
        return parsed_messages, no_error();
    }
    var multipart = multipart_new();
    multipart_chat(multipart, "chat_id", chat);
    multipart_field(multipart, "media", list);
    multipart_int_if(multipart, "message_thread_id",
                     options.message_thread_id);
    let reply = media_group_reply_json(options);
    multipart_field_if(multipart, "reply_parameters", reply);
    multipart_bool_if(multipart, "disable_notification",
                      options.disable_notification);
    multipart_bool_if(multipart, "protect_content",
                      options.protect_content);
    for i in media.len {
        let item = media[i];
        if item.upload_path.len > 0 || item.has_upload_data {
            var data:     u8[>..] = [];
            var filename: u8[>..] = [];
            if i < uploads.count && uploads.lengths[i] > 0 {
                let start = uploads.starts[i];
                data.append(
                    uploads.data[start..start + uploads.lengths[i]]);
                filename.append(uploads.filenames[i]);
            } else if item.upload_path.len > 0 {
                if !read_file(item.upload_path, data) {
                    return media_group_error(
                        bot, "media group file cannot be read");
                }
                filename.append(filename_base(item.upload_path));
            }
            if item.upload_filename.len > 0 {
                filename = [];
                filename.append(item.upload_filename);
            }
            if filename.len == 0 {
                filename = media_group_default_filename(item, i);
            }
            let field = media_group_attach_name("media", i);
            multipart_file(multipart, field, filename,
                           mime_from_filename(filename), data);
        }
        if item.thumbnail_path.len > 0 {
            var thumb_data: u8[>..] = [];
            if !read_file(item.thumbnail_path, thumb_data) {
                return media_group_error(
                    bot, "media group thumbnail cannot be read");
            }
            let thumb_field = media_group_attach_name("thumb", i);
            let thumb_name = filename_base(item.thumbnail_path);
            multipart_file(multipart, thumb_field, thumb_name,
                           mime_from_filename(thumb_name),
                           thumb_data);
        }
    }
    let result, error = call_multipart(bot, "sendMediaGroup",
                                       multipart);
    if !error_is_none(error) {
        var messages: Message[>..] = [];
        return messages, error;
    }
    let parsed_messages, parsed = parse_messages(result);
    if !parsed {
        var messages: Message[>..] = [];
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a message list result");
        bot_set_error(bot, protocol);
        return messages, protocol;
    }
    return parsed_messages, no_error();
}

fn send_media_group(bot: Bot&, chat: ChatId, media: InputMedia[:],
                    options: MediaOptions = MediaOptions {})
    -> Message[>..], TgError {
    var uploads = media_group_uploads_new();
    return send_media_group_internal(bot, chat, media, uploads,
                                     options);
}

fn send_media_group_uploads(bot: Bot&, chat: ChatId,
                            uploads: MediaGroupUploads&,
                            options: MediaOptions = MediaOptions {})
    -> Message[>..], TgError {
    return send_media_group_internal(
        bot, chat, uploads.media[..uploads.count], uploads, options);
}

fn send_media_group_files(bot: Bot&, chat: ChatId,
                          media: InputMedia[:],
                          options: MediaOptions = MediaOptions {})
    -> Message[>..], TgError {
    return send_media_group(bot, chat, media, options);
}

fn edit_message_media(bot: Bot&, chat: ChatId, message_id: i64,
                      media: InputMedia, markup_json: u8[:] = "")
    -> Message, TgError {
    if media.upload_path.len == 0 && media.thumbnail_path.len == 0 {
        var media_json: u8[>..] = [];
        input_media_json(media_json, media);
        var params = params_new();
        param_chat(params, "chat_id", chat);
        param_int(params, "message_id", message_id);
        param_raw(params, "media", media_json);
        param_raw_if(params, "reply_markup", markup_json);
        return call_message_params(bot, "editMessageMedia", params);
    }
    var prepared = media;
    if prepared.upload_path.len > 0 {
        prepared.media = "attach://media0";
    }
    if prepared.thumbnail_path.len > 0 {
        prepared.thumbnail = "attach://thumb0";
    }
    var media_json: u8[>..] = [];
    input_media_json(media_json, prepared);
    var multipart = multipart_new();
    multipart_chat(multipart, "chat_id", chat);
    multipart_int_if(multipart, "message_id", message_id);
    multipart_field(multipart, "media", media_json);
    multipart_field_if(multipart, "reply_markup", markup_json);
    if media.upload_path.len > 0 {
        var data: u8[>..] = [];
        if !read_file(media.upload_path, data) {
            let failed = tg_error(ErrorKind.InvalidArgument,
                                  "media file cannot be read");
            bot_set_error(bot, failed);
            return Message {}, failed;
        }
        var filename: u8[>..] = [];
        if media.upload_filename.len > 0 {
            filename.append(media.upload_filename);
        } else {
            filename.append(filename_base(media.upload_path));
        }
        multipart_file(multipart, "media0", filename,
                       mime_from_filename(filename), data);
    }
    if media.thumbnail_path.len > 0 {
        var thumb_data: u8[>..] = [];
        if !read_file(media.thumbnail_path, thumb_data) {
            let failed = tg_error(
                ErrorKind.InvalidArgument,
                "media thumbnail cannot be read");
            bot_set_error(bot, failed);
            return Message {}, failed;
        }
        let thumb_name = filename_base(media.thumbnail_path);
        multipart_file(multipart, "thumb0", thumb_name,
                       mime_from_filename(thumb_name), thumb_data);
    }
    return call_multipart_message(bot, "editMessageMedia",
                                  multipart);
}
