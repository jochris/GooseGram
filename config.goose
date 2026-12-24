namespace goosegram;

let GOOSEGRAM_NAME = "GooseGram";
let GOOSEGRAM_VERSION = "1.0.0";
let GOOSEGRAM_VERSION_MAJOR: i64 = 1;
let GOOSEGRAM_VERSION_MINOR: i64 = 0;
let GOOSEGRAM_VERSION_PATCH: i64 = 0;

let DEFAULT_API_HOST = "api.telegram.org";
let DEFAULT_API_PORT:          i64 = 443;
let DEFAULT_TIMEOUT_MS:        i64 = 30000;
let DEFAULT_MAX_RETRIES:       i64 = 3;
let DEFAULT_RETRY_DELAY_MS:    i64 = 500;
let DEFAULT_MAX_RETRY_WAIT_MS: i64 = 60000;
let DEFAULT_POLL_TIMEOUT_S:    i64 = 30;
let DEFAULT_TOKEN_ENV = "BOT_TOKEN";
let MAX_RESPONSE_BYTES: i64 = 67108864;
let MAX_DOWNLOAD_BYTES: i64 = 20971520;

struct BotOptions {
    host:              u8[..128] = DEFAULT_API_HOST,
    port:              i64       = DEFAULT_API_PORT,
    use_tls:           bool      = true,
    timeout_ms:        i64       = DEFAULT_TIMEOUT_MS,
    max_retries:       i64       = DEFAULT_MAX_RETRIES,
    retry_delay_ms:    i64       = DEFAULT_RETRY_DELAY_MS,
    max_retry_wait_ms: i64       = DEFAULT_MAX_RETRY_WAIT_MS,
    poll_timeout_s:    i64       = DEFAULT_POLL_TIMEOUT_S,
    use_mock:          bool      = false,
    log_level:         LogLevel  = LogLevel.Off,
}

fn library_name() -> u8[:] {
    return GOOSEGRAM_NAME;
}

fn library_version() -> u8[:] {
    return GOOSEGRAM_VERSION;
}

fn default_options() -> BotOptions {
    return BotOptions {};
}

fn options_normalize(options: BotOptions) -> BotOptions {
    var out = options;
    if out.host.len == 0 {
        out.host = DEFAULT_API_HOST;
    }
    if out.port <= 0 || out.port > 65535 {
        out.port = if out.use_tls { DEFAULT_API_PORT } else { 80 };
    }
    if out.timeout_ms <= 0 {
        out.timeout_ms = DEFAULT_TIMEOUT_MS;
    }
    if out.max_retries < 0 {
        out.max_retries = 0;
    }
    if out.max_retries > 10 {
        out.max_retries = 10;
    }
    if out.retry_delay_ms < 0 {
        out.retry_delay_ms = DEFAULT_RETRY_DELAY_MS;
    }
    if out.max_retry_wait_ms < 0 {
        out.max_retry_wait_ms = DEFAULT_MAX_RETRY_WAIT_MS;
    }
    if out.poll_timeout_s < 0 {
        out.poll_timeout_s = DEFAULT_POLL_TIMEOUT_S;
    }
    if out.poll_timeout_s > 60 {
        out.poll_timeout_s = 60;
    }
    return out;
}

fn options_is_valid(options: BotOptions) -> bool {
    if options.host.len == 0 { return false; }
    if options.port <= 0 || options.port > 65535 { return false; }
    if options.timeout_ms <= 0 { return false; }
    if options.max_retries < 0 || options.max_retries > 10 { return false; }
    if options.retry_delay_ms < 0 { return false; }
    if options.max_retry_wait_ms < 0 { return false; }
    if options.poll_timeout_s < 0 || options.poll_timeout_s > 60 {
        return false;
    }
    return true;
}

fn local_options(port: i64) -> BotOptions {
    var options = default_options();
    options.host = "127.0.0.1";
    options.port = port;
    options.use_tls = false;
    return options_normalize(options);
}

fn mock_options() -> BotOptions {
    var options = default_options();
    options.use_mock = true;
    options.retry_delay_ms = 1;
    return options;
}
