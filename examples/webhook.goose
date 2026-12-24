import goosegram from "../";
import os;
import std;

fn main() {
    var bot, bot_ok = goosegram::bot_from_env();
    if !bot_ok || arg_count() < 2 {
        print("usage: BOT_TOKEN=... goose run ",
              "examples/webhook.goose -- info");
        print("       BOT_TOKEN=... goose run ",
              "examples/webhook.goose -- set https://example.com/hook");
        print("       BOT_TOKEN=... goose run ",
              "examples/webhook.goose -- delete");
        exit(1);
    }
    var action: u8[>..] = [];
    arg(1, action);
    if action == "info" {
        let info, error = goosegram::get_webhook_info(bot);
        if !goosegram::error_is_none(error) {
            print("getWebhookInfo failed: ",
                  goosegram::error_describe(error));
            exit(1);
        }
        print("url: ", info.url);
        print("pending updates: ", info.pending_update_count);
        print("max connections: ", info.max_connections);
        print("allowed updates: ", info.allowed_updates);
        if info.last_error_message.len > 0 {
            print("last error: ", info.last_error_message);
        }
        return;
    }
    if action == "set" {
        if arg_count() < 3 {
            print("webhook url is required");
            exit(1);
        }
        var url: u8[>..] = [];
        arg(2, url);
        var secret: u8[>..] = [];
        env("WEBHOOK_SECRET", secret);
        var options = goosegram::WebhookOptions {};
        options.url = goosegram::trunc_str(url, 512);
        options.secret_token = goosegram::trunc_str(secret, 256);
        options.allowed_updates =
            goosegram::trunc_str("message,callback_query", 512);
        let ok, error = goosegram::set_webhook(bot, options);
        if !ok {
            print("setWebhook failed: ",
                  goosegram::error_describe(error));
            exit(1);
        }
        print("webhook set");
        return;
    }
    if action == "delete" {
        let ok, error = goosegram::delete_webhook(bot, false);
        if !ok {
            print("deleteWebhook failed: ",
                  goosegram::error_describe(error));
            exit(1);
        }
        print("webhook deleted");
        return;
    }
    print("unknown action: ", action);
    exit(1);
}
