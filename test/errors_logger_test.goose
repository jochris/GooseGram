import goosegram from "../";

fn main() {
    assert(goosegram::error_is_none(goosegram::no_error()));
    assert(goosegram::error_kind_from_code(400) ==
           goosegram::ErrorKind.InvalidArgument);
    assert(goosegram::error_kind_from_code(401) ==
           goosegram::ErrorKind.Unauthorized);
    assert(goosegram::error_kind_from_code(403) ==
           goosegram::ErrorKind.Forbidden);
    assert(goosegram::error_kind_from_code(404) ==
           goosegram::ErrorKind.NotFound);
    assert(goosegram::error_kind_from_code(409) ==
           goosegram::ErrorKind.Conflict);
    assert(goosegram::error_kind_from_code(429) ==
           goosegram::ErrorKind.RateLimited);
    assert(goosegram::error_kind_from_code(502) ==
           goosegram::ErrorKind.Server);
    assert(goosegram::error_kind_from_code(418) ==
           goosegram::ErrorKind.Unknown);

    var limited = goosegram::tg_error_with_code(
        429, "Too Many Requests: retry after 7");
    limited.retry_after = 7;
    assert(goosegram::error_is_retryable(limited));
    assert(goosegram::str_contains(
        goosegram::error_describe(limited), "rate-limited 429"));
    assert(goosegram::str_contains(
        goosegram::error_describe(limited), "retry after 7s"));
    assert(goosegram::retry_wait_ms(limited, 0, 500, 60000) == 7000);
    assert(goosegram::retry_wait_ms(limited, 0, 500, 3000) == 3000);

    var migrated = goosegram::tg_error_with_code(
        400, "group chat was upgraded to a supergroup chat");
    migrated.migrate_to_chat_id = -1001234567890;
    assert(!goosegram::error_is_retryable(migrated));
    assert(goosegram::str_contains(
        goosegram::error_describe(migrated),
        "migrate to chat -1001234567890"));

    assert(goosegram::error_kind_name(
        goosegram::ErrorKind.RateLimited) == "rate-limited");
    assert(goosegram::error_kind_from_name("transport") ==
           goosegram::ErrorKind.Transport);
    assert(goosegram::error_kind_from_name("ngawur") ==
           goosegram::ErrorKind.Unknown);

    let envelope = goosegram::parse_envelope(
        "{\"ok\":false,\"error_code\":429,\"description\":\"Too Many Requests\",\"parameters\":{\"retry_after\":3}}");
    assert(!envelope.ok);
    assert(envelope.error.code == 429);
    assert(envelope.error.retry_after == 3);
    assert(envelope.error.kind == goosegram::ErrorKind.RateLimited);

    let good = goosegram::parse_envelope(
        "{\"ok\":true,\"result\":{\"id\":1,\"text\":\"a}b\"}}");
    assert(good.ok);
    assert(good.result == "{\"id\":1,\"text\":\"a}b\"}");

    let broken = goosegram::parse_envelope("bukan json");
    assert(!broken.ok);
    assert(broken.error.kind == goosegram::ErrorKind.Protocol);

    assert(goosegram::log_level_from_name("debug") ==
           goosegram::LogLevel.Debug);
    assert(goosegram::log_level_name(goosegram::LogLevel.Warn) ==
           "warn");
    let logger = goosegram::logger_with_level(
        goosegram::LogLevel.Warn);
    assert(!goosegram::logger_should_log(
        logger, goosegram::LogLevel.Info));
    assert(goosegram::logger_should_log(
        logger, goosegram::LogLevel.Error));
    assert(goosegram::log_format(
        logger, goosegram::LogLevel.Error, "gagal") ==
           "[goosegram error] gagal");
    goosegram::set_log_level(goosegram::LogLevel.Off);
    assert(!goosegram::log_error("tidak tampil"));
}
