import goosegram from "../";
import os;
import std;

fn main() {
    var bot, bot_ok = goosegram::bot_from_env();
    if !bot_ok || arg_count() < 2 {
        print("usage: set BOT_TOKEN, then goose ",
              "examples/payment.goose -- <chat-id>");
        exit(1);
    }
    var chat_text: u8[>..] = [];
    arg(1, chat_text);
    let chat_value, chat_ok = parse_int(chat_text);
    if !chat_ok {
        print("chat id must be a number");
        exit(1);
    }
    let chat = goosegram::chat_id(chat_value);
    let prices = [goosegram::labeled_price("Premium", 100)];
    let sent, send_error = goosegram::send_invoice(
        bot, chat, "Premium", "Premium selama sebulan",
        "premium-1", "XTR", prices);
    if !goosegram::error_is_none(send_error) {
        print("sendInvoice failed: ",
              goosegram::error_describe(send_error));
        exit(1);
    }
    print("sent invoice message ", sent.message_id);
    let link, link_error = goosegram::create_invoice_link(
        bot, "Premium", "Premium selama sebulan",
        "premium-1", "XTR", prices);
    if !goosegram::error_is_none(link_error) {
        print("createInvoiceLink failed: ",
              goosegram::error_describe(link_error));
        exit(1);
    }
    print("invoice link: ", link);
}
