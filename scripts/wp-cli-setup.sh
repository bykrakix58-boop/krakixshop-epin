#!/usr/bin/env bash
set -euo pipefail

export WP_CLI_ALLOW_ROOT=1

required_envs=(
  WP_URL
  WP_TITLE
  WP_ADMIN_USER
  WP_ADMIN_PASSWORD
  WP_ADMIN_EMAIL
)

for env in "${required_envs[@]}"; do
  if [[ -z "${!env:-}" ]]; then
    echo "Eksik ortam değişkeni: ${env}" >&2
    exit 1
  fi
done

cd /var/www/html

if ! command -v wp >/dev/null 2>&1; then
  echo "WP-CLI bulunamadı. /var/www/html içine WP-CLI kurulumu gerekiyor." >&2
  echo "Örnek kurulum: curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar" >&2
  exit 1
fi

if ! wp core is-installed >/dev/null 2>&1; then
  wp core install \
    --url="${WP_URL}" \
    --title="${WP_TITLE}" \
    --admin_user="${WP_ADMIN_USER}" \
    --admin_password="${WP_ADMIN_PASSWORD}" \
    --admin_email="${WP_ADMIN_EMAIL}" \
    --locale=tr_TR
fi

wp option update blogdescription "Dijital EPİN ve lisans anahtarı mağazası"
wp option update permalink_structure "/%postname%/"
wp rewrite flush --hard

wp plugin install woocommerce --activate
wp plugin install wordfence autoptimize code-snippets license-manager-for-woocommerce --activate

wp theme install astra --activate

wp option update woocommerce_currency TRY
wp option update woocommerce_default_country "TR"
wp option update woocommerce_allowed_countries "all"
wp option update woocommerce_downloads_grant_access "yes"
wp option update woocommerce_downloads_require_login "no"
wp option update woocommerce_enable_guest_checkout "yes"

create_page() {
  local title="$1"
  local slug="$2"
  local existing
  existing=$(wp post list --post_type=page --name="${slug}" --field=ID --format=ids)
  if [[ -n "${existing}" ]]; then
    echo "${existing}"
    return
  fi
  wp post create --post_type=page --post_title="${title}" --post_name="${slug}" --post_status=publish --porcelain
}

home_page_id=$(create_page "Ana Sayfa" "ana-sayfa")
create_page "Kampanyalar" "kampanyalar"
create_page "Sipariş Takip" "siparis-takip"
create_page "Yardım" "yardim"
create_page "İletişim" "iletisim"
create_page "KVKK" "kvkk"
create_page "Gizlilik" "gizlilik"
create_page "Mesafeli Satış" "mesafeli-satis"
create_page "İptal-İade" "iptal-iade"
create_page "Kullanım Şartları" "kullanim-sartlari"
cart_page_id=$(create_page "Sepet" "sepet")
checkout_page_id=$(create_page "Ödeme" "odeme")
account_page_id=$(create_page "Hesabım" "hesabim")
shop_page_id=$(create_page "Mağaza" "magaza")

wp option update page_on_front "${home_page_id}"
wp option update show_on_front "page"
wp option update woocommerce_cart_page_id "${cart_page_id}"
wp option update woocommerce_checkout_page_id "${checkout_page_id}"
wp option update woocommerce_myaccount_page_id "${account_page_id}"
wp option update woocommerce_shop_page_id "${shop_page_id}"

wp term create product_cat "Valorant VP" --slug=valorant-vp || true
wp term create product_cat "LoL RP" --slug=lol-rp || true
wp term create product_cat "Steam Cüzdan" --slug=steam-cuzdan || true
wp term create product_cat "Mobile Legends Elmas" --slug=mobile-legends-elmas || true
wp term create product_cat "Kampanyalar" --slug=kampanyalar || true

menu_id=$(wp menu create "Üst Menü" --porcelain)
wp menu item add-post "${menu_id}" "${home_page_id}" --title="Ana Sayfa"
wp menu item add-term "${menu_id}" product_cat valorant-vp --title="Valorant VP"
wp menu item add-term "${menu_id}" product_cat lol-rp --title="LoL RP"
wp menu item add-term "${menu_id}" product_cat steam-cuzdan --title="Steam Cüzdan"
wp menu item add-term "${menu_id}" product_cat mobile-legends-elmas --title="Mobile Legends Elmas"
wp menu item add-post "${menu_id}" "${account_page_id}" --title="Hesabım" --classes="menu-account"
wp menu item add-post "${menu_id}" "${cart_page_id}" --title="Sepet" --classes="menu-cart"
wp menu location assign "${menu_id}" primary

custom_css=$(cat <<'CSS'
:root {
  --krakix-bg: #0b0f14;
  --krakix-accent: #00d1c1;
  --krakix-text: #ffffff;
}

body {
  background: var(--krakix-bg);
  color: var(--krakix-text);
}

a,
.ast-woo-product-category .ast-woo-product-category-name {
  color: var(--krakix-accent);
}

.site-header,
.main-header-bar,
.site-footer,
.ast-footer-overlay {
  background: var(--krakix-bg);
  color: var(--krakix-text);
}

.main-header-menu {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
}

.main-header-menu > li.menu-account {
  margin-left: auto;
}

.footer-widgets {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 24px;
}

.footer-widgets .widget {
  color: var(--krakix-text);
}
CSS
)

wp post create \
  --post_type=custom_css \
  --post_status=publish \
  --post_title="krakixshop" \
  --post_content="${custom_css}"

create_demo_product() {
  local name="$1"
  local price="$2"
  local category_slug="$3"
  local product_id

  product_id=$(wp post create \
    --post_type=product \
    --post_status=publish \
    --post_title="${name}" \
    --porcelain)

  wp post meta update "${product_id}" _regular_price "${price}"
  wp post meta update "${product_id}" _price "${price}"
  wp post meta update "${product_id}" _virtual "yes"
  wp post meta update "${product_id}" _downloadable "yes"

  wp term set product_cat "${product_id}" "${category_slug}"

  local upload_dir
  upload_dir=$(wp eval 'echo wp_upload_dir()["basedir"];')
  local upload_url
  upload_url=$(wp eval 'echo wp_upload_dir()["baseurl"];')

  mkdir -p "${upload_dir}/epin-codes"
  local code_file="${upload_dir}/epin-codes/${product_id}-codes.txt"
  cat <<CODES > "${code_file}"
${name}-KOD-001
${name}-KOD-002
${name}-KOD-003
CODES

  local code_url="${upload_url}/epin-codes/${product_id}-codes.txt"

  wp eval "
    \$product = wc_get_product(${product_id});
    if (\$product) {
      \$download = new WC_Product_Download();
      \$download->set_id(wp_generate_uuid4());
      \$download->set_name('EPİN Kodları');
      \$download->set_file('${code_url}');
      \$product->set_downloads([\$download]);
      \$product->save();
    }
  "
}

create_demo_product "Valorant 1000 VP" "99" "valorant-vp"
create_demo_product "LoL 1000 RP" "89" "lol-rp"
create_demo_product "Steam 100 TL Cüzdan" "100" "steam-cuzdan"
create_demo_product "Mobile Legends 500 Elmas" "79" "mobile-legends-elmas"
create_demo_product "Kampanya Paketi" "149" "kampanyalar"

wp eval '
if (class_exists("wfConfig")) {
  wfConfig::set("loginSec_maxFailures", 5);
  wfConfig::set("loginSec_lockoutDuration", 300);
  wfConfig::set("loginSec_strongPasswords", 1);
}
'

wp eval '
if (function_exists("lmfwc_write_log")) {
  // License Manager for WooCommerce eklentisi etkin. Otomatik teslimat ayarları yönetim panelinden doğrulanmalıdır.
}
'

echo "Kurulum tamamlandı. Lisans anahtarı eklentisi için otomatik teslim ayarlarını WP yönetim panelinden kontrol edin."
