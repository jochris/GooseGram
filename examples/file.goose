import goosegram from "../";
import os;
import std;

fn main() {
    var bot, bot_ok = goosegram::bot_from_env();
    if !bot_ok || arg_count() < 3 {
        print("usage: BOT_TOKEN=... goose run ",
              "examples/file.goose -- <file-id> <destination>");
        exit(1);
    }
    var file_id: u8[>..] = [];
    arg(1, file_id);
    var destination: u8[>..] = [];
    arg(2, destination);
    let file, error =
        goosegram::download_file_to(bot, file_id, destination);
    if !goosegram::error_is_none(error) {
        print("download failed: ", goosegram::error_describe(error));
        exit(1);
    }
    print("downloaded ", file.file_path, " (", file.file_size,
          " bytes) to ", destination);
}
