namespace goosegram;

struct Story {
    chat: Chat = Chat {},
    id:   i64  = 0,
}

struct InputStoryContent {
    kind:                  u8[..16]  = "photo",
    photo:                 u8[..512] = "",
    video:                 u8[..512] = "",
    duration:              i64       = 0,
    is_animated:           bool      = false,
    cover_frame_timestamp: f64       = 0.0,
    upload_path:           u8[..512] = "",
    upload_filename:       u8[..256] = "",
    has_upload_data:       bool      = false,
}

struct InputStoryUpload {
    content:  InputStoryContent = InputStoryContent {},
    filename: u8[..256]         = "",
    data:     u8[>..]           = [],
}

fn input_story_photo(photo: u8[:]) -> InputStoryContent {
    var content = InputStoryContent {};
    content.kind = "photo";
    content.photo = trunc_str(photo, 512);
    return content;
}

fn input_story_video(video: u8[:], duration: i64 = 0)
    -> InputStoryContent {
    var content = InputStoryContent {};
    content.kind = "video";
    content.video = trunc_str(video, 512);
    content.duration = duration;
    return content;
}

fn input_story_photo_file(path: u8[:]) -> InputStoryContent {
    var content = InputStoryContent {};
    content.kind = "photo";
    content.upload_path = trunc_str(path, 512);
    var start: i64 = 0;
    for i in path.len {
        if path[i] == '/' || path[i] == '\\' {
            start = i + 1;
        }
    }
    if start < path.len {
        content.upload_filename =
            trunc_str(path[start..], 256);
    }
    return content;
}

fn input_story_video_file(path: u8[:], duration: i64 = 0)
    -> InputStoryContent {
    var content = input_story_photo_file(path);
    content.kind = "video";
    content.duration = duration;
    return content;
}

fn input_story_photo_upload(filename: u8[:],
                            data: const u8[:])
    -> InputStoryUpload {
    var upload = InputStoryUpload {};
    upload.content = input_story_photo("");
    upload.content.has_upload_data = true;
    upload.content.upload_filename = trunc_str(filename, 256);
    upload.filename = trunc_str(filename, 256);
    upload.data.append(data);
    return upload;
}

fn input_story_video_upload(filename: u8[:],
                            data: const u8[:],
                            duration: i64 = 0)
    -> InputStoryUpload {
    var upload = InputStoryUpload {};
    upload.content = input_story_video("", duration);
    upload.content.has_upload_data = true;
    upload.content.upload_filename = trunc_str(filename, 256);
    upload.filename = trunc_str(filename, 256);
    upload.data.append(data);
    return upload;
}

fn story_content_json(out: u8[>..]&,
                      content: InputStoryContent,
                      attach_name: u8[:]) {
    var params = params_new();
    if content.kind == "video" {
        param_str(params, "type", "video");
        if attach_name.len > 0 {
            var value: u8[>..] = [];
            value.append("attach://");
            value.append(attach_name);
            param_str(params, "video", value);
        } else {
            param_str(params, "video", content.video);
        }
        param_int_if(params, "duration", content.duration);
        param_bool_if(params, "is_animated",
                      content.is_animated);
        if content.cover_frame_timestamp != 0.0 {
            param_float(params, "cover_frame_timestamp",
                        content.cover_frame_timestamp);
        }
    } else {
        param_str(params, "type", "photo");
        if attach_name.len > 0 {
            var value: u8[>..] = [];
            value.append("attach://");
            value.append(attach_name);
            param_str(params, "photo", value);
        } else {
            param_str(params, "photo", content.photo);
        }
    }
    out.append(params_finish(params));
}

struct StoryArea {
    type_name:                u8[..32]  = "",
    x_percentage:             f64       = 0.0,
    y_percentage:             f64       = 0.0,
    width_percentage:         f64       = 0.0,
    height_percentage:        f64       = 0.0,
    rotation_angle:           f64       = 0.0,
    corner_radius_percentage: f64       = 0.0,
    latitude:                 f64       = 0.0,
    longitude:                f64       = 0.0,
    address_country_code:     u8[..8]   = "",
    address_state:            u8[..128] = "",
    address_city:             u8[..128] = "",
    address_street:           u8[..256] = "",
    reaction_emoji:           u8[..16]  = "",
    reaction_custom_emoji_id: u8[..64]  = "",
    is_dark:                  bool      = false,
    is_flipped:               bool      = false,
    link_url:                 u8[..512] = "",
    gift_name:                u8[..128] = "",
}

fn story_area_location(x: f64, y: f64, w: f64, h: f64,
                       latitude: f64, longitude: f64)
    -> StoryArea {
    var area = StoryArea {};
    area.type_name = "location";
    area.x_percentage = x;
    area.y_percentage = y;
    area.width_percentage = w;
    area.height_percentage = h;
    area.latitude = latitude;
    area.longitude = longitude;
    return area;
}

fn story_area_reaction(x: f64, y: f64, w: f64, h: f64,
                       emoji: u8[:]) -> StoryArea {
    var area = StoryArea {};
    area.type_name = "suggested_reaction";
    area.x_percentage = x;
    area.y_percentage = y;
    area.width_percentage = w;
    area.height_percentage = h;
    area.reaction_emoji = trunc_str(emoji, 16);
    return area;
}

fn story_area_link(x: f64, y: f64, w: f64, h: f64,
                   url: u8[:]) -> StoryArea {
    var area = StoryArea {};
    area.type_name = "link";
    area.x_percentage = x;
    area.y_percentage = y;
    area.width_percentage = w;
    area.height_percentage = h;
    area.link_url = trunc_str(url, 512);
    return area;
}

fn story_area_unique_gift(x: f64, y: f64, w: f64, h: f64,
                          name: u8[:]) -> StoryArea {
    var area = StoryArea {};
    area.type_name = "unique_gift";
    area.x_percentage = x;
    area.y_percentage = y;
    area.width_percentage = w;
    area.height_percentage = h;
    area.gift_name = trunc_str(name, 128);
    return area;
}

fn story_area_json(out: u8[>..]&, area: StoryArea) {
    var type_params = params_new();
    param_str(type_params, "type", area.type_name);
    if area.type_name == "location" {
        param_float(type_params, "latitude", area.latitude);
        param_float(type_params, "longitude", area.longitude);
        if area.address_country_code.len > 0 {
            var address = params_new();
            param_str(address, "country_code",
                      area.address_country_code);
            param_str_if(address, "state", area.address_state);
            param_str_if(address, "city", area.address_city);
            param_str_if(address, "street",
                         area.address_street);
            param_raw(type_params, "address",
                      params_finish(address));
        }
    } else if area.type_name == "suggested_reaction" {
        var reaction = params_new();
        if area.reaction_custom_emoji_id.len > 0 {
            param_str(reaction, "type", "custom_emoji");
            param_str(reaction, "custom_emoji_id",
                      area.reaction_custom_emoji_id);
        } else {
            param_str(reaction, "type", "emoji");
            param_str(reaction, "emoji", area.reaction_emoji);
        }
        param_raw(type_params, "reaction_type",
                  params_finish(reaction));
        param_bool_if(type_params, "is_dark", area.is_dark);
        param_bool_if(type_params, "is_flipped",
                      area.is_flipped);
    } else if area.type_name == "link" {
        param_str(type_params, "url", area.link_url);
    } else if area.type_name == "unique_gift" {
        param_str(type_params, "name", area.gift_name);
    }
    var position = params_new();
    param_float(position, "x_percentage", area.x_percentage);
    param_float(position, "y_percentage", area.y_percentage);
    param_float(position, "width_percentage",
                area.width_percentage);
    param_float(position, "height_percentage",
                area.height_percentage);
    param_float(position, "rotation_angle",
                area.rotation_angle);
    param_float(position, "corner_radius_percentage",
                area.corner_radius_percentage);
    var params = params_new();
    param_raw(params, "type", params_finish(type_params));
    param_raw(params, "position", params_finish(position));
    out.append(params_finish(params));
}

fn story_areas_json(out: u8[>..]&, areas: StoryArea[:]) {
    out.append("[");
    for i in areas.len {
        if i > 0 { out.append(","); }
        story_area_json(out, areas[i]);
    }
    out.append("]");
}

struct StoryOptions {
    caption:           u8[..2048] = "",
    parse_mode:        u8[..16]   = "",
    caption_entities:  u8[..8192] = "",
    post_to_chat_page: bool       = false,
    protect_content:   bool       = false,
}

fn story_active_period_is_valid(period: i64) -> bool {
    return period == 21600 || period == 43200 ||
           period == 86400 || period == 172800;
}
