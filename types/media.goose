import std;

namespace goosegram;

struct PhotoSize {
    file_id:        u8[..256] = "",
    file_unique_id: u8[..128] = "",
    width:          i64       = 0,
    height:         i64       = 0,
    file_size:      i64       = 0,
}

struct Audio {
    file_id:        u8[..256] = "",
    file_unique_id: u8[..128] = "",
    duration:       i64       = 0,
    performer:      u8[..256] = "",
    title:          u8[..256] = "",
    file_name:      u8[..256] = "",
    mime_type:      u8[..128] = "",
    file_size:      i64       = 0,
    thumbnail:      PhotoSize = PhotoSize {},
    has_thumbnail:  bool      = false,
}

struct Document {
    file_id:        u8[..256] = "",
    file_unique_id: u8[..128] = "",
    file_name:      u8[..256] = "",
    mime_type:      u8[..128] = "",
    file_size:      i64       = 0,
    thumbnail:      PhotoSize = PhotoSize {},
    has_thumbnail:  bool      = false,
}

struct Video {
    file_id:        u8[..256] = "",
    file_unique_id: u8[..128] = "",
    width:          i64       = 0,
    height:         i64       = 0,
    duration:       i64       = 0,
    file_name:      u8[..256] = "",
    mime_type:      u8[..128] = "",
    file_size:      i64       = 0,
    thumbnail:      PhotoSize = PhotoSize {},
    has_thumbnail:  bool      = false,
}

struct Animation {
    file_id:        u8[..256] = "",
    file_unique_id: u8[..128] = "",
    width:          i64       = 0,
    height:         i64       = 0,
    duration:       i64       = 0,
    file_name:      u8[..256] = "",
    mime_type:      u8[..128] = "",
    file_size:      i64       = 0,
    thumbnail:      PhotoSize = PhotoSize {},
    has_thumbnail:  bool      = false,
}

struct Voice {
    file_id:        u8[..256] = "",
    file_unique_id: u8[..128] = "",
    duration:       i64       = 0,
    mime_type:      u8[..128] = "",
    file_size:      i64       = 0,
}

struct VideoNote {
    file_id:        u8[..256] = "",
    file_unique_id: u8[..128] = "",
    length:         i64       = 0,
    duration:       i64       = 0,
    file_size:      i64       = 0,
    thumbnail:      PhotoSize = PhotoSize {},
    has_thumbnail:  bool      = false,
}

struct Sticker {
    file_id:        u8[..256] = "",
    file_unique_id: u8[..128] = "",
    type_name:      u8[..32]  = "",
    width:          i64       = 0,
    height:         i64       = 0,
    is_animated:    bool      = false,
    is_video:       bool      = false,
    emoji:          u8[..16]  = "",
    set_name:       u8[..128] = "",
    file_size:      i64       = 0,
    thumbnail:      PhotoSize = PhotoSize {},
    has_thumbnail:  bool      = false,
}

struct TgFile {
    file_id:        u8[..256] = "",
    file_unique_id: u8[..128] = "",
    file_size:      i64       = 0,
    file_path:      u8[..512] = "",
}

fn photo_largest(photos: PhotoSize[:]) -> PhotoSize, bool {
    if photos.len == 0 { return PhotoSize {}, false; }
    var best = photos[0];
    var best_area = best.width * best.height;
    for i in 1..photos.len {
        let area = photos[i].width * photos[i].height;
        if area > best_area {
            best = photos[i];
            best_area = area;
        }
    }
    return best, true;
}

fn mime_from_filename(filename: u8[:]) -> u8[:] {
    if ends_with(filename, ".jpg") || ends_with(filename, ".jpeg") {
        return "image/jpeg";
    }
    if ends_with(filename, ".png") { return "image/png"; }
    if ends_with(filename, ".gif") { return "image/gif"; }
    if ends_with(filename, ".webp") { return "image/webp"; }
    if ends_with(filename, ".mp4") { return "video/mp4"; }
    if ends_with(filename, ".mov") { return "video/quicktime"; }
    if ends_with(filename, ".webm") { return "video/webm"; }
    if ends_with(filename, ".mp3") { return "audio/mpeg"; }
    if ends_with(filename, ".ogg") || ends_with(filename, ".oga") {
        return "audio/ogg";
    }
    if ends_with(filename, ".opus") { return "audio/opus"; }
    if ends_with(filename, ".m4a") { return "audio/mp4"; }
    if ends_with(filename, ".wav") { return "audio/wav"; }
    if ends_with(filename, ".pdf") { return "application/pdf"; }
    if ends_with(filename, ".zip") { return "application/zip"; }
    if ends_with(filename, ".txt") { return "text/plain"; }
    if ends_with(filename, ".tgs") { return "application/x-tgsticker"; }
    return "application/octet-stream";
}
