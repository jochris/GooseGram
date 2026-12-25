import goosegram from "../";
import os;
import std;

fn album_item(path: u8[:]) -> goosegram::InputMedia, bool {
    if ends_with(path, ".jpg") ||
       ends_with(path, ".jpeg") ||
       ends_with(path, ".png") ||
       ends_with(path, ".webp") {
        return goosegram::input_photo_file(path), true;
    }
    if ends_with(path, ".mp4") ||
       ends_with(path, ".mov") {
        return goosegram::input_video_file(path), true;
    }
    if ends_with(path, ".mp3") ||
       ends_with(path, ".m4a") {
        return goosegram::input_audio_file(path), true;
    }
    return goosegram::input_document_file(path), true;
}

fn main() {
    var bot, bot_ok = goosegram::bot_from_env();
    if !bot_ok || arg_count() < 4 {
        print("usage: BOT_TOKEN=<token> goose run ",
              "examples/album.goose -- <chat-id> <file> <file> ",
              "[more files]");
        exit(1);
    }
    var chat_text: u8[>..] = [];
    arg(1, chat_text);
    let chat_value, chat_ok = parse_int(chat_text);
    if !chat_ok {
        print("chat id must be a number");
        exit(1);
    }
    var media: goosegram::InputMedia[>..] = [];
    for i in 2..arg_count() {
        var path: u8[>..] = [];
        arg(i, path);
        let item, item_ok = album_item(path);
        if item_ok { media.push(item); }
    }
    let sent, error = goosegram::send_media_group(
        bot, goosegram::chat_id(chat_value), media);
    if !goosegram::error_is_none(error) {
        print("sendMediaGroup failed: ",
              goosegram::error_describe(error));
        exit(1);
    }
    print("sent album with ", sent.len, " messages");
}
