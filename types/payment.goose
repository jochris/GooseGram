namespace goosegram;

struct LabeledPrice {
    label:  u8[..128] = "",
    amount: i64       = 0,
}

fn labeled_price(label: u8[:], amount: i64) -> LabeledPrice {
    var price = LabeledPrice {};
    price.label = trunc_str(label, 128);
    price.amount = amount;
    return price;
}

fn labeled_prices_json(out: u8[>..]&, prices: LabeledPrice[:]) {
    out.append("[");
    for i in prices.len {
        if i > 0 { out.append(","); }
        var params = params_new();
        param_str(params, "label", prices[i].label);
        param_int(params, "amount", prices[i].amount);
        out.append(params_finish(params));
    }
    out.append("]");
}

fn invoice_total(prices: LabeledPrice[:]) -> i64 {
    var total: i64 = 0;
    for i in prices.len {
        total += prices[i].amount;
    }
    return total;
}

struct ShippingOption {
    id:          u8[..128]          = "",
    title:       u8[..128]          = "",
    prices:      LabeledPrice[..16] = [LabeledPrice {}; 16],
    price_count: i64                = 0,
}

fn shipping_option(id: u8[:], title: u8[:],
                   prices: LabeledPrice[:]) -> ShippingOption {
    var option = ShippingOption {};
    option.id = trunc_str(id, 128);
    option.title = trunc_str(title, 128);
    var count = prices.len;
    if count > 16 { count = 16; }
    for i in count {
        option.prices[i] = prices[i];
    }
    option.price_count = count;
    return option;
}

fn shipping_options_json(out: u8[>..]&,
                         options: ShippingOption[:]) {
    out.append("[");
    for i in options.len {
        if i > 0 { out.append(","); }
        var prices: u8[>..] = [];
        labeled_prices_json(
            prices, options[i].prices[..options[i].price_count]);
        var params = params_new();
        param_str(params, "id", options[i].id);
        param_str(params, "title", options[i].title);
        param_raw(params, "prices", prices);
        out.append(params_finish(params));
    }
    out.append("]");
}

struct Invoice {
    title:           u8[..128] = "",
    description:     u8[..512] = "",
    start_parameter: u8[..128] = "",
    currency:        u8[..16]  = "",
    total_amount:    i64       = 0,
}

struct SuccessfulPayment {
    currency:                     u8[..16]  = "",
    total_amount:                 i64       = 0,
    invoice_payload:              u8[..512] = "",
    subscription_expiration_date: i64       = 0,
    is_recurring:                 bool      = false,
    is_first_recurring:           bool      = false,
    shipping_option_id:           u8[..128] = "",
    order_info:                   OrderInfo = OrderInfo {},
    has_order_info:               bool      = false,
    telegram_payment_charge_id:   u8[..256] = "",
    provider_payment_charge_id:   u8[..256] = "",
}

struct RefundedPayment {
    currency:                   u8[..16]  = "",
    total_amount:               i64       = 0,
    invoice_payload:            u8[..512] = "",
    telegram_payment_charge_id: u8[..256] = "",
    provider_payment_charge_id: u8[..256] = "",
}

struct TransactionPartner {
    type_name:                     u8[..32]  = "",
    user:                          User      = User {},
    has_user:                      bool      = false,
    chat:                          Chat      = Chat {},
    has_chat:                      bool      = false,
    withdrawal_state_type:         u8[..32]  = "",
    invoice_payload:               u8[..512] = "",
    subscription_period:           i64       = 0,
    paid_media_payload:            u8[..512] = "",
    premium_subscription_duration: i64       = 0,
    gift_name:                     u8[..128] = "",
}

struct StarTransaction {
    id:              u8[..256]          = "",
    amount:          i64                = 0,
    nanostar_amount: i64                = 0,
    date:            i64                = 0,
    source:          TransactionPartner = TransactionPartner {},
    has_source:      bool               = false,
    receiver:        TransactionPartner = TransactionPartner {},
    has_receiver:    bool               = false,
}
