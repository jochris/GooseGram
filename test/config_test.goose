import goosegram from "../";

fn main() {
    assert(goosegram::library_name() == "GooseGram");
    assert(goosegram::library_version() == "1.1.0");
    assert(goosegram::GOOSEGRAM_VERSION_MAJOR == 1);
    assert(goosegram::GOOSEGRAM_VERSION_MINOR == 1);
    assert(goosegram::GOOSEGRAM_VERSION_PATCH == 0);

    let options = goosegram::default_options();
    assert(goosegram::options_is_valid(options));
    assert(options.host == "api.telegram.org");
    assert(options.port == 443);
    assert(options.use_tls);
    assert(options.timeout_ms == 30000);
    assert(options.max_retries == 3);
    assert(options.poll_timeout_s == 30);
    assert(!options.use_mock);

    var broken = goosegram::BotOptions {};
    broken.host = "";
    broken.port = 99999;
    broken.timeout_ms = 0;
    broken.max_retries = 99;
    broken.poll_timeout_s = 999;
    assert(!goosegram::options_is_valid(broken));
    let fixed = goosegram::options_normalize(broken);
    assert(goosegram::options_is_valid(fixed));
    assert(fixed.host == "api.telegram.org");
    assert(fixed.port == 443);
    assert(fixed.max_retries == 10);
    assert(fixed.poll_timeout_s == 60);

    let local = goosegram::local_options(18080);
    assert(local.host == "127.0.0.1");
    assert(local.port == 18080);
    assert(!local.use_tls);

    let mock = goosegram::mock_options();
    assert(mock.use_mock);

    var bot, bot_ok = goosegram::new_bot("123456:ABC-DEF");
    assert(bot_ok);
    assert(goosegram::bot_is_valid(bot));
    assert(goosegram::bot_masked_token(bot) == "123456:***");
    assert(goosegram::bot_api_path(bot, "getMe") ==
           "/bot123456:ABC-DEF/getMe");
    assert(goosegram::bot_file_path(bot, "photos/x.jpg") ==
           "/file/bot123456:ABC-DEF/photos/x.jpg");

    var invalid, invalid_ok = goosegram::new_bot("tanpa-titik-dua");
    assert(!invalid_ok);
    assert(invalid.last_error.kind ==
           goosegram::ErrorKind.InvalidArgument);

    var empty, empty_ok = goosegram::new_bot("");
    assert(!empty_ok);
    assert(!goosegram::bot_is_valid(empty));
}
