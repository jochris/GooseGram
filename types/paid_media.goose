namespace goosegram;

struct PaidMediaPurchased {
    from:               User      = User {},
    paid_media_payload: u8[..512] = "",
}

struct ShippingAddress {
    country_code: u8[..8]   = "",
    state:        u8[..128] = "",
    city:         u8[..128] = "",
    street_line1: u8[..256] = "",
    street_line2: u8[..256] = "",
    post_code:    u8[..32]  = "",
}

struct OrderInfo {
    name:                 u8[..256]       = "",
    phone_number:         u8[..32]        = "",
    email:                u8[..256]       = "",
    shipping_address:     ShippingAddress = ShippingAddress {},
    has_shipping_address: bool            = false,
}

struct ShippingQuery {
    id:               u8[..128]       = "",
    from:             User            = User {},
    invoice_payload:  u8[..512]       = "",
    shipping_address: ShippingAddress = ShippingAddress {},
}

struct PreCheckoutQuery {
    id:                 u8[..128] = "",
    from:               User      = User {},
    currency:           u8[..16]  = "",
    total_amount:       i64       = 0,
    invoice_payload:    u8[..512] = "",
    shipping_option_id: u8[..128] = "",
    order_info:         OrderInfo = OrderInfo {},
    has_order_info:     bool      = false,
}
