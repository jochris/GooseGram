import base64;
import os;
import std;

namespace goosegram;

extern "ssl" {
    fn gg_TLS_client_method() -> u64 = "TLS_client_method";
    fn gg_SSL_CTX_new(method: u64) -> u64 = "SSL_CTX_new";
    fn gg_SSL_CTX_free(ctx: u64) = "SSL_CTX_free";
    fn gg_SSL_CTX_set_default_verify_paths(ctx: u64) -> i32
        = "SSL_CTX_set_default_verify_paths";
    fn gg_SSL_CTX_set_verify(ctx: u64, mode: i32, callback: u64)
        = "SSL_CTX_set_verify";
    fn gg_SSL_new(ctx: u64) -> u64 = "SSL_new";
    fn gg_SSL_free(ssl: u64) = "SSL_free";
    fn gg_SSL_set_bio(ssl: u64, rbio: u64, wbio: u64) = "SSL_set_bio";
    fn gg_SSL_ctrl(ssl: u64, cmd: i32, larg: i64, parg: const u8&)
        -> i64 = "SSL_ctrl";
    fn gg_SSL_connect(ssl: u64) -> i32 = "SSL_connect";
    fn gg_SSL_read(ssl: u64, buf: u8&, num: i32) -> i32 = "SSL_read";
    fn gg_SSL_write(ssl: u64, buf: const u8&, num: i32) -> i32
        = "SSL_write";
    fn gg_SSL_shutdown(ssl: u64) -> i32 = "SSL_shutdown";
    fn gg_SSL_get_verify_result(ssl: u64) -> i64
        = "SSL_get_verify_result";
    fn gg_BIO_new_connect(name: const u8&) -> u64 = "BIO_new_connect";
    fn gg_BIO_read(bio: u64, buf: u8&, size: i32) -> i32 = "BIO_read";
    fn gg_BIO_write(bio: u64, buf: const u8&, size: i32) -> i32
        = "BIO_write";
    fn gg_BIO_free(bio: u64) -> i32 = "BIO_free";
    fn gg_BIO_ctrl(bio: u64, cmd: i32, larg: i64, parg: u64) -> i64
        = "BIO_ctrl";
}

extern "ssl" {
    fn gg_setsockopt(fd: i32, level: i32, name: i32, value: u8&,
                     length: i32) -> i32 = "setsockopt";
    fn gg_poll(fds: u8&, count: u64, timeout: i32) -> i32 = "poll";
}

struct HttpResponse {
    status:    i64     = 0,
    error:     TgError = TgError {},
    ambiguous: bool    = false,
    reused:    bool    = false,
    body:      u8[>..] = [],
}

let HTTP_POOL_IDLE_MS: i64 = 50000;

var pool_connection: HttpConnection = HttpConnection {};
var pool_host:       u8[>..]        = [];
var pool_port:       i64            = 0;
var pool_tls:        bool           = false;
var pool_active:     bool           = false;
var pool_idle_since: i64            = 0;

root struct HttpConnection {
    bio:   u64     = 0,
    ctx:   u64     = 0,
    ssl:   u64     = 0,
    error: u8[>..] = [],
}

fn http_set_error(connection: HttpConnection&, message: u8[:]) {
    connection.error = [];
    connection.error.append(message);
}

fn http_close(connection: HttpConnection&) {
    if connection.ssl != 0 {
        gg_SSL_shutdown(connection.ssl);
        gg_SSL_free(connection.ssl);
        connection.ssl = 0;
        connection.bio = 0;
    } else if connection.bio != 0 {
        gg_BIO_free(connection.bio);
        connection.bio = 0;
    }
    if connection.ctx != 0 {
        gg_SSL_CTX_free(connection.ctx);
        connection.ctx = 0;
    }
}

fn http_pool_drop() {
    http_close(pool_connection);
    pool_active = false;
    pool_host = [];
    pool_port = 0;
    pool_idle_since = 0;
}

fn http_pool_keep(host: u8[:], port: i64, use_tls: bool) {
    pool_host = [];
    pool_host.append(host);
    pool_port = port;
    pool_tls = use_tls;
    pool_active = true;
    pool_idle_since = time_ns() / 1000000;
}

fn http_connection_alive(connection: HttpConnection&) -> bool {
    let fd = gg_BIO_ctrl(connection.bio, 105, 0, 0);
    if fd < 0 { return false; }
    var pollfd: u8[8] = [0; 8];
    for i in 4 {
        pollfd[i] = ((fd >> (8 * i)) & 0xff) as! u8;
    }
    pollfd[4] = 1;
    if gg_poll(pollfd[0], 1, 0) != 1 { return true; }
    return pollfd[6] == 0 && pollfd[7] == 0;
}

fn http_pool_acquire(host: u8[:], port: i64, use_tls: bool,
                     timeout_ms: i64) -> bool, bool {
    if pool_active {
        let idle_ms = time_ns() / 1000000 - pool_idle_since;
        if pool_host == host && pool_port == port &&
           pool_tls == use_tls && idle_ms <= HTTP_POOL_IDLE_MS &&
           http_connection_alive(pool_connection) {
            http_set_timeouts(pool_connection.bio, timeout_ms);
            return true, true;
        }
        http_pool_drop();
    }
    if !http_connect(pool_connection, host, port, use_tls,
                     timeout_ms) {
        return false, false;
    }
    http_pool_keep(host, port, use_tls);
    return true, false;
}

fn http_set_timeouts(bio: u64, timeout_ms: i64) {
    let fd = gg_BIO_ctrl(bio, 105, 0, 0);
    if fd < 0 || timeout_ms <= 0 { return; }
    var timeval: u8[16] = [0; 16];
    let seconds = timeout_ms / 1000;
    let micros = (timeout_ms % 1000) * 1000;
    for i in 8 {
        timeval[i] = ((seconds >> (8 * i)) & 0xff) as! u8;
        timeval[8 + i] = ((micros >> (8 * i)) & 0xff) as! u8;
    }
    gg_setsockopt(fd as! i32, 1, 20, timeval[0], 16);
    gg_setsockopt(fd as! i32, 1, 21, timeval[0], 16);
    var one: u8[4] = [1, 0, 0, 0];
    gg_setsockopt(fd as! i32, 6, 1, one[0], 4);
    gg_setsockopt(fd as! i32, 6, 12, one[0], 4);
}

fn proxy_address() -> u8[>..], u8[>..], bool {
    var raw: u8[>..] = [];
    if !env("https_proxy", raw) || raw.len == 0 {
        raw = [];
        if !env("HTTPS_PROXY", raw) || raw.len == 0 {
            var empty_host:        u8[>..] = [];
            var empty_credentials: u8[>..] = [];
            return empty_host, empty_credentials, false;
        }
    }
    var start: i64 = 0;
    let scheme = find(raw, "://");
    if scheme >= 0 { start = scheme + 3; }
    var end = raw.len;
    for i in start..raw.len {
        if raw[i] == '/' {
            end = i;
            break;
        }
    }
    var authority: u8[>..] = [];
    authority.append(raw[start..end]);
    var credentials: u8[>..] = [];
    var host:        u8[>..] = [];
    var at:          i64     = -1;
    for i in authority.len {
        if authority[i] == '@' { at = i; }
    }
    if at > 0 {
        credentials.append(authority[..at]);
        host.append(authority[at + 1..]);
    } else {
        host.append(authority);
    }
    if host.len == 0 {
        var empty_credentials: u8[>..] = [];
        return host, empty_credentials, false;
    }
    if find(host, ":") < 0 {
        host.append(":8080");
    }
    return host, credentials, true;
}

fn http_bio_write_all(bio: u64, data: const u8[:]) -> i64 {
    var sent: i64 = 0;
    while sent < data.len {
        var chunk: u8[>..] = [];
        chunk.append(data[sent..]);
        let written = gg_BIO_write(bio, chunk[0], chunk.len as! i32);
        if written <= 0 { return sent; }
        sent += written;
    }
    return sent;
}

fn http_write_all(connection: HttpConnection&,
                  data: const u8[:]) -> i64 {
    if connection.ssl == 0 {
        return http_bio_write_all(connection.bio, data);
    }
    var sent: i64 = 0;
    while sent < data.len {
        var chunk: u8[>..] = [];
        chunk.append(data[sent..]);
        let written =
            gg_SSL_write(connection.ssl, chunk[0], chunk.len as! i32);
        if written <= 0 { return sent; }
        sent += written;
    }
    return sent;
}

fn http_read_chunk(connection: HttpConnection&, buffer: u8[:]) -> i64 {
    let fd = gg_BIO_ctrl(connection.bio, 105, 0, 0);
    if fd >= 0 {
        var one: u8[4] = [1, 0, 0, 0];
        gg_setsockopt(fd as! i32, 6, 12, one[0], 4);
    }
    if connection.ssl != 0 {
        return gg_SSL_read(connection.ssl, buffer[0],
                           buffer.len as! i32);
    }
    return gg_BIO_read(connection.bio, buffer[0],
                       buffer.len as! i32);
}

fn http_connect(connection: HttpConnection&, host: u8[:], port: i64,
                use_tls: bool, timeout_ms: i64) -> bool {
    connection.error = [];
    let proxy_host, proxy_credentials, has_proxy = proxy_address();
    let use_proxy = use_tls && has_proxy;
    var target: u8[>..] = [];
    if use_proxy {
        target.append(proxy_host);
    } else {
        target.append(host);
        target.append(":");
        format(target, port);
    }
    target.push(0);
    connection.bio = gg_BIO_new_connect(target[0]);
    if connection.bio == 0 {
        http_set_error(connection, "TCP connect setup failed");
        return false;
    }
    if gg_BIO_ctrl(connection.bio, 101, 0, 0) != 1 {
        http_set_error(connection, "TCP connect failed");
        http_close(connection);
        return false;
    }
    http_set_timeouts(connection.bio, timeout_ms);
    if use_proxy {
        var request: u8[>..] = [];
        request.append("CONNECT ");
        request.append(host);
        request.append(":");
        format(request, port);
        request.append(" HTTP/1.1\r\nHost: ");
        request.append(host);
        request.append(":");
        format(request, port);
        request.append("\r\n");
        if proxy_credentials.len > 0 {
            var encoded: u8[>..] = [];
            base64::encode(encoded, proxy_credentials);
            request.append("Proxy-Authorization: Basic ");
            request.append(encoded);
            request.append("\r\n");
        }
        request.append("\r\n");
        if http_bio_write_all(connection.bio,
                              request) < request.len {
            http_set_error(connection, "proxy CONNECT write failed");
            http_close(connection);
            return false;
        }
        var response:   u8[>..] = [];
        var header_end: i64     = -1;
        while header_end < 0 && response.len < 65536 {
            var buffer: u8[4096] = [0; 4096];
            let read = gg_BIO_read(connection.bio, buffer[0], 4096);
            if read <= 0 { break; }
            response.append(buffer[..read]);
            header_end = find(response, "\r\n\r\n");
        }
        if header_end < 0 || find(response, " 200") < 0 {
            http_set_error(connection, "proxy CONNECT refused");
            http_close(connection);
            return false;
        }
    }
    if !use_tls { return true; }
    connection.ctx = gg_SSL_CTX_new(gg_TLS_client_method());
    if connection.ctx == 0 {
        http_set_error(connection, "TLS context failed");
        http_close(connection);
        return false;
    }
    gg_SSL_CTX_set_default_verify_paths(connection.ctx);
    gg_SSL_CTX_set_verify(connection.ctx, 1, 0);
    connection.ssl = gg_SSL_new(connection.ctx);
    if connection.ssl == 0 {
        http_set_error(connection, "TLS setup failed");
        http_close(connection);
        return false;
    }
    gg_SSL_set_bio(connection.ssl, connection.bio, connection.bio);
    var host_name: u8[>..] = [];
    host_name.append(host);
    host_name.push(0);
    gg_SSL_ctrl(connection.ssl, 55, 0, host_name[0]);
    if gg_SSL_connect(connection.ssl) != 1 {
        http_set_error(connection, "TLS handshake failed");
        http_close(connection);
        return false;
    }
    if gg_SSL_get_verify_result(connection.ssl) != 0 {
        http_set_error(connection,
                       "TLS certificate verification failed");
        http_close(connection);
        return false;
    }
    return true;
}

fn http_header_value(headers: u8[:], wanted: u8[:]) -> u8[>..], bool {
    var cursor: i64 = 0;
    while cursor < headers.len {
        var line_end = cursor;
        while line_end < headers.len && headers[line_end] != '\n' {
            line_end += 1;
        }
        var line: u8[>..] = [];
        line.append(headers[cursor..line_end]);
        if line.len > 0 && line[line.len - 1] == '\r' {
            var trimmed: u8[>..] = [];
            trimmed.append(line[..line.len - 1]);
            line = copy(trimmed);
        }
        let colon = find(line, ":");
        if colon > 0 {
            var name: u8[>..] = [];
            for i in colon {
                var byte = line[i];
                if byte >= 'A' && byte <= 'Z' { byte += 32; }
                name.push(byte);
            }
            if name == wanted {
                var start = colon + 1;
                while start < line.len &&
                      (line[start] == ' ' || line[start] == '\t') {
                    start += 1;
                }
                var value: u8[>..] = [];
                value.append(line[start..]);
                return value, true;
            }
        }
        cursor = line_end + 1;
    }
    return [], false;
}

fn http_parse_status(headers: u8[:]) -> i64, bool {
    let space = find(headers, " ");
    if space < 0 || space + 4 > headers.len { return 0, false; }
    return parse_int(headers[space + 1..space + 4]);
}

fn http_chunked_consumed(data: u8[:]) -> i64 {
    var cursor: i64 = 0;
    loop {
        var line_end = cursor;
        while line_end + 1 < data.len &&
              !(data[line_end] == '\r' && data[line_end + 1] == '\n') {
            line_end += 1;
        }
        if line_end + 1 >= data.len { return 0; }
        var size:   i64 = 0;
        var digits: i64 = 0;
        for i in cursor..line_end {
            let byte = data[i];
            if byte == ';' { break; }
            var digit: i64 = -1;
            if byte >= '0' && byte <= '9' { digit = byte - '0'; }
            if byte >= 'a' && byte <= 'f' { digit = byte - 'a' + 10; }
            if byte >= 'A' && byte <= 'F' { digit = byte - 'A' + 10; }
            if digit < 0 { return -1; }
            size = size * 16 + digit;
            digits += 1;
            if size > MAX_RESPONSE_BYTES { return -1; }
        }
        if digits == 0 { return -1; }
        cursor = line_end + 2;
        if size == 0 {
            if cursor + 2 <= data.len &&
               data[cursor] == '\r' && data[cursor + 1] == '\n' {
                return cursor + 2;
            }
            var trailer_end = cursor;
            while trailer_end + 3 < data.len {
                if data[trailer_end] == '\r' &&
                   data[trailer_end + 1] == '\n' &&
                   data[trailer_end + 2] == '\r' &&
                   data[trailer_end + 3] == '\n' {
                    return trailer_end + 4;
                }
                trailer_end += 1;
            }
            return 0;
        }
        if cursor + size + 2 > data.len { return 0; }
        cursor += size;
        if data[cursor] != '\r' || data[cursor + 1] != '\n' {
            return -1;
        }
        cursor += 2;
    }
}

fn http_decode_chunked(data: u8[:]) -> u8[>..], bool {
    var out:    u8[>..] = [];
    var cursor: i64     = 0;
    loop {
        var line_end = cursor;
        while line_end + 1 < data.len &&
              !(data[line_end] == '\r' && data[line_end + 1] == '\n') {
            line_end += 1;
        }
        if line_end + 1 >= data.len { return out, false; }
        var size:   i64 = 0;
        var digits: i64 = 0;
        for i in cursor..line_end {
            let byte = data[i];
            if byte == ';' { break; }
            var digit: i64 = -1;
            if byte >= '0' && byte <= '9' { digit = byte - '0'; }
            if byte >= 'a' && byte <= 'f' { digit = byte - 'a' + 10; }
            if byte >= 'A' && byte <= 'F' { digit = byte - 'A' + 10; }
            if digit < 0 { return out, false; }
            size = size * 16 + digit;
            digits += 1;
            if size > MAX_RESPONSE_BYTES { return out, false; }
        }
        if digits == 0 { return out, false; }
        cursor = line_end + 2;
        if size == 0 { return out, true; }
        if cursor + size + 2 > data.len { return out, false; }
        out.append(data[cursor..cursor + size]);
        cursor += size;
        if data[cursor] != '\r' || data[cursor + 1] != '\n' {
            return out, false;
        }
        cursor += 2;
    }
}

fn http_response_state(raw: u8[:]) -> i64 {
    let header_end = find(raw, "\r\n\r\n");
    if header_end < 0 { return 0; }
    let headers = raw[..header_end];
    let status, status_ok = http_parse_status(headers);
    if !status_ok { return 2; }
    if status == 204 || status == 304 { return 1; }
    let payload_len = raw.len - header_end - 4;
    let encoding, encoding_ok =
        http_header_value(headers, "transfer-encoding");
    if encoding_ok && find(encoding, "chunked") >= 0 {
        let consumed = http_chunked_consumed(raw[header_end + 4..]);
        if consumed < 0 { return 2; }
        if consumed == 0 { return 0; }
        if consumed < payload_len { return 2; }
        return 1;
    }
    let length_text, length_ok =
        http_header_value(headers, "content-length");
    if length_ok {
        let length, parsed_ok = parse_int(length_text);
        if !parsed_ok || length < 0 { return 2; }
        if payload_len < length { return 0; }
        if payload_len > length { return 2; }
        return 1;
    }
    return 3;
}

fn http_response_reusable(headers: u8[:]) -> bool {
    let connection, connection_ok =
        http_header_value(headers, "connection");
    var lowered: u8[>..] = [];
    for i in connection.len {
        var byte = connection[i];
        if byte >= 'A' && byte <= 'Z' { byte += 32; }
        lowered.push(byte);
    }
    if connection_ok && find(lowered, "close") >= 0 {
        return false;
    }
    if starts_with(headers, "HTTP/1.0") &&
       !(connection_ok && find(lowered, "keep-alive") >= 0) {
        return false;
    }
    return true;
}

fn http_request_once(host: u8[:], port: i64, use_tls: bool,
                     method: u8[:], path: u8[:],
                     body:   const u8[:], content_type: u8[:],
                     timeout_ms: i64) -> HttpResponse {
    var request: u8[>..] = [];
    request.append(method);
    request.push(' ');
    request.append(path);
    request.append(" HTTP/1.1\r\nHost: ");
    request.append(host);
    let standard_port = if use_tls { 443 } else { 80 };
    if port != standard_port {
        request.append(":");
        format(request, port);
    }
    request.append("\r\nUser-Agent: GooseGram/");
    request.append(GOOSEGRAM_VERSION);
    request.append("\r\nAccept: application/json\r\n");
    if body.len > 0 || method == "POST" {
        request.append("Content-Length: ");
        format(request, body.len);
        request.append("\r\n");
    }
    if content_type.len > 0 {
        request.append("Content-Type: ");
        request.append(content_type);
        request.append("\r\n");
    }
    request.append("Connection: keep-alive\r\n\r\n");

    for attempt in 2 {
        var response = HttpResponse {};
        let started_ms = time_ns() / 1000000;
        let acquired, reused = http_pool_acquire(
            host, port, use_tls, timeout_ms);
        response.reused = reused;
        if !acquired {
            let elapsed = time_ns() / 1000000 - started_ms;
            if timeout_ms > 0 && elapsed >= timeout_ms {
                response.error = tg_error(ErrorKind.Timeout,
                                          pool_connection.error);
            } else {
                response.error = tg_error(ErrorKind.Transport,
                                          pool_connection.error);
            }
            http_pool_drop();
            return response;
        }
        var written = http_write_all(pool_connection, request);
        if written == request.len && body.len > 0 {
            written += http_write_all(pool_connection, body);
        }
        let total = request.len + body.len;
        if written < total {
            http_pool_drop();
            if written == 0 && reused && attempt == 0 {
                continue;
            }
            response.ambiguous = written > 0;
            let elapsed = time_ns() / 1000000 - started_ms;
            if timeout_ms > 0 && elapsed >= timeout_ms {
                response.error = tg_error(ErrorKind.Timeout,
                                          "HTTP write timed out");
            } else {
                response.error = tg_error(ErrorKind.Transport,
                                          "HTTP write failed");
            }
            return response;
        }
        var raw:   u8[>..] = [];
        var state: i64     = 0;
        var read_failed = false;
        var timed_out = false;
        loop {
            state = http_response_state(raw);
            if state == 1 || state == 2 { break; }
            var buffer: u8[16384] = [0; 16384];
            let read = http_read_chunk(pool_connection, buffer);
            if read <= 0 {
                if state != 3 { read_failed = true; }
                break;
            }
            raw.append(buffer[..read]);
            if raw.len > MAX_RESPONSE_BYTES + 65536 {
                http_pool_drop();
                response.ambiguous = true;
                response.error = tg_error(ErrorKind.Protocol,
                                          "HTTP response too large");
                return response;
            }
            let elapsed = time_ns() / 1000000 - started_ms;
            if timeout_ms > 0 && elapsed > timeout_ms &&
               http_response_state(raw) != 1 {
                timed_out = true;
                break;
            }
        }
        if timed_out {
            http_pool_drop();
            response.ambiguous = true;
            response.error = tg_error(ErrorKind.Timeout,
                                      "HTTP read timed out");
            return response;
        }
        if read_failed {
            http_pool_drop();
            if raw.len == 0 && reused && method == "GET" &&
               attempt == 0 {
                continue;
            }
            response.ambiguous = true;
            let elapsed = time_ns() / 1000000 - started_ms;
            if timeout_ms > 0 && elapsed >= timeout_ms {
                response.error = tg_error(ErrorKind.Timeout,
                                          "HTTP read timed out");
            } else {
                response.error = tg_error(ErrorKind.Transport,
                                          "HTTP read failed");
            }
            return response;
        }
        let header_end = find(raw, "\r\n\r\n");
        if header_end < 0 {
            http_pool_drop();
            response.ambiguous = true;
            response.error = tg_error(ErrorKind.Protocol,
                                      "HTTP response has no headers");
            return response;
        }
        let headers = raw[..header_end];
        let status, status_ok = http_parse_status(headers);
        if !status_ok {
            http_pool_drop();
            response.ambiguous = true;
            response.error = tg_error(ErrorKind.Protocol,
                                      "HTTP response has no status");
            return response;
        }
        response.status = status;
        var payload: u8[>..] = [];
        payload.append(raw[header_end + 4..]);
        let keep = state == 1 && http_response_reusable(headers);
        let encoding, encoding_ok =
            http_header_value(headers, "transfer-encoding");
        if encoding_ok && find(encoding, "chunked") >= 0 {
            let decoded, decoded_ok = http_decode_chunked(payload);
            if !decoded_ok {
                http_pool_drop();
                response.ambiguous = true;
                response.error = tg_error(
                    ErrorKind.Protocol,
                    "HTTP chunked body is invalid");
                return response;
            }
            response.body = copy(decoded);
        } else {
            let length_text, length_ok =
                http_header_value(headers, "content-length");
            if length_ok {
                let length, parsed_ok = parse_int(length_text);
                if !parsed_ok || length < 0 ||
                   length > payload.len {
                    http_pool_drop();
                    response.ambiguous = true;
                    response.error = tg_error(
                        ErrorKind.Protocol,
                        "HTTP body is truncated");
                    return response;
                }
                response.body.append(payload[..length]);
            } else {
                response.body = copy(payload);
                if status == 301 || status == 302 || status == 303 ||
                   status == 307 || status == 308 {
                    let location, location_ok =
                        http_header_value(headers, "location");
                    if location_ok {
                        response.body = [];
                        response.body.append(location);
                    }
                }
            }
        }
        if status == 301 || status == 302 || status == 303 ||
           status == 307 || status == 308 {
            let location, location_ok =
                http_header_value(headers, "location");
            if location_ok {
                response.body = [];
                response.body.append(location);
            }
        }
        if keep {
            http_pool_keep(host, port, use_tls);
        } else {
            http_pool_drop();
        }
        return response;
    }
    var failed = HttpResponse {};
    failed.error = tg_error(ErrorKind.Transport,
                            "HTTP request failed");
    return failed;
}

fn http_parse_redirect(location: u8[:], host: u8[:], port: i64,
                       use_tls: bool)
    -> u8[>..], i64, bool, u8[>..], bool {
    var next_host: u8[>..] = [];
    var next_path: u8[>..] = [];
    if location.len > 0 && location[0] == '/' {
        next_host.append(host);
        next_path.append(location);
        return next_host, port, use_tls, next_path, true;
    }
    var rest = location;
    var next_tls = use_tls;
    if starts_with(location, "https://") {
        next_tls = true;
        rest = location[8..];
    } else if starts_with(location, "http://") {
        next_tls = false;
        rest = location[7..];
    } else {
        return next_host, port, use_tls, next_path, false;
    }
    var slash = find(rest, "/");
    if slash < 0 { slash = rest.len; }
    let authority = rest[..slash];
    var next_port = if next_tls { 443 } else { 80 };
    let colon = find(authority, ":");
    if colon >= 0 {
        next_host.append(authority[..colon]);
        let parsed, parsed_ok = parse_int(authority[colon + 1..]);
        if parsed_ok { next_port = parsed; }
    } else {
        next_host.append(authority);
    }
    if slash < rest.len {
        next_path.append(rest[slash..]);
    } else {
        next_path.append("/");
    }
    if next_host.len == 0 {
        return next_host, next_port, next_tls, next_path, false;
    }
    return next_host, next_port, next_tls, next_path, true;
}

fn http_request(host: u8[:], port: i64, use_tls: bool,
                method: u8[:], path: u8[:], body: const u8[:],
                content_type: u8[:], timeout_ms: i64)
    -> HttpResponse {
    var current_host: u8[>..] = [];
    current_host.append(host);
    var current_port = port;
    var current_tls = use_tls;
    var current_path: u8[>..] = [];
    current_path.append(path);
    for redirect in 4 {
        let response = http_request_once(
            current_host, current_port, current_tls, method,
            current_path, body, content_type, timeout_ms);
        let is_redirect = response.status == 301 ||
                          response.status == 302 ||
                          response.status == 303 ||
                          response.status == 307 ||
                          response.status == 308;
        if !is_redirect || method != "GET" || redirect == 3 {
            if is_redirect && method == "GET" {
                var failed = HttpResponse {};
                failed.status = response.status;
                failed.error = tg_error(ErrorKind.Protocol,
                                        "too many HTTP redirects");
                return failed;
            }
            return response;
        }
        let next_host, next_port, next_tls, next_path, ok =
            http_parse_redirect(response.body, current_host,
                                current_port, current_tls);
        if !ok {
            var failed = HttpResponse {};
            failed.status = response.status;
            failed.error = tg_error(ErrorKind.Protocol,
                                    "invalid HTTP redirect");
            return failed;
        }
        current_host = copy(next_host);
        current_port = next_port;
        current_tls = next_tls;
        current_path = copy(next_path);
    }
    var failed = HttpResponse {};
    failed.error = tg_error(ErrorKind.Protocol,
                            "too many HTTP redirects");
    return failed;
}
