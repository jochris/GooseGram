import goosegram from "../";
import os;
import std;

fn main() {
    var bot, bot_ok = goosegram::bot_from_env();
    if !bot_ok || arg_count() < 3 {
        print("usage: set BOT_TOKEN, then goose ",
              "examples/story.goose -- ",
              "<business-connection-id> <photo-file-id-or-url>");
        exit(1);
    }
    var business_connection_id: u8[>..] = [];
    arg(1, business_connection_id);
    var photo: u8[>..] = [];
    arg(2, photo);
    let story, error = goosegram::post_story(
        bot, business_connection_id,
        goosegram::input_story_photo(photo), 86400);
    if !goosegram::error_is_none(error) {
        print("postStory failed: ",
              goosegram::error_describe(error));
        exit(1);
    }
    print("posted story ", story.id, " in chat ", story.chat.id);
}
