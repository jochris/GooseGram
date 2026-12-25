namespace goosegram;

struct Game {
    title:         u8[..256]       = "",
    description:   u8[..1024]      = "",
    photo:         PhotoSize[..12] = [PhotoSize {}; 12],
    photo_count:   i64             = 0,
    text:          u8[..4096]      = "",
    animation:     Animation       = Animation {},
    has_animation: bool            = false,
}

struct GameHighScore {
    position: i64  = 0,
    user:     User = User {},
    score:    i64  = 0,
}

fn callback_is_game(query: CallbackQuery&) -> bool {
    return query.game_short_name.len > 0;
}
