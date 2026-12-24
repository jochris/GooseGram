namespace goosegram;

enum ErrorKind {
    None,
    InvalidArgument,
    Unauthorized,
    Forbidden,
    NotFound,
    Conflict,
    RateLimited,
    Server,
    Transport,
    Timeout,
    Protocol,
    Unknown,
}

struct TgError {
    kind:               ErrorKind = ErrorKind.None,
    code:               i64       = 0,
    description:        u8[..512] = "",
    retry_after:        i64       = 0,
    migrate_to_chat_id: i64       = 0,
}

fn no_error() -> TgError {
    return TgError {};
}

fn tg_error(kind: ErrorKind, message: u8[:]) -> TgError {
    var error = TgError { kind: kind, .. };
    error.description = trunc_str(message, 512);
    return error;
}

fn tg_error_with_code(code: i64, message: u8[:]) -> TgError {
    var error = TgError { kind: error_kind_from_code(code), code: code, .. };
    error.description = trunc_str(message, 512);
    return error;
}

fn error_is_none(error: TgError) -> bool {
    return error.kind == ErrorKind.None;
}

fn error_is_kind(error: TgError, kind: ErrorKind) -> bool {
    return error.kind == kind;
}

fn error_kind_from_code(code: i64) -> ErrorKind {
    if code == 400 { return ErrorKind.InvalidArgument; }
    if code == 401 { return ErrorKind.Unauthorized; }
    if code == 403 { return ErrorKind.Forbidden; }
    if code == 404 { return ErrorKind.NotFound; }
    if code == 409 { return ErrorKind.Conflict; }
    if code == 429 { return ErrorKind.RateLimited; }
    if code >= 500 && code < 600 { return ErrorKind.Server; }
    if code == 0 { return ErrorKind.None; }
    return ErrorKind.Unknown;
}

fn error_is_retryable(error: TgError) -> bool {
    return error.kind == ErrorKind.RateLimited ||
           error.kind == ErrorKind.Server ||
           error.kind == ErrorKind.Transport ||
           error.kind == ErrorKind.Timeout;
}

fn error_kind_name(kind: ErrorKind) -> u8[:] {
    return match kind {
        None => "none",
        InvalidArgument => "invalid-argument",
        Unauthorized => "unauthorized",
        Forbidden => "forbidden",
        NotFound => "not-found",
        Conflict => "conflict",
        RateLimited => "rate-limited",
        Server => "server",
        Transport => "transport",
        Timeout => "timeout",
        Protocol => "protocol",
        _ => "unknown",
    };
}

fn error_kind_from_name(name: u8[:]) -> ErrorKind {
    if name == "none" { return ErrorKind.None; }
    if name == "invalid-argument" { return ErrorKind.InvalidArgument; }
    if name == "unauthorized" { return ErrorKind.Unauthorized; }
    if name == "forbidden" { return ErrorKind.Forbidden; }
    if name == "not-found" { return ErrorKind.NotFound; }
    if name == "conflict" { return ErrorKind.Conflict; }
    if name == "rate-limited" { return ErrorKind.RateLimited; }
    if name == "server" { return ErrorKind.Server; }
    if name == "transport" { return ErrorKind.Transport; }
    if name == "timeout" { return ErrorKind.Timeout; }
    if name == "protocol" { return ErrorKind.Protocol; }
    return ErrorKind.Unknown;
}

fn error_describe(error: TgError) -> u8[>..] {
    var out: u8[>..] = [];
    out.append("[");
    out.append(error_kind_name(error.kind));
    if error.code != 0 {
        out.append(" ");
        format(out, error.code);
    }
    out.append("]");
    if error.description.len > 0 {
        out.append(" ");
        out.append(error.description);
    }
    if error.retry_after > 0 {
        out.append(" (retry after ");
        format(out, error.retry_after);
        out.append("s)");
    }
    if error.migrate_to_chat_id != 0 {
        out.append(" (migrate to chat ");
        format(out, error.migrate_to_chat_id);
        out.append(")");
    }
    return out;
}

fn retry_wait_ms(error: TgError, attempt: i64, base_delay_ms: i64,
                 max_wait_ms: i64) -> i64 {
    var wait = base_delay_ms;
    for i in attempt {
        wait *= 2;
        if wait > max_wait_ms { wait = max_wait_ms; }
    }
    if error.retry_after > 0 {
        let wanted = error.retry_after * 1000;
        if wanted > wait { wait = wanted; }
    }
    if wait > max_wait_ms { wait = max_wait_ms; }
    if wait < 0 { wait = 0; }
    return wait;
}
