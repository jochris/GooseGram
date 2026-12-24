import goosegram from "../";
import os;
import std;

fn main() {
    var bot, bot_ok = goosegram::bot_from_env();
    if !bot_ok || arg_count() < 4 {
        print("usage: BOT_TOKEN=... goose run ",
              "examples/media.goose -- <chat-id> ",
              "<photo|video|audio|voice|document|sticker> ",
              "<file-or-file-id> [caption]");
        exit(1);
    }
    var chat_text: u8[>..] = [];
    arg(1, chat_text);
    let chat_value, chat_ok = parse_int(chat_text);
    if !chat_ok {
        print("chat id must be a number");
        exit(1);
    }
    var kind: u8[>..] = [];
    arg(2, kind);
    var source: u8[>..] = [];
    arg(3, source);
    var caption: u8[>..] = [];
    for i in 4..arg_count() {
        var argument: u8[>..] = [];
        arg(i, argument);
        if caption.len > 0 { caption.append(" "); }
        caption.append(argument);
    }
    let chat = goosegram::chat_id(chat_value);
    var options = goosegram::media_options_caption(caption);
    let is_file = file_exists(source);
    var sent = goosegram::Message {};
    var error = goosegram::no_error();
    if kind == "photo" {
        if is_file {
            sent, error = goosegram::send_photo_file(
                bot, chat, source, options);
        } else {
            sent, error = goosegram::send_photo(
                bot, chat, source, options);
        }
    } else if kind == "video" {
        if is_file {
            sent, error = goosegram::send_video_file(
                bot, chat, source, options);
        } else {
            sent, error = goosegram::send_video(
                bot, chat, source, options);
        }
    } else if kind == "audio" {
        if is_file {
            sent, error = goosegram::send_audio_file(
                bot, chat, source, options);
        } else {
            sent, error = goosegram::send_audio(
                bot, chat, source, options);
        }
    } else if kind == "voice" {
        if is_file {
            sent, error = goosegram::send_voice_file(
                bot, chat, source, options);
        } else {
            sent, error = goosegram::send_voice(
                bot, chat, source, options);
        }
    } else if kind == "document" {
        if is_file {
            sent, error = goosegram::send_document_file(
                bot, chat, source, options);
        } else {
            sent, error = goosegram::send_document(
                bot, chat, source, options);
        }
    } else if kind == "sticker" {
        if is_file {
            sent, error = goosegram::send_sticker_file(
                bot, chat, source, options);
        } else {
            sent, error = goosegram::send_sticker(
                bot, chat, source, options);
        }
    } else {
        print("unknown media kind: ", kind);
        exit(1);
    }
    if !goosegram::error_is_none(error) {
        print("send media failed: ",
              goosegram::error_describe(error));
        exit(1);
    }
    print("sent ", kind, " message ", sent.message_id);
}
