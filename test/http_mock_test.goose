import goosegram from "../";
import os;
import std;

fn main() {
    var port_text: u8[>..] = [];
    if !env("MOCK_PORT", port_text) || port_text.len == 0 {
        print("MOCK_PORT is not set");
        exit(1);
    }
    let port, port_ok = parse_int(port_text);
    assert(port_ok && port > 0);
    var options = goosegram::local_options(port);
    options.timeout_ms = 5000;
    options.max_retries = 0;
    var bot, bot_ok = goosegram::new_bot_with_options(
        "123456:ABC-DEF", options);
    assert(bot_ok);

    let me, me_error = goosegram::get_me(bot);
    if !goosegram::error_is_none(me_error) {
        print("getMe failed: ", goosegram::error_describe(me_error));
    }
    assert(goosegram::error_is_none(me_error));
    assert(me.username == "GooseGramMockBot");

    let sent, send_error = goosegram::send_message(
        bot, goosegram::chat_id(42), "halo dari HTTP mock");
    assert(goosegram::error_is_none(send_error));
    assert(sent.message_id == 77);
    assert(sent.text == "halo dari HTTP mock");

    let uploaded, upload_error = goosegram::send_photo_upload(
        bot, goosegram::chat_id(42), "gambar.jpg",
        "fake-jpeg-bytes");
    assert(goosegram::error_is_none(upload_error));
    assert(uploaded.message_id == 78);

    let downloaded, download_error =
        goosegram::download_file(bot, "mock-file");
    assert(goosegram::error_is_none(download_error));
    assert(downloaded == "mock-file-bytes");

    let _, missing_error = goosegram::send_message(
        bot, goosegram::chat_id(404404), "tidak ada");
    assert(missing_error.code == 400);
    assert(missing_error.kind ==
           goosegram::ErrorKind.InvalidArgument);
}
