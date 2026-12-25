namespace goosegram;

struct InvoiceOptions {
    provider_token:                u8[..256]  = "",
    max_tip_amount:                i64        = 0,
    suggested_tip_amounts:         i64[..8]   = [0; 8],
    suggested_tip_count:           i64        = 0,
    subscription_period:           i64        = 0,
    start_parameter:               u8[..128]  = "",
    provider_data:                 u8[..2048] = "",
    photo_url:                     u8[..512]  = "",
    photo_size:                    i64        = 0,
    photo_width:                   i64        = 0,
    photo_height:                  i64        = 0,
    need_name:                     bool       = false,
    need_phone_number:             bool       = false,
    need_email:                    bool       = false,
    need_shipping_address:         bool       = false,
    send_phone_number_to_provider: bool       = false,
    send_email_to_provider:        bool       = false,
    is_flexible:                   bool       = false,
    message_thread_id:             i64        = 0,
    disable_notification:          bool       = false,
    protect_content:               bool       = false,
    allow_paid_broadcast:          bool       = false,
    message_effect_id:             u8[..128]  = "",
    reply_to_message_id:           i64        = 0,
    reply_markup:                  u8[..8192] = "",
    business_connection_id:        u8[..128]  = "",
}

fn invoice_options_with_tips(options: InvoiceOptions,
                             tips: i64[:]) -> InvoiceOptions {
    var out = options;
    var count = tips.len;
    if count > 8 { count = 8; }
    out.suggested_tip_count = count;
    for i in count {
        out.suggested_tip_amounts[i] = tips[i];
    }
    return out;
}

fn invoice_validate(title: u8[:], description: u8[:],
                    payload: u8[:], currency: u8[:],
                    prices: LabeledPrice[:]) -> TgError {
    if title.len == 0 {
        return tg_error(ErrorKind.InvalidArgument,
                        "invoice title is required");
    }
    if description.len == 0 {
        return tg_error(ErrorKind.InvalidArgument,
                        "invoice description is required");
    }
    if payload.len == 0 {
        return tg_error(ErrorKind.InvalidArgument,
                        "invoice payload is required");
    }
    if currency.len == 0 {
        return tg_error(ErrorKind.InvalidArgument,
                        "invoice currency is required");
    }
    if prices.len == 0 {
        return tg_error(ErrorKind.InvalidArgument,
                        "invoice prices are required");
    }
    for i in prices.len {
        if prices[i].label.len == 0 {
            return tg_error(ErrorKind.InvalidArgument,
                            "invoice price label is required");
        }
    }
    if currency == "XTR" && prices.len != 1 {
        return tg_error(ErrorKind.InvalidArgument,
                        "XTR invoices require exactly one price");
    }
    return no_error();
}

fn params_invoice_options(params: Params&, options: InvoiceOptions,
                          include_start_parameter: bool) {
    param_int_if(params, "max_tip_amount", options.max_tip_amount);
    var tip_count = options.suggested_tip_count;
    if tip_count > 8 { tip_count = 8; }
    if tip_count > 0 {
        var tips: u8[>..] = [];
        tips.append("[");
        for i in tip_count {
            if i > 0 { tips.append(","); }
            format(tips, options.suggested_tip_amounts[i]);
        }
        tips.append("]");
        param_raw(params, "suggested_tip_amounts", tips);
    }
    if include_start_parameter {
        param_str_if(params, "start_parameter",
                     options.start_parameter);
    }
    param_str_if(params, "provider_data", options.provider_data);
    param_str_if(params, "photo_url", options.photo_url);
    param_int_if(params, "photo_size", options.photo_size);
    param_int_if(params, "photo_width", options.photo_width);
    param_int_if(params, "photo_height", options.photo_height);
    param_bool_if(params, "need_name", options.need_name);
    param_bool_if(params, "need_phone_number",
                  options.need_phone_number);
    param_bool_if(params, "need_email", options.need_email);
    param_bool_if(params, "need_shipping_address",
                  options.need_shipping_address);
    param_bool_if(params, "send_phone_number_to_provider",
                  options.send_phone_number_to_provider);
    param_bool_if(params, "send_email_to_provider",
                  options.send_email_to_provider);
    param_bool_if(params, "is_flexible", options.is_flexible);
}

fn send_invoice(bot: Bot&, chat: ChatId, title: u8[:],
                description: u8[:], payload: u8[:],
                currency:    u8[:], prices: LabeledPrice[:],
                options: InvoiceOptions = InvoiceOptions {})
    -> Message, TgError {
    let invalid = invoice_validate(title, description, payload,
                                   currency, prices);
    if !error_is_none(invalid) {
        bot_set_error(bot, invalid);
        return Message {}, invalid;
    }
    var prices_json: u8[>..] = [];
    labeled_prices_json(prices_json, prices);
    var params = params_new();
    param_chat(params, "chat_id", chat);
    param_int_if(params, "message_thread_id",
                 options.message_thread_id);
    param_str(params, "title", title);
    param_str(params, "description", description);
    param_str(params, "payload", payload);
    param_str(params, "provider_token", options.provider_token);
    param_str(params, "currency", currency);
    param_raw(params, "prices", prices_json);
    params_invoice_options(params, options, true);
    param_bool_if(params, "disable_notification",
                  options.disable_notification);
    param_bool_if(params, "protect_content", options.protect_content);
    param_bool_if(params, "allow_paid_broadcast",
                  options.allow_paid_broadcast);
    param_str_if(params, "message_effect_id",
                 options.message_effect_id);
    if options.reply_to_message_id != 0 {
        var reply: u8[>..] = [];
        reply.append("{\"message_id\":");
        format(reply, options.reply_to_message_id);
        reply.append("}");
        param_raw(params, "reply_parameters", reply);
    }
    param_raw_if(params, "reply_markup", options.reply_markup);
    return call_message_params(bot, "sendInvoice", params);
}

fn create_invoice_link(bot: Bot&, title: u8[:],
                       description: u8[:], payload: u8[:],
                       currency:    u8[:], prices: LabeledPrice[:],
                       options: InvoiceOptions = InvoiceOptions {})
    -> u8[>..], TgError {
    var empty: u8[>..] = [];
    let invalid = invoice_validate(title, description, payload,
                                   currency, prices);
    if !error_is_none(invalid) {
        bot_set_error(bot, invalid);
        return empty, invalid;
    }
    if options.subscription_period != 0 &&
       (options.subscription_period != 2592000 ||
        currency != "XTR") {
           let failed = tg_error(
               ErrorKind.InvalidArgument,
               "subscription period must be 2592000 with XTR currency");
           bot_set_error(bot, failed);
           return empty, failed;
       }
    var prices_json: u8[>..] = [];
    labeled_prices_json(prices_json, prices);
    var params = params_new();
    param_str_if(params, "business_connection_id",
                 options.business_connection_id);
    param_str(params, "title", title);
    param_str(params, "description", description);
    param_str(params, "payload", payload);
    param_str(params, "provider_token", options.provider_token);
    param_str(params, "currency", currency);
    param_raw(params, "prices", prices_json);
    param_int_if(params, "subscription_period",
                 options.subscription_period);
    params_invoice_options(params, options, false);
    let result, error = call_params(bot, "createInvoiceLink",
                                    params);
    if !error_is_none(error) { return empty, error; }
    let link, parsed = result_as_string(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected an invoice link result");
        bot_set_error(bot, protocol);
        return empty, protocol;
    }
    return link, no_error();
}

fn answer_shipping_query(bot: Bot&, shipping_query_id: u8[:],
                         ok:               bool,
                         shipping_options: ShippingOption[:],
                         error_message: u8[:] = "")
    -> bool, TgError {
    if shipping_query_id.len == 0 {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "shipping query id is required");
        bot_set_error(bot, failed);
        return false, failed;
    }
    if ok && shipping_options.len == 0 {
        let failed = tg_error(
            ErrorKind.InvalidArgument,
            "shipping options are required when ok is true");
        bot_set_error(bot, failed);
        return false, failed;
    }
    if !ok && error_message.len == 0 {
        let failed = tg_error(
            ErrorKind.InvalidArgument,
            "error message is required when ok is false");
        bot_set_error(bot, failed);
        return false, failed;
    }
    var params = params_new();
    param_str(params, "shipping_query_id", shipping_query_id);
    param_bool(params, "ok", ok);
    if ok {
        var options_json: u8[>..] = [];
        shipping_options_json(options_json, shipping_options);
        param_raw(params, "shipping_options", options_json);
    } else {
        param_str(params, "error_message", error_message);
    }
    return call_bool_params(bot, "answerShippingQuery", params);
}

fn answer_shipping_query_ok(bot: Bot&, shipping_query_id: u8[:],
                            shipping_options: ShippingOption[:])
    -> bool, TgError {
    return answer_shipping_query(bot, shipping_query_id, true,
                                 shipping_options);
}

fn answer_shipping_query_error(bot: Bot&, shipping_query_id: u8[:],
                               error_message: u8[:])
    -> bool, TgError {
    var no_options: ShippingOption[>..] = [];
    return answer_shipping_query(bot, shipping_query_id, false,
                                 no_options, error_message);
}

fn answer_pre_checkout_query(bot: Bot&,
                             pre_checkout_query_id: u8[:],
                             ok: bool, error_message: u8[:] = "")
    -> bool, TgError {
    if pre_checkout_query_id.len == 0 {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "pre-checkout query id is required");
        bot_set_error(bot, failed);
        return false, failed;
    }
    if !ok && error_message.len == 0 {
        let failed = tg_error(
            ErrorKind.InvalidArgument,
            "error message is required when ok is false");
        bot_set_error(bot, failed);
        return false, failed;
    }
    var params = params_new();
    param_str(params, "pre_checkout_query_id",
              pre_checkout_query_id);
    param_bool(params, "ok", ok);
    if !ok {
        param_str(params, "error_message", error_message);
    }
    return call_bool_params(bot, "answerPreCheckoutQuery", params);
}

fn answer_pre_checkout_query_ok(bot: Bot&,
                                pre_checkout_query_id: u8[:])
    -> bool, TgError {
    return answer_pre_checkout_query(bot, pre_checkout_query_id,
                                     true);
}

fn answer_pre_checkout_query_error(bot: Bot&,
                                   pre_checkout_query_id: u8[:],
                                   error_message: u8[:])
    -> bool, TgError {
    return answer_pre_checkout_query(bot, pre_checkout_query_id,
                                     false, error_message);
}

fn refund_star_payment(bot: Bot&, user_id: i64,
                       telegram_payment_charge_id: u8[:])
    -> bool, TgError {
    if user_id == 0 {
        let failed = tg_error(ErrorKind.InvalidArgument,
                              "user id is required");
        bot_set_error(bot, failed);
        return false, failed;
    }
    if telegram_payment_charge_id.len == 0 {
        let failed = tg_error(
            ErrorKind.InvalidArgument,
            "telegram payment charge id is required");
        bot_set_error(bot, failed);
        return false, failed;
    }
    var params = params_new();
    param_int(params, "user_id", user_id);
    param_str(params, "telegram_payment_charge_id",
              telegram_payment_charge_id);
    return call_bool_params(bot, "refundStarPayment", params);
}

fn get_star_transactions(bot: Bot&, offset: i64 = 0,
                         limit: i64 = 0)
    -> StarTransaction[>..], TgError {
    var empty: StarTransaction[>..] = [];
    if offset < 0 || limit < 0 {
        let failed = tg_error(
            ErrorKind.InvalidArgument,
            "offset and limit must not be negative");
        bot_set_error(bot, failed);
        return empty, failed;
    }
    var params = params_new();
    param_int_if(params, "offset", offset);
    param_int_if(params, "limit", limit);
    let result, error = call_params(bot, "getStarTransactions",
                                    params);
    if !error_is_none(error) { return empty, error; }
    let transactions, parsed = parse_star_transactions(result);
    if !parsed {
        let protocol = tg_error(
            ErrorKind.Protocol,
            "expected a star transactions result");
        bot_set_error(bot, protocol);
        return empty, protocol;
    }
    return transactions, no_error();
}
