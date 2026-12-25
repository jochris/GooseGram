import json;

namespace goosegram;

struct InlineQueryResult {
    kind:                     u8[..32]   = "article",
    id:                       u8[..64]   = "",
    title:                    u8[..256]  = "",
    description:              u8[..512]  = "",
    message_text:             u8[..4096] = "",
    parse_mode:               u8[..16]   = "",
    url:                      u8[..512]  = "",
    hide_url:                 bool       = false,
    thumbnail_url:            u8[..512]  = "",
    thumbnail_width:          i64        = 0,
    thumbnail_height:         i64        = 0,
    thumbnail_mime_type:      u8[..64]   = "",
    reply_markup:             u8[..8192] = "",
    caption:                  u8[..1024] = "",
    caption_entities:         u8[..8192] = "",
    show_caption_above_media: bool       = false,
    photo_url:                u8[..512]  = "",
    photo_width:              i64        = 0,
    photo_height:             i64        = 0,
    gif_url:                  u8[..512]  = "",
    gif_width:                i64        = 0,
    gif_height:               i64        = 0,
    gif_duration:             i64        = 0,
    mpeg4_url:                u8[..512]  = "",
    mpeg4_width:              i64        = 0,
    mpeg4_height:             i64        = 0,
    mpeg4_duration:           i64        = 0,
    video_url:                u8[..512]  = "",
    mime_type:                u8[..64]   = "",
    video_width:              i64        = 0,
    video_height:             i64        = 0,
    video_duration:           i64        = 0,
    audio_url:                u8[..512]  = "",
    performer:                u8[..256]  = "",
    audio_duration:           i64        = 0,
    voice_url:                u8[..512]  = "",
    voice_duration:           i64        = 0,
    document_url:             u8[..512]  = "",
    file_id:                  u8[..256]  = "",
    game_short_name:          u8[..64]   = "",
    latitude:                 f64        = 0.0,
    longitude:                f64        = 0.0,
    has_location:             bool       = false,
    horizontal_accuracy:      f64        = 0.0,
    live_period:              i64        = 0,
    heading:                  i64        = 0,
    proximity_alert_radius:   i64        = 0,
    address:                  u8[..512]  = "",
    foursquare_id:            u8[..64]   = "",
    foursquare_type:          u8[..64]   = "",
    google_place_id:          u8[..128]  = "",
    google_place_type:        u8[..64]   = "",
    phone_number:             u8[..32]   = "",
    first_name:               u8[..128]  = "",
    last_name:                u8[..128]  = "",
    vcard:                    u8[..1024] = "",
    input_message_content:    u8[..8192] = "",
}

fn inline_result_new(kind: u8[:], id: u8[:]) -> InlineQueryResult {
    var result = InlineQueryResult {};
    result.kind = trunc_str(kind, 32);
    result.id = trunc_str(id, 64);
    return result;
}

fn inline_article(id: u8[:], title: u8[:], message_text: u8[:],
                  description: u8[:] = "") -> InlineQueryResult {
    var result = inline_result_new("article", id);
    result.title = trunc_str(title, 256);
    result.message_text = trunc_str(message_text, 4096);
    result.description = trunc_str(description, 512);
    return result;
}

fn inline_photo(id: u8[:], photo_url: u8[:],
                thumbnail_url: u8[:] = "",
                title: u8[:] = "") -> InlineQueryResult {
    var result = inline_result_new("photo", id);
    result.photo_url = trunc_str(photo_url, 512);
    result.thumbnail_url = trunc_str(thumbnail_url, 512);
    result.title = trunc_str(title, 256);
    return result;
}

fn inline_gif(id: u8[:], gif_url: u8[:],
              thumbnail_url: u8[:] = "",
              title: u8[:] = "") -> InlineQueryResult {
    var result = inline_result_new("gif", id);
    result.gif_url = trunc_str(gif_url, 512);
    result.thumbnail_url = trunc_str(thumbnail_url, 512);
    result.title = trunc_str(title, 256);
    return result;
}

fn inline_mpeg4_gif(id: u8[:], mpeg4_url: u8[:],
                    thumbnail_url: u8[:] = "",
                    title: u8[:] = "") -> InlineQueryResult {
    var result = inline_result_new("mpeg4_gif", id);
    result.mpeg4_url = trunc_str(mpeg4_url, 512);
    result.thumbnail_url = trunc_str(thumbnail_url, 512);
    result.title = trunc_str(title, 256);
    return result;
}

fn inline_video(id: u8[:], video_url: u8[:], mime_type: u8[:],
                thumbnail_url: u8[:], title: u8[:])
    -> InlineQueryResult {
    var result = inline_result_new("video", id);
    result.video_url = trunc_str(video_url, 512);
    result.mime_type = trunc_str(mime_type, 64);
    result.thumbnail_url = trunc_str(thumbnail_url, 512);
    result.title = trunc_str(title, 256);
    return result;
}

fn inline_audio(id: u8[:], audio_url: u8[:], title: u8[:])
    -> InlineQueryResult {
    var result = inline_result_new("audio", id);
    result.audio_url = trunc_str(audio_url, 512);
    result.title = trunc_str(title, 256);
    return result;
}

fn inline_voice(id: u8[:], voice_url: u8[:], title: u8[:])
    -> InlineQueryResult {
    var result = inline_result_new("voice", id);
    result.voice_url = trunc_str(voice_url, 512);
    result.title = trunc_str(title, 256);
    return result;
}

fn inline_document(id: u8[:], document_url: u8[:], title: u8[:],
                   mime_type: u8[:]) -> InlineQueryResult {
    var result = inline_result_new("document", id);
    result.document_url = trunc_str(document_url, 512);
    result.title = trunc_str(title, 256);
    result.mime_type = trunc_str(mime_type, 64);
    return result;
}

fn inline_location(id: u8[:], latitude: f64, longitude: f64,
                   title: u8[:]) -> InlineQueryResult {
    var result = inline_result_new("location", id);
    result.latitude = latitude;
    result.longitude = longitude;
    result.has_location = true;
    result.title = trunc_str(title, 256);
    return result;
}

fn inline_venue(id: u8[:], latitude: f64, longitude: f64,
                title: u8[:], address: u8[:]) -> InlineQueryResult {
    var result = inline_result_new("venue", id);
    result.latitude = latitude;
    result.longitude = longitude;
    result.has_location = true;
    result.title = trunc_str(title, 256);
    result.address = trunc_str(address, 512);
    return result;
}

fn inline_contact(id: u8[:], phone_number: u8[:],
                  first_name: u8[:],
                  last_name: u8[:] = "") -> InlineQueryResult {
    var result = inline_result_new("contact", id);
    result.phone_number = trunc_str(phone_number, 32);
    result.first_name = trunc_str(first_name, 128);
    result.last_name = trunc_str(last_name, 128);
    return result;
}

fn inline_game(id: u8[:], game_short_name: u8[:])
    -> InlineQueryResult {
    var result = inline_result_new("game", id);
    result.game_short_name = trunc_str(game_short_name, 64);
    return result;
}

fn inline_cached(id: u8[:], kind: u8[:], file_id: u8[:],
                 title: u8[:] = "") -> InlineQueryResult {
    var result = inline_result_new(kind, id);
    result.file_id = trunc_str(file_id, 256);
    result.title = trunc_str(title, 256);
    return result;
}

fn inline_cached_photo(id: u8[:], file_id: u8[:],
                       title: u8[:] = "") -> InlineQueryResult {
    return inline_cached(id, "photo", file_id, title);
}

fn inline_cached_gif(id: u8[:], file_id: u8[:],
                     title: u8[:] = "") -> InlineQueryResult {
    return inline_cached(id, "gif", file_id, title);
}

fn inline_cached_mpeg4_gif(id: u8[:], file_id: u8[:],
                           title: u8[:] = "")
    -> InlineQueryResult {
    return inline_cached(id, "mpeg4_gif", file_id, title);
}

fn inline_cached_video(id: u8[:], file_id: u8[:], title: u8[:])
    -> InlineQueryResult {
    return inline_cached(id, "video", file_id, title);
}

fn inline_cached_audio(id: u8[:], file_id: u8[:])
    -> InlineQueryResult {
    return inline_cached(id, "audio", file_id);
}

fn inline_cached_voice(id: u8[:], file_id: u8[:], title: u8[:])
    -> InlineQueryResult {
    return inline_cached(id, "voice", file_id, title);
}

fn inline_cached_document(id: u8[:], file_id: u8[:], title: u8[:])
    -> InlineQueryResult {
    return inline_cached(id, "document", file_id, title);
}

fn inline_cached_sticker(id: u8[:], file_id: u8[:])
    -> InlineQueryResult {
    return inline_cached(id, "sticker", file_id);
}

fn inline_sticker(id: u8[:], file_id: u8[:]) -> InlineQueryResult {
    return inline_cached_sticker(id, file_id);
}

fn inline_result_with_caption(result: InlineQueryResult,
                              caption: u8[:],
                              parse_mode: u8[:] = "")
    -> InlineQueryResult {
    var out = result;
    out.caption = trunc_str(caption, 1024);
    out.parse_mode = trunc_str(parse_mode, 16);
    return out;
}

fn inline_result_with_markup(result: InlineQueryResult,
                             markup_json: u8[:])
    -> InlineQueryResult {
    var out = result;
    out.reply_markup = trunc_str(markup_json, 8192);
    return out;
}

fn inline_result_with_text(result: InlineQueryResult,
                           message_text: u8[:],
                           parse_mode: u8[:] = "")
    -> InlineQueryResult {
    var out = result;
    out.message_text = trunc_str(message_text, 4096);
    out.parse_mode = trunc_str(parse_mode, 16);
    out.input_message_content = "";
    return out;
}

fn inline_result_with_content(result: InlineQueryResult,
                              content_json: u8[:])
    -> InlineQueryResult {
    var out = result;
    out.input_message_content = trunc_str(content_json, 8192);
    return out;
}

fn inline_location_content(latitude: f64, longitude: f64)
    -> u8[>..] {
    var params = params_new();
    param_float(params, "latitude", latitude);
    param_float(params, "longitude", longitude);
    return params_finish(params);
}

fn inline_venue_content(latitude: f64, longitude: f64,
                        title: u8[:], address: u8[:]) -> u8[>..] {
    var params = params_new();
    param_float(params, "latitude", latitude);
    param_float(params, "longitude", longitude);
    param_str(params, "title", title);
    param_str(params, "address", address);
    return params_finish(params);
}

fn inline_contact_content(phone_number: u8[:], first_name: u8[:],
                          last_name: u8[:] = "",
                          vcard: u8[:] = "") -> u8[>..] {
    var params = params_new();
    param_str(params, "phone_number", phone_number);
    param_str(params, "first_name", first_name);
    param_str_if(params, "last_name", last_name);
    param_str_if(params, "vcard", vcard);
    return params_finish(params);
}

fn inline_result_is_valid(result: InlineQueryResult) -> bool {
    if result.id.len == 0 { return false; }
    if result.kind == "article" {
        return result.title.len > 0 &&
               (result.message_text.len > 0 ||
                result.input_message_content.len > 0);
    }
    if result.kind == "photo" {
        return result.photo_url.len > 0 || result.file_id.len > 0;
    }
    if result.kind == "gif" {
        return result.gif_url.len > 0 || result.file_id.len > 0;
    }
    if result.kind == "mpeg4_gif" {
        return result.mpeg4_url.len > 0 || result.file_id.len > 0;
    }
    if result.kind == "video" {
        if result.file_id.len > 0 { return result.title.len > 0; }
        return result.video_url.len > 0 &&
               result.mime_type.len > 0 &&
               result.thumbnail_url.len > 0 && result.title.len > 0;
    }
    if result.kind == "audio" {
        if result.file_id.len > 0 { return true; }
        return result.audio_url.len > 0 && result.title.len > 0;
    }
    if result.kind == "voice" {
        return result.title.len > 0 &&
               (result.voice_url.len > 0 || result.file_id.len > 0);
    }
    if result.kind == "document" {
        if result.file_id.len > 0 { return result.title.len > 0; }
        return result.document_url.len > 0 &&
               result.title.len > 0 && result.mime_type.len > 0;
    }
    if result.kind == "location" {
        return result.has_location && result.title.len > 0;
    }
    if result.kind == "venue" {
        return result.has_location && result.title.len > 0 &&
               result.address.len > 0;
    }
    if result.kind == "contact" {
        return result.phone_number.len > 0 &&
               result.first_name.len > 0;
    }
    if result.kind == "game" {
        return result.game_short_name.len > 0;
    }
    if result.kind == "sticker" {
        return result.file_id.len > 0;
    }
    return false;
}

fn inline_content_json(params: Params&, result: InlineQueryResult) {
    if result.input_message_content.len > 0 {
        param_raw(params, "input_message_content",
                  result.input_message_content);
        return;
    }
    if result.message_text.len > 0 {
        var content = params_new();
        param_str(content, "message_text", result.message_text);
        param_str_if(content, "parse_mode", result.parse_mode);
        let content_json = params_finish(content);
        param_raw(params, "input_message_content", content_json);
    }
}

fn inline_caption_json(params: Params&, result: InlineQueryResult) {
    param_str_if(params, "caption", result.caption);
    if result.caption.len > 0 {
        param_str_if(params, "parse_mode", result.parse_mode);
        param_raw_if(params, "caption_entities",
                     result.caption_entities);
        param_bool_if(params, "show_caption_above_media",
                      result.show_caption_above_media);
    }
}

fn inline_thumbnail_json(params: Params&,
                         result: InlineQueryResult) {
    param_str_if(params, "thumbnail_url", result.thumbnail_url);
    param_int_if(params, "thumbnail_width", result.thumbnail_width);
    param_int_if(params, "thumbnail_height",
                 result.thumbnail_height);
}

fn inline_result_json(out: u8[>..]&, result: InlineQueryResult) {
    var params = params_new();
    param_str(params, "type", result.kind);
    param_str(params, "id", result.id);
    if result.kind == "article" {
        param_str(params, "title", result.title);
        inline_content_json(params, result);
        param_raw_if(params, "reply_markup", result.reply_markup);
        param_str_if(params, "url", result.url);
        param_bool_if(params, "hide_url", result.hide_url);
        param_str_if(params, "description", result.description);
        inline_thumbnail_json(params, result);
    } else if result.kind == "photo" {
        if result.file_id.len > 0 {
            param_str(params, "photo_file_id", result.file_id);
        } else {
            param_str(params, "photo_url", result.photo_url);
            param_str_if(params, "thumbnail_url",
                         result.thumbnail_url);
            param_int_if(params, "photo_width", result.photo_width);
            param_int_if(params, "photo_height", result.photo_height);
        }
        param_str_if(params, "title", result.title);
        param_str_if(params, "description", result.description);
        inline_caption_json(params, result);
        param_raw_if(params, "reply_markup", result.reply_markup);
        inline_content_json(params, result);
    } else if result.kind == "gif" {
        if result.file_id.len > 0 {
            param_str(params, "gif_file_id", result.file_id);
        } else {
            param_str(params, "gif_url", result.gif_url);
            param_int_if(params, "gif_width", result.gif_width);
            param_int_if(params, "gif_height", result.gif_height);
            param_int_if(params, "gif_duration", result.gif_duration);
            param_str_if(params, "thumbnail_url",
                         result.thumbnail_url);
            param_str_if(params, "thumbnail_mime_type",
                         result.thumbnail_mime_type);
        }
        param_str_if(params, "title", result.title);
        inline_caption_json(params, result);
        param_raw_if(params, "reply_markup", result.reply_markup);
        inline_content_json(params, result);
    } else if result.kind == "mpeg4_gif" {
        if result.file_id.len > 0 {
            param_str(params, "mpeg4_file_id", result.file_id);
        } else {
            param_str(params, "mpeg4_url", result.mpeg4_url);
            param_int_if(params, "mpeg4_width", result.mpeg4_width);
            param_int_if(params, "mpeg4_height", result.mpeg4_height);
            param_int_if(params, "mpeg4_duration",
                         result.mpeg4_duration);
            param_str_if(params, "thumbnail_url",
                         result.thumbnail_url);
            param_str_if(params, "thumbnail_mime_type",
                         result.thumbnail_mime_type);
        }
        param_str_if(params, "title", result.title);
        inline_caption_json(params, result);
        param_raw_if(params, "reply_markup", result.reply_markup);
        inline_content_json(params, result);
    } else if result.kind == "video" {
        if result.file_id.len > 0 {
            param_str(params, "video_file_id", result.file_id);
        } else {
            param_str(params, "video_url", result.video_url);
            param_str(params, "mime_type", result.mime_type);
            param_str(params, "thumbnail_url", result.thumbnail_url);
            param_int_if(params, "video_width", result.video_width);
            param_int_if(params, "video_height", result.video_height);
            param_int_if(params, "video_duration",
                         result.video_duration);
        }
        param_str(params, "title", result.title);
        param_str_if(params, "description", result.description);
        inline_caption_json(params, result);
        param_raw_if(params, "reply_markup", result.reply_markup);
        inline_content_json(params, result);
    } else if result.kind == "audio" {
        if result.file_id.len > 0 {
            param_str(params, "audio_file_id", result.file_id);
        } else {
            param_str(params, "audio_url", result.audio_url);
            param_str(params, "title", result.title);
            param_str_if(params, "performer", result.performer);
            param_int_if(params, "audio_duration",
                         result.audio_duration);
        }
        inline_caption_json(params, result);
        param_raw_if(params, "reply_markup", result.reply_markup);
        inline_content_json(params, result);
    } else if result.kind == "voice" {
        if result.file_id.len > 0 {
            param_str(params, "voice_file_id", result.file_id);
        } else {
            param_str(params, "voice_url", result.voice_url);
            param_int_if(params, "voice_duration",
                         result.voice_duration);
        }
        param_str(params, "title", result.title);
        inline_caption_json(params, result);
        param_raw_if(params, "reply_markup", result.reply_markup);
        inline_content_json(params, result);
    } else if result.kind == "document" {
        if result.file_id.len > 0 {
            param_str(params, "document_file_id", result.file_id);
        } else {
            param_str(params, "document_url", result.document_url);
            param_str(params, "mime_type", result.mime_type);
        }
        param_str(params, "title", result.title);
        param_str_if(params, "description", result.description);
        inline_caption_json(params, result);
        param_raw_if(params, "reply_markup", result.reply_markup);
        inline_content_json(params, result);
    } else if result.kind == "location" {
        param_float(params, "latitude", result.latitude);
        param_float(params, "longitude", result.longitude);
        param_str(params, "title", result.title);
        if result.horizontal_accuracy > 0.0 {
            param_float(params, "horizontal_accuracy",
                        result.horizontal_accuracy);
        }
        param_int_if(params, "live_period", result.live_period);
        param_int_if(params, "heading", result.heading);
        param_int_if(params, "proximity_alert_radius",
                     result.proximity_alert_radius);
        param_raw_if(params, "reply_markup", result.reply_markup);
        inline_content_json(params, result);
        inline_thumbnail_json(params, result);
    } else if result.kind == "venue" {
        param_float(params, "latitude", result.latitude);
        param_float(params, "longitude", result.longitude);
        param_str(params, "title", result.title);
        param_str(params, "address", result.address);
        param_str_if(params, "foursquare_id", result.foursquare_id);
        param_str_if(params, "foursquare_type",
                     result.foursquare_type);
        param_str_if(params, "google_place_id",
                     result.google_place_id);
        param_str_if(params, "google_place_type",
                     result.google_place_type);
        param_raw_if(params, "reply_markup", result.reply_markup);
        inline_content_json(params, result);
        inline_thumbnail_json(params, result);
    } else if result.kind == "contact" {
        param_str(params, "phone_number", result.phone_number);
        param_str(params, "first_name", result.first_name);
        param_str_if(params, "last_name", result.last_name);
        param_str_if(params, "vcard", result.vcard);
        param_str_if(params, "title", result.title);
        param_raw_if(params, "reply_markup", result.reply_markup);
        inline_content_json(params, result);
        inline_thumbnail_json(params, result);
    } else if result.kind == "game" {
        param_str(params, "game_short_name", result.game_short_name);
        param_raw_if(params, "reply_markup", result.reply_markup);
    } else if result.kind == "sticker" {
        param_str(params, "sticker_file_id", result.file_id);
        param_raw_if(params, "reply_markup", result.reply_markup);
        inline_content_json(params, result);
    }
    let encoded = params_finish(params);
    out.append(encoded);
}
