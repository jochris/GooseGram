namespace goosegram;

var mock_statuses:             i64[>..] = [];
var mock_bodies:               u8[>..]  = [];
var mock_body_starts:          i64[>..] = [];
var mock_body_lengths:         i64[>..] = [];
var mock_next:                 i64      = 0;
var mock_request_paths:        u8[>..]  = [];
var mock_request_path_starts:  i64[>..] = [];
var mock_request_path_lengths: i64[>..] = [];
var mock_request_bodies:       u8[>..]  = [];
var mock_request_body_starts:  i64[>..] = [];
var mock_request_body_lengths: i64[>..] = [];
var mock_request_types:        u8[>..]  = [];
var mock_request_type_starts:  i64[>..] = [];
var mock_request_type_lengths: i64[>..] = [];

fn mock_reset() {
    mock_statuses = [];
    mock_bodies = [];
    mock_body_starts = [];
    mock_body_lengths = [];
    mock_next = 0;
    mock_request_paths = [];
    mock_request_path_starts = [];
    mock_request_path_lengths = [];
    mock_request_bodies = [];
    mock_request_body_starts = [];
    mock_request_body_lengths = [];
    mock_request_types = [];
    mock_request_type_starts = [];
    mock_request_type_lengths = [];
}

fn mock_push(status: i64, body: u8[:]) {
    mock_statuses.push(status);
    mock_body_starts.push(mock_bodies.len);
    mock_body_lengths.push(body.len);
    mock_bodies.append(body);
}

fn mock_push_ok(result_json: u8[:]) {
    var body: u8[>..] = [];
    body.append("{\"ok\":true,\"result\":");
    body.append(result_json);
    body.append("}");
    mock_push(200, body);
}

fn mock_push_error(code: i64, description: u8[:],
                   retry_after: i64 = 0) {
    var body: u8[>..] = [];
    body.append("{\"ok\":false,\"error_code\":");
    format(body, code);
    body.append(",\"description\":");
    var quoted: u8[>..] = [];
    quoted.append("\"");
    for i in description.len {
        let byte = description[i];
        if byte == '"' || byte == '\\' {
            quoted.push('\\');
        }
        quoted.push(byte);
    }
    quoted.append("\"");
    body.append(quoted);
    if retry_after > 0 {
        body.append(",\"parameters\":{\"retry_after\":");
        format(body, retry_after);
        body.append("}");
    }
    body.append("}");
    mock_push(code, body);
}

fn mock_remaining() -> i64 {
    return mock_statuses.len - mock_next;
}

fn mock_request_count() -> i64 {
    return mock_request_path_starts.len;
}

fn mock_slice(buffer: u8[:], starts: i64[:], lengths: i64[:],
              index: i64) -> u8[>..], bool {
    var out: u8[>..] = [];
    if index < 0 || index >= starts.len { return out, false; }
    let start = starts[index];
    let length = lengths[index];
    if start < 0 || length < 0 || start + length > buffer.len {
        return out, false;
    }
    out.append(buffer[start..start + length]);
    return out, true;
}

fn mock_request_path(index: i64) -> u8[>..], bool {
    return mock_slice(mock_request_paths, mock_request_path_starts,
                      mock_request_path_lengths, index);
}

fn mock_request_body(index: i64) -> u8[>..], bool {
    return mock_slice(mock_request_bodies, mock_request_body_starts,
                      mock_request_body_lengths, index);
}

fn mock_request_content_type(index: i64) -> u8[>..], bool {
    return mock_slice(mock_request_types, mock_request_type_starts,
                      mock_request_type_lengths, index);
}

fn mock_last_request_path() -> u8[>..], bool {
    return mock_request_path(mock_request_count() - 1);
}

fn mock_last_request_body() -> u8[>..], bool {
    return mock_request_body(mock_request_count() - 1);
}

fn mock_record(path: u8[:], body: const u8[:], content_type: u8[:]) {
    mock_request_path_starts.push(mock_request_paths.len);
    mock_request_path_lengths.push(path.len);
    mock_request_paths.append(path);
    mock_request_body_starts.push(mock_request_bodies.len);
    mock_request_body_lengths.push(body.len);
    mock_request_bodies.append(body);
    mock_request_type_starts.push(mock_request_types.len);
    mock_request_type_lengths.push(content_type.len);
    mock_request_types.append(content_type);
}

fn mock_respond(path: u8[:], body: const u8[:],
                content_type: u8[:]) -> i64, u8[>..], bool {
    mock_record(path, body, content_type);
    if mock_next >= mock_statuses.len {
        var empty: u8[>..] = [];
        empty.append(
            "{\"ok\":false,\"error_code\":500,\"description\":");
        empty.append("\"mock response queue is empty\"}");
        return 500, empty, true;
    }
    let status = mock_statuses[mock_next];
    let response, found = mock_slice(mock_bodies, mock_body_starts,
                                     mock_body_lengths, mock_next);
    mock_next += 1;
    if !found {
        return 500, response, false;
    }
    return status, response, true;
}
