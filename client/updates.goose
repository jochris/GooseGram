import os;

namespace goosegram;

fn get_updates(bot: Bot&, options: GetUpdatesOptions)
    -> Update[>..], TgError {
    var updates: Update[>..] = [];
    var params = params_new();
    param_int(params, "offset", options.offset);
    var limit = options.limit;
    if limit <= 0 { limit = 100; }
    if limit > 100 { limit = 100; }
    param_int(params, "limit", limit);
    let timeout_s = if options.timeout_s >= 0 {
        options.timeout_s
    } else {
        bot.options.poll_timeout_s
    };
    param_int(params, "timeout", timeout_s);
    if options.allowed_updates.len > 0 {
        let allowed = allowed_updates_json(options.allowed_updates);
        param_raw(params, "allowed_updates", allowed);
    }
    let saved_timeout = bot.options.timeout_ms;
    let needed_timeout = (timeout_s + 10) * 1000;
    if needed_timeout > bot.options.timeout_ms {
        bot.options.timeout_ms = needed_timeout;
    }
    let result, error = call_params(bot, "getUpdates", params);
    bot.options.timeout_ms = saved_timeout;
    if !error_is_none(error) { return updates, error; }
    let parsed_updates, parsed = parse_updates(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected an update list result");
        bot_set_error(bot, protocol);
        return updates, protocol;
    }
    return parsed_updates, no_error();
}

fn poll_updates(bot: Bot&) -> Update[>..], TgError {
    var options = GetUpdatesOptions {};
    options.offset = bot.offset;
    options.timeout_s = bot.options.poll_timeout_s;
    let updates, error = get_updates(bot, options);
    if error_is_none(error) && updates.len > 0 {
        bot.offset = updates[updates.len - 1].update_id + 1;
    }
    return updates, error;
}

fn poll_updates_allowed(bot: Bot&, allowed_updates: u8[:])
    -> Update[>..], TgError {
    var options = GetUpdatesOptions {};
    options.offset = bot.offset;
    options.timeout_s = bot.options.poll_timeout_s;
    options.allowed_updates = trunc_str(allowed_updates, 512);
    let updates, error = get_updates(bot, options);
    if error_is_none(error) && updates.len > 0 {
        bot.offset = updates[updates.len - 1].update_id + 1;
    }
    return updates, error;
}

fn confirm_updates(bot: Bot&, updates: Update[:]) {
    if updates.len > 0 {
        let next = updates[updates.len - 1].update_id + 1;
        if next > bot.offset {
            bot.offset = next;
        }
    }
}

fn set_webhook(bot: Bot&, options: WebhookOptions) -> bool, TgError {
    if options.certificate_path.len > 0 {
        var certificate: u8[>..] = [];
        if !read_file(options.certificate_path, certificate) {
            let failed = tg_error(ErrorKind.InvalidArgument,
                                  "certificate file cannot be read");
            bot_set_error(bot, failed);
            return false, failed;
        }
        var multipart = multipart_new();
        multipart_field(multipart, "url", options.url);
        multipart_field_if(multipart, "ip_address",
                           options.ip_address);
        multipart_int_if(multipart, "max_connections",
                         options.max_connections);
        if options.allowed_updates.len > 0 {
            let allowed =
                allowed_updates_json(options.allowed_updates);
            multipart_field(multipart, "allowed_updates", allowed);
        }
        multipart_bool_if(multipart, "drop_pending_updates",
                          options.drop_pending_updates);
        multipart_field_if(multipart, "secret_token",
                           options.secret_token);
        multipart_file(multipart, "certificate", "certificate.pem",
                       "application/x-pem-file", certificate);
        let result, error = call_multipart(bot, "setWebhook",
                                           multipart);
        if !error_is_none(error) { return false, error; }
        let value, found = result_as_bool(result);
        return found && value, no_error();
    }
    var params = params_new();
    param_str(params, "url", options.url);
    param_str_if(params, "ip_address", options.ip_address);
    param_int_if(params, "max_connections", options.max_connections);
    if options.allowed_updates.len > 0 {
        let allowed = allowed_updates_json(options.allowed_updates);
        param_raw(params, "allowed_updates", allowed);
    }
    param_bool_if(params, "drop_pending_updates",
                  options.drop_pending_updates);
    param_str_if(params, "secret_token", options.secret_token);
    return call_bool_params(bot, "setWebhook", params);
}

fn set_webhook_url(bot: Bot&, url: u8[:]) -> bool, TgError {
    var options = WebhookOptions {};
    options.url = trunc_str(url, 512);
    return set_webhook(bot, options);
}

fn delete_webhook(bot: Bot&,
                  drop_pending_updates: bool = false)
    -> bool, TgError {
    var params = params_new();
    param_bool_if(params, "drop_pending_updates",
                  drop_pending_updates);
    return call_bool_params(bot, "deleteWebhook", params);
}

fn get_webhook_info(bot: Bot&) -> WebhookInfo, TgError {
    let result, error = call_no_params(bot, "getWebhookInfo");
    if !error_is_none(error) { return WebhookInfo {}, error; }
    let info, parsed = parse_webhook_info(result);
    if !parsed {
        let protocol = tg_error(ErrorKind.Protocol,
                                "expected a webhook info result");
        bot_set_error(bot, protocol);
        return WebhookInfo {}, protocol;
    }
    return info, no_error();
}

fn parse_webhook_update(body: u8[:]) -> Update, bool {
    return parse_update(body);
}

fn webhook_secret_matches(header_value: u8[:],
                          expected_secret: u8[:]) -> bool {
    if expected_secret.len == 0 { return true; }
    if header_value.len != expected_secret.len { return false; }
    var difference: i64 = 0;
    for i in header_value.len {
        difference |= header_value[i] ^ expected_secret[i];
    }
    return difference == 0;
}
