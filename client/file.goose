import os;
import std;

namespace goosegram;

fn get_file(bot: Bot&, file_id: u8[:]) -> TgFile, TgError {
    var params = params_new();
    param_str(params, "file_id", file_id);
    let result, error = call_params(bot, "getFile", params);
    if !error_is_none(error) { return TgFile {}, error; }
    let file, parsed = parse_file(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a file result");
        bot_set_error(bot, protocol);
        return TgFile {}, protocol;
    }
    return file, no_error();
}

fn download_file_path(bot: Bot&, file_path: u8[:])
    -> u8[>..], TgError {
    var empty: u8[>..] = [];
    if file_path.len == 0 {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "file path is empty");
        bot_set_error(bot, failed);
        return empty, failed;
    }
    if bot.options.use_mock {
        let path = bot_file_path(bot, file_path);
        let status, body, ok = mock_respond(path, "", "");
        if !ok || status < 200 || status >= 300 {
            let failed = tg_error_with_code(
                status, "mock file download failed");
            bot_set_error(bot, failed);
            return empty, failed;
        }
        bot_clear_error(bot);
        return body, no_error();
    }
    let path = bot_file_path(bot, file_path);
    var attempt: i64 = 0;
    loop {
        let response = http_request(
            bot.options.host, bot.options.port, bot.options.use_tls,
            "GET", path, "", "", bot.options.timeout_ms);
        if error_is_none(response.error) &&
           response.status >= 200 && response.status < 300 {
            if response.body.len > MAX_DOWNLOAD_BYTES {
                let failed = tg_error(
                    ErrorKind.Protocol,
                    "downloaded file exceeds the Bot API limit");
                bot_set_error(bot, failed);
                return empty, failed;
            }
            bot_clear_error(bot);
            return copy(response.body), no_error();
        }
        var failure = response.error;
        if error_is_none(failure) {
            failure = tg_error_with_code(
                response.status, "file download failed");
        }
        if !error_is_retryable(failure) ||
           attempt >= bot.options.max_retries {
            bot_set_error(bot, failure);
            return empty, failure;
        }
        let wait = retry_wait_ms(failure, attempt,
                                 bot.options.retry_delay_ms,
                                 bot.options.max_retry_wait_ms);
        if wait > 0 {
            sleep_ms(wait);
        }
        attempt += 1;
    }
}

fn download_file(bot: Bot&, file_id: u8[:]) -> u8[>..], TgError {
    var empty: u8[>..] = [];
    let file, error = get_file(bot, file_id);
    if !error_is_none(error) { return empty, error; }
    let data, download_error = download_file_path(bot,
                                                  file.file_path);
    if !error_is_none(download_error) {
        return empty, download_error;
    }
    return data, no_error();
}

fn download_file_to(bot: Bot&, file_id: u8[:], destination: u8[:])
    -> TgFile, TgError {
    let file, error = get_file(bot, file_id);
    if !error_is_none(error) { return TgFile {}, error; }
    let data, download_error = download_file_path(bot,
                                                  file.file_path);
    if !error_is_none(download_error) {
        return TgFile {}, download_error;
    }
    if !write_file(destination, data) {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "destination file cannot be written");
        bot_set_error(bot, failed);
        return TgFile {}, failed;
    }
    return file, no_error();
}

fn file_download_url(bot: Bot&, file_path: u8[:]) -> u8[>..] {
    var out: u8[>..] = [];
    out.append(if bot.options.use_tls { "https://" } else { "http://" });
    out.append(bot.options.host);
    let standard_port = if bot.options.use_tls { 443 } else { 80 };
    if bot.options.port != standard_port {
        out.append(":");
        format(out, bot.options.port);
    }
    out.append(bot_file_path(bot, file_path));
    return out;
}
