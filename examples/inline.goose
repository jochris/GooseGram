import goosegram from "../";
import os;
import std;

fn main() {
    var bot, bot_ok = goosegram::bot_from_env();
    if !bot_ok || arg_count() < 2 {
        print("usage: BOT_TOKEN=<token> goose run ",
              "examples/inline.goose -- <inline-query-id>");
        exit(1);
    }
    var query_id: u8[>..] = [];
    arg(1, query_id);
    let answered, error = goosegram::answer_inline_query(
        bot, query_id, [
            goosegram::inline_article(
                "article-1", "GooseGram",
                "Telegram Bot API library for Goose"),
            goosegram::inline_location(
                "location-1", -2.9761, 104.7754, "Palembang"),
            goosegram::inline_contact(
                "contact-1", "+6281234567890", "Astralune"),
        ]);
    if !goosegram::error_is_none(error) {
        print("answerInlineQuery failed: ",
              goosegram::error_describe(error));
        exit(1);
    }
    print("answered inline query: ", answered);
}
