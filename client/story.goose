import json;
import os;
import std;

namespace goosegram;

fn story_invalid(bot: Bot&, message: u8[:]) -> Story, TgError {
    let failed = tg_error(ErrorKind.InvalidArgument, message);
    bot_set_error(bot, failed);
    return Story {}, failed;
}

fn story_result(bot: Bot&, result: u8[:],
                error: TgError) -> Story, TgError {
    if !error_is_none(error) { return Story {}, error; }
    let story, parsed = parse_story(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a story result");
        bot_set_error(bot, protocol);
        return Story {}, protocol;
    }
    return story, no_error();
}

fn story_content_validate(content: InputStoryContent,
                          upload_data: bool) -> u8[:] {
    if content.kind != "photo" && content.kind != "video" {
        return "story content kind must be photo or video";
    }
    if upload_data || content.upload_path.len > 0 {
        return "";
    }
    if content.kind == "photo" && content.photo.len == 0 {
        return "story photo is required";
    }
    if content.kind == "video" && content.video.len == 0 {
        return "story video is required";
    }
    return "";
}

fn story_params_options(params: Params&, options: StoryOptions,
                        areas: StoryArea[:]) {
    param_str_if(params, "caption", options.caption);
    param_str_if(params, "parse_mode", options.parse_mode);
    param_raw_if(params, "caption_entities",
                 options.caption_entities);
    if areas.len > 0 {
        var areas_json: u8[>..] = [];
        story_areas_json(areas_json, areas);
        param_raw(params, "areas", areas_json);
    }
    param_bool_if(params, "post_to_chat_page",
                  options.post_to_chat_page);
    param_bool_if(params, "protect_content",
                  options.protect_content);
}

fn story_multipart_options(multipart: Multipart&,
                           options: StoryOptions,
                           areas: StoryArea[:]) {
    multipart_field_if(multipart, "caption", options.caption);
    multipart_field_if(multipart, "parse_mode",
                       options.parse_mode);
    multipart_field_if(multipart, "caption_entities",
                       options.caption_entities);
    if areas.len > 0 {
        var areas_json: u8[>..] = [];
        story_areas_json(areas_json, areas);
        multipart_field(multipart, "areas", areas_json);
    }
    multipart_bool_if(multipart, "post_to_chat_page",
                      options.post_to_chat_page);
    multipart_bool_if(multipart, "protect_content",
                      options.protect_content);
}

fn story_send_multipart(bot: Bot&, method: u8[:],
                        business_connection_id: u8[:],
                        story_id:               i64, include_story_id: bool,
                        content:                InputStoryContent,
                        active_period:          i64, include_active: bool,
                        options:                StoryOptions, areas: StoryArea[:],
                        filename: u8[:], data: const u8[:])
    -> Story, TgError {
    var content_json: u8[>..] = [];
    story_content_json(content_json, content, "story_file");
    var multipart = multipart_new();
    multipart_field(multipart, "business_connection_id",
                    business_connection_id);
    if include_story_id {
        var story_text: u8[>..] = [];
        format(story_text, story_id);
        multipart_field(multipart, "story_id", story_text);
    }
    multipart_field(multipart, "content", content_json);
    if include_active {
        var period_text: u8[>..] = [];
        format(period_text, active_period);
        multipart_field(multipart, "active_period", period_text);
    }
    story_multipart_options(multipart, options, areas);
    multipart_file(multipart, "story_file", filename,
                   mime_from_filename(filename), data);
    let result, error = call_multipart(bot, method, multipart);
    return story_result(bot, result, error);
}

fn story_send(bot: Bot&, method: u8[:],
              business_connection_id: u8[:], story_id: i64,
              include_story_id:       bool, content: InputStoryContent,
              active_period:          i64, include_active: bool,
              options: StoryOptions, areas: StoryArea[:])
    -> Story, TgError {
    if content.upload_path.len > 0 {
        var data: u8[>..] = [];
        if !read_file(content.upload_path, data) {
            return story_invalid(bot,
                                 "story file cannot be read");
        }
        var filename: u8[>..] = [];
        if content.upload_filename.len > 0 {
            filename.append(content.upload_filename);
        } else {
            filename.append(filename_base(content.upload_path));
        }
        return story_send_multipart(
            bot, method, business_connection_id, story_id,
            include_story_id, content, active_period,
            include_active, options, areas, filename, data);
    }
    var content_json: u8[>..] = [];
    story_content_json(content_json, content, "");
    var params = params_new();
    param_str(params, "business_connection_id",
              business_connection_id);
    if include_story_id {
        param_int(params, "story_id", story_id);
    }
    param_raw(params, "content", content_json);
    if include_active {
        param_int(params, "active_period", active_period);
    }
    story_params_options(params, options, areas);
    let result, error = call_params(bot, method, params);
    return story_result(bot, result, error);
}

fn story_send_upload(bot: Bot&, method: u8[:],
                     business_connection_id: u8[:], story_id: i64,
                     include_story_id:       bool,
                     upload:                 InputStoryUpload&,
                     active_period:          i64, include_active: bool,
                     options: StoryOptions, areas: StoryArea[:])
    -> Story, TgError {
    var filename: u8[>..] = [];
    if upload.filename.len > 0 {
        filename.append(upload.filename);
    } else if upload.content.upload_filename.len > 0 {
        filename.append(upload.content.upload_filename);
    } else if upload.content.kind == "video" {
        filename.append("story.mp4");
    } else {
        filename.append("story.jpg");
    }
    return story_send_multipart(
        bot, method, business_connection_id, story_id,
        include_story_id, upload.content, active_period,
        include_active, options, areas, filename, upload.data);
}

fn post_story(bot: Bot&, business_connection_id: u8[:],
              content: InputStoryContent, active_period: i64,
              options: StoryOptions = StoryOptions {},
              areas: StoryArea[:] = []) -> Story, TgError {
    if business_connection_id.len == 0 {
        return story_invalid(
            bot, "business_connection_id is required");
    }
    if !story_active_period_is_valid(active_period) {
        return story_invalid(bot, "active_period is not valid");
    }
    let invalid = story_content_validate(content, false);
    if invalid.len > 0 {
        return story_invalid(bot, invalid);
    }
    return story_send(bot, "postStory", business_connection_id, 0,
                      false, content, active_period, true, options,
                      areas);
}

fn post_story_upload(bot: Bot&, business_connection_id: u8[:],
                     upload:        InputStoryUpload&,
                     active_period: i64,
                     options:       StoryOptions = StoryOptions {},
                     areas: StoryArea[:] = []) -> Story, TgError {
    if business_connection_id.len == 0 {
        return story_invalid(
            bot, "business_connection_id is required");
    }
    if !story_active_period_is_valid(active_period) {
        return story_invalid(bot, "active_period is not valid");
    }
    if upload.data.len == 0 {
        return story_invalid(bot, "story upload data is required");
    }
    let invalid = story_content_validate(upload.content, true);
    if invalid.len > 0 {
        return story_invalid(bot, invalid);
    }
    return story_send_upload(bot, "postStory",
                             business_connection_id, 0, false,
                             upload, active_period, true, options,
                             areas);
}

fn repost_story(bot: Bot&, business_connection_id: u8[:],
                from_chat_id:  i64, from_story_id: i64,
                active_period: i64,
                options: StoryOptions = StoryOptions {})
    -> Story, TgError {
    if business_connection_id.len == 0 {
        return story_invalid(
            bot, "business_connection_id is required");
    }
    if from_chat_id == 0 {
        return story_invalid(bot, "from_chat_id is required");
    }
    if from_story_id == 0 {
        return story_invalid(bot, "from_story_id is required");
    }
    if !story_active_period_is_valid(active_period) {
        return story_invalid(bot, "active_period is not valid");
    }
    var params = params_new();
    param_str(params, "business_connection_id",
              business_connection_id);
    param_int(params, "from_chat_id", from_chat_id);
    param_int(params, "from_story_id", from_story_id);
    param_int(params, "active_period", active_period);
    param_bool_if(params, "post_to_chat_page",
                  options.post_to_chat_page);
    param_bool_if(params, "protect_content",
                  options.protect_content);
    let result, error = call_params(bot, "repostStory", params);
    return story_result(bot, result, error);
}

fn edit_story(bot: Bot&, business_connection_id: u8[:],
              story_id: i64, content: InputStoryContent,
              options:  StoryOptions = StoryOptions {},
              areas: StoryArea[:] = []) -> Story, TgError {
    if business_connection_id.len == 0 {
        return story_invalid(
            bot, "business_connection_id is required");
    }
    if story_id == 0 {
        return story_invalid(bot, "story_id is required");
    }
    let invalid = story_content_validate(content, false);
    if invalid.len > 0 {
        return story_invalid(bot, invalid);
    }
    return story_send(bot, "editStory", business_connection_id,
                      story_id, true, content, 0, false, options,
                      areas);
}

fn edit_story_upload(bot: Bot&, business_connection_id: u8[:],
                     story_id: i64, upload: InputStoryUpload&,
                     options:  StoryOptions = StoryOptions {},
                     areas: StoryArea[:] = []) -> Story, TgError {
    if business_connection_id.len == 0 {
        return story_invalid(
            bot, "business_connection_id is required");
    }
    if story_id == 0 {
        return story_invalid(bot, "story_id is required");
    }
    if upload.data.len == 0 {
        return story_invalid(bot, "story upload data is required");
    }
    let invalid = story_content_validate(upload.content, true);
    if invalid.len > 0 {
        return story_invalid(bot, invalid);
    }
    return story_send_upload(bot, "editStory",
                             business_connection_id, story_id, true,
                             upload, 0, false, options, areas);
}

fn delete_story(bot: Bot&, business_connection_id: u8[:],
                story_id: i64) -> bool, TgError {
    if business_connection_id.len == 0 {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "business_connection_id is required");
        bot_set_error(bot, failed);
        return false, failed;
    }
    if story_id == 0 {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "story_id is required");
        bot_set_error(bot, failed);
        return false, failed;
    }
    var params = params_new();
    param_str(params, "business_connection_id",
              business_connection_id);
    param_int(params, "story_id", story_id);
    return call_bool_params(bot, "deleteStory", params);
}
