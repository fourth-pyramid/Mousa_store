Update this Flutter app to use the new backend and apply the API changes below. Use the attached Postman collection (Mousa_Store.postman_collection.json) as the source of truth for request and response shapes.

1. Base URL: replace every old API base URL with https://mousa-store.fourthpyramidagcy.com/api/v1, kept in one config file.

2. Remove wholesale/retail mode completely
- Stop sending the Price-Mode header on all requests.
- Remove POST /api/v1/type and all shop_type / wholesale-retail state, models and UI.
- Each variant has one price. Offers use one discount. The response field is still named disscount_price (keep that spelling).
- Remove min_quantity everywhere. Minimum quantity is 1.

3. Cart, favorites, orders
- Cart (/api/v1/carts) is unified, no sale_type. POST body is only { "property_id", "quantity" }.
- Favorites (/api/v1/favorites, /addFavorite, /removeFavorite) are account-level with no type or price_mode. Send only product_id.
- GET /api/v1/orders no longer returns sale_type.
- POST /api/v1/checkouts keeps user_name, user_phone (+2010... or 010...), user_address, governorate_id, with no wholesale limits.

4. Latest products: use GET /api/v1/latest-product (the old latset-product still works, but migrate).

5. Policy pages (CMS)
- GET /api/v1/pages and GET /api/v1/pages/{slug}, no token, with the Accept-Language header (ar or en).
- Slugs: privacy-policy, return-policy, terms-and-conditions, shipping-policy, consumer-protection.
- Response: slug, title, subtitle, updated_at, sections[] (heading, body, points). Missing slug returns 404, handle it.
- Build the policy screens from this data.

6. Checkout
- Coupons: POST /api/v1/coupons/apply. Logged-in: { "code" }. Guest: code plus items [{property_id, quantity}] or subtotal. Success data: code, discount_amount, discount_type, discount_value, subtotal, final_total. Errors return 422 with message, show it.
- GET /api/v1/payment-methods (no auth): render active methods dynamically with name_ar / name_en.
- POST /api/v1/orders/{order_id}/pay with { "method" }. Works for guests. Response has payment_url (currently null), reference_code, payment, provider. If payment_url exists open it in a webview, otherwise show reference_code.
- GET /api/v1/shippings returns shipping, governorate_id, estimated_days, tax per governorate. GET /api/v1/carts?governorate_id=1 returns tax_rate and tax_amount at top level and inside cart. Show shipping, estimated days, tax, discount and final total.
- Guest checkout: POST /api/v1/checkouts works without auth, guests must send items [{property_id, quantity}]. Optional: coupon_code, email or user_email, marketing_opt_in. Response includes success, tax_rate, tax_amount, discount_amount, coupon_code, shipping, estimated_days, order.

7. Notifications and FCM
- GET /api/v1/notifications?page=1&limit=10 and /notifications/orders return pagination { data: { current_page, data: [], last_page, total } } with is_read per item. Add load-more and compute unread from !is_read.
- Device token: POST /api/v1/fcm-token (guest) or /fcm-token-user (logged-in).
- FCM data.type is now: product (product_id, property_id, replaces "property"), offer or favorite_offer (offer_id, product_id, property_id), order or order_status (order_id). Update tap routing.
- Backend uses Firebase project mousastore-a51a1. Make sure the app uses that project's config (google-services.json, GoogleService-Info.plist or firebase_options.dart). Do not invent keys, use placeholders.

When done, list every file you edited, remove dead wholesale/retail code, and make sure the app builds.
