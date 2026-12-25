import os;
import std;

extern "ssl" {
    fn mock_socket(domain: i32, kind: i32, protocol: i32) -> i32
        = "socket";
    fn mock_bind(fd: i32, address: u8&, length: i32) -> i32 = "bind";
    fn mock_listen(fd: i32, backlog: i32) -> i32 = "listen";
    fn mock_accept(fd: i32, address: u8&, length: u8&) -> i32
        = "accept";
    fn mock_read(fd: i32, buffer: u8&, count: u64) -> i64 = "read";
    fn mock_write(fd: i32, buffer: const u8&, count: u64) -> i64
        = "write";
    fn mock_close(fd: i32) -> i32 = "close";
    fn mock_setsockopt(fd: i32, level: i32, name: i32, value: u8&,
                       length: i32) -> i32 = "setsockopt";
}

var connections: i64 = 0;
var requests:    i64 = 0;

fn write_all(fd: i32, data: const u8[:]) -> bool {
    var sent: i64 = 0;
    while sent < data.len {
        var chunk: u8[>..] = [];
        chunk.append(data[sent..]);
        let written = mock_write(fd, chunk[0], chunk.len as! u64);
        if written <= 0 { return false; }
        sent += written;
    }
    return true;
}

fn reply(fd: i32, status: i64, reason: u8[:], body: const u8[:],
         content_type: u8[:], close_after: bool) -> bool {
    var response: u8[>..] = [];
    response.append("HTTP/1.1 ");
    format(response, status);
    response.push(' ');
    response.append(reason);
    response.append("\r\nContent-Type: ");
    response.append(content_type);
    response.append("\r\nContent-Length: ");
    format(response, body.len);
    if close_after {
        response.append("\r\nConnection: close");
    }
    response.append("\r\n\r\n");
    response.append(body);
    return write_all(fd, response);
}

fn reply_json(fd: i32, status: i64, reason: u8[:], body: const u8[:],
              close_after: bool) -> bool {
    return reply(fd, status, reason, body, "application/json",
                 close_after);
}

fn reply_chunked(fd: i32, body: const u8[:]) -> bool {
    var response: u8[>..] = [];
    response.append("HTTP/1.1 200 OK\r\n");
    response.append("Content-Type: application/json\r\n");
    response.append("Transfer-Encoding: chunked\r\n\r\n");
    let half = body.len / 2;
    append_chunk(response, body[..half]);
    append_chunk(response, body[half..]);
    response.append("0\r\n\r\n");
    return write_all(fd, response);
}

fn append_chunk(out: u8[>..]&, part: const u8[:]) {
    let digits = "0123456789abcdef";
    var length = part.len;
    var reversed: u8[>..] = [];
    if length == 0 { reversed.push('0'); }
    while length > 0 {
        reversed.push(digits[length % 16]);
        length /= 16;
    }
    for i in reversed.len {
        out.push(reversed[reversed.len - 1 - i]);
    }
    out.append("\r\n");
    out.append(part);
    out.append("\r\n");
}

fn header_value(headers: u8[:], name: u8[:]) -> u8[>..] {
    var value:  u8[>..] = [];
    var marker: u8[>..] = [];
    marker.append(name);
    marker.append(": ");
    let start = find(headers, marker);
    if start < 0 { return value; }
    let value_start = start + marker.len;
    var value_end = find(headers[value_start..], "\r\n");
    if value_end < 0 {
        value_end = headers.len - value_start;
    }
    value.append(headers[value_start..value_start + value_end]);
    return value;
}

fn json_int(body: u8[:], name: u8[:]) -> i64, bool {
    var marker: u8[>..] = [];
    marker.append("\"");
    marker.append(name);
    marker.append("\":");
    let start = find(body, marker);
    if start < 0 { return 0, false; }
    var index = start + marker.len;
    while index < body.len && body[index] == ' ' {
        index += 1;
    }
    var end = index;
    if end < body.len && body[end] == '-' { end += 1; }
    while end < body.len && body[end] >= '0' && body[end] <= '9' {
        end += 1;
    }
    if end == index { return 0, false; }
    return parse_int(body[index..end]);
}

fn json_text(body: u8[:], name: u8[:]) -> u8[>..], bool {
    var text:   u8[>..] = [];
    var marker: u8[>..] = [];
    marker.append("\"");
    marker.append(name);
    marker.append("\":\"");
    let start = find(body, marker);
    if start < 0 { return text, false; }
    var index = start + marker.len;
    while index < body.len {
        if body[index] == '\\' && index + 1 < body.len {
            text.push(body[index]);
            text.push(body[index + 1]);
            index += 2;
        } else if body[index] == '"' {
            return text, true;
        } else {
            text.push(body[index]);
            index += 1;
        }
    }
    return text, false;
}

fn message_body(message_id: i64, chat_id: i64,
                text: const u8[:]) -> u8[>..] {
    var body: u8[>..] = [];
    body.append("{\"ok\": true, \"result\": {\"message_id\": ");
    format(body, message_id);
    body.append(", \"date\": 1700000000, \"chat\": {\"id\": ");
    format(body, chat_id);
    body.append(", \"type\": \"private\"}, \"text\": \"");
    body.append(text);
    body.append("\"}}");
    return body;
}

fn not_found(fd: i32) -> bool {
    return reply_json(fd, 404, "Not Found",
        "{\"ok\": false, \"error_code\": 404, \"description\": \"Not Found\"}", false);
}

fn handle_get(fd: i32, path: u8[:]) -> bool {
    if path == "/__stats" {
        var body: u8[>..] = [];
        body.append("{\"connections\": ");
        format(body, connections);
        body.append(", \"requests\": ");
        format(body, requests);
        body.append("}");
        reply_json(fd, 200, "OK", body, false);
        return false;
    }
    if path == "/file/bot123456:ABC-DEF/photos/mock.jpg" {
        reply(fd, 200, "OK", "mock-file-bytes", "image/jpeg", false);
        return false;
    }
    not_found(fd);
    return false;
}

fn handle_send_message(fd: i32, body: u8[:]) -> bool {
    let chat_id, chat_ok = json_int(body, "chat_id");
    if chat_ok && chat_id == 404404 {
        reply_json(fd, 400, "Bad Request",
            "{\"ok\": false, \"error_code\": 400, \"description\": \"Bad Request: chat not found\"}", false);
        return false;
    }
    let text, text_ok = json_text(body, "text");
    if text_ok && text == "chunked" {
        reply_chunked(fd, message_body(79, chat_id, text));
        return false;
    }
    if text_ok && text == "close-after" {
        reply_json(fd, 200, "OK", message_body(80, chat_id, text),
                   true);
        return true;
    }
    if text_ok && text == "drop-after" {
        reply_json(fd, 200, "OK", message_body(81, chat_id, text),
                   false);
        return true;
    }
    reply_json(fd, 200, "OK", message_body(77, chat_id, text), false);
    return false;
}

fn handle_post(fd: i32, path: u8[:], headers: u8[:],
               body: u8[:]) -> bool {
    if ends_with(path, "/getMe") {
        reply_json(fd, 200, "OK",
            "{\"ok\": true, \"result\": {\"id\": 123456, \"is_bot\": true, \"first_name\": \"GooseGram Mock\", \"username\": \"GooseGramMockBot\", \"can_join_groups\": true}}", false);
        return false;
    }
    if ends_with(path, "/sendMessage") {
        return handle_send_message(fd, body);
    }
    if ends_with(path, "/sendPhoto") {
        let content_type = header_value(headers, "Content-Type");
        if find(content_type, "multipart/form-data") < 0 {
            reply_json(fd, 400, "Bad Request",
                "{\"ok\": false, \"error_code\": 400, \"description\": \"expected multipart\"}", false);
            return false;
        }
        if find(body, "filename=\"gambar.jpg\"") < 0 ||
           find(body, "fake-jpeg-bytes") < 0 {
            reply_json(fd, 400, "Bad Request",
                "{\"ok\": false, \"error_code\": 400, \"description\": \"upload body incomplete\"}", false);
            return false;
        }
        reply_json(fd, 200, "OK",
            "{\"ok\": true, \"result\": {\"message_id\": 78, \"date\": 1700000000, \"chat\": {\"id\": 42, \"type\": \"private\"}, \"photo\": [{\"file_id\": \"mock-photo\", \"file_unique_id\": \"mp1\", \"width\": 10, \"height\": 10}]}}", false);
        return false;
    }
    if ends_with(path, "/getFile") {
        reply_json(fd, 200, "OK",
            "{\"ok\": true, \"result\": {\"file_id\": \"mock-file\", \"file_unique_id\": \"mf1\", \"file_size\": 15, \"file_path\": \"photos/mock.jpg\"}}", false);
        return false;
    }
    not_found(fd);
    return false;
}

fn handle_request(fd: i32, headers: u8[:], body: u8[:]) -> bool {
    requests += 1;
    let first_space = find(headers, " ");
    if first_space < 0 { return true; }
    let rest = headers[first_space + 1..];
    let second_space = find(rest, " ");
    if second_space < 0 { return true; }
    let method = headers[..first_space];
    let path = rest[..second_space];
    if method == "GET" {
        return handle_get(fd, path);
    }
    if method == "POST" {
        return handle_post(fd, path, headers, body);
    }
    not_found(fd);
    return false;
}

fn serve_connection(fd: i32) {
    var buffer: u8[>..] = [];
    while true {
        let header_end = find(buffer, "\r\n\r\n");
        if header_end >= 0 {
            let headers = buffer[..header_end];
            let length_text = header_value(headers, "Content-Length");
            var content_length: i64 = 0;
            if length_text.len > 0 {
                let parsed, parsed_ok = parse_int(length_text);
                if parsed_ok && parsed > 0 {
                    content_length = parsed;
                }
            }
            let total = header_end + 4 + content_length;
            if buffer.len >= total {
                var body: u8[>..] = [];
                body.append(buffer[header_end + 4..total]);
                var headers_copy: u8[>..] = [];
                headers_copy.append(headers);
                var leftover: u8[>..] = [];
                leftover.append(buffer[total..]);
                buffer = [];
                buffer.append(leftover);
                if handle_request(fd, headers_copy, body) {
                    return;
                }
                continue;
            }
        }
        var chunk: u8[8192] = [0; 8192];
        let count = mock_read(fd, chunk[0], 8192);
        if count <= 0 { return; }
        buffer.append(chunk[..count]);
    }
}

fn main() {
    var port: i64 = 18080;
    if arg_count() > 1 {
        var port_text: u8[>..] = [];
        arg(1, port_text);
        let parsed, parsed_ok = parse_int(port_text);
        if parsed_ok && parsed > 0 { port = parsed; }
    }
    let server = mock_socket(2, 1, 0);
    if server < 0 {
        print("socket failed");
        exit(1);
    }
    var one: u8[4] = [1, 0, 0, 0];
    mock_setsockopt(server, 1, 2, one[0], 4);
    var address: u8[16] = [0; 16];
    address[0] = 2;
    address[2] = ((port >> 8) & 0xff) as! u8;
    address[3] = (port & 0xff) as! u8;
    address[4] = 127;
    address[7] = 1;
    if mock_bind(server, address[0], 16) != 0 {
        print("bind failed");
        exit(1);
    }
    if mock_listen(server, 16) != 0 {
        print("listen failed");
        exit(1);
    }
    print("ready");
    flush_stdout();
    while true {
        var peer:        u8[16] = [0; 16];
        var peer_length: u8[4]  = [16, 0, 0, 0];
        let client = mock_accept(server, peer[0], peer_length[0]);
        if client < 0 { continue; }
        connections += 1;
        serve_connection(client);
        mock_close(client);
    }
}
