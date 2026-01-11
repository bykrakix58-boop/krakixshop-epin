# Krakixshop EPİN Runbook

## Gereksinimler
- Docker Desktop (Windows uyumlu)
- Git

## Kurulum
1. Depoyu klonlayın.
2. `.env.example` dosyasını `.env` olarak kopyalayın ve değerleri güncelleyin.
3. Docker servislerini başlatın:
   ```bash
   docker compose up -d
   ```
4. WordPress konteynerinde WP-CLI kurun:
   ```bash
   docker exec -it krakixshop-wordpress bash -lc "curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar"
   docker exec -it krakixshop-wordpress bash -lc "chmod +x wp-cli.phar && mv wp-cli.phar /usr/local/bin/wp"
   ```
5. Otomatik kurulum scriptini çalıştırın:
   ```bash
   docker exec -it \
     -e WP_URL=http://localhost:8080 \
     -e WP_TITLE="Krakixshop EPİN Mağazası" \
     -e WP_ADMIN_USER=admin \
     -e WP_ADMIN_PASSWORD="Admin123!Change" \
     -e WP_ADMIN_EMAIL=admin@example.com \
     krakixshop-wordpress bash -lc "/var/www/html/scripts/wp-cli-setup.sh"
   ```

## Çalıştırma
- Site URL: `http://localhost:8080`
- Yönetim paneli: `http://localhost:8080/wp-admin`

## Ürün Ekleme (EPİN)
1. Yönetim panelinde **Ürünler > Yeni Ekle**.
2. Ürünü **Sanal** ve **İndirilebilir** olarak işaretleyin.
3. Kod havuzu dosyası ekleyin (her satır bir kod olacak şekilde).
4. “License Manager for WooCommerce” eklentisi ücretsizdir; gelişmiş otomasyon için premium uzantılar bulunabilir.

## Kod Havuzu Yönetimi
- Script, demo ürünler için `wp-content/uploads/epin-codes/` altında kod dosyaları üretir.
- Yeni kodlar eklemek için ilgili `.txt` dosyasına satır ekleyin.

## Test Adımları
1. Bir demo ürünü sepete ekleyin.
2. Siparişi tamamlayın.
3. **Hesabım > İndirilebilirler** altında kod dosyasının görüldüğünü doğrulayın.
4. Wordfence güvenlik ayarlarını doğrulayın: giriş denemesi limiti (5), kilitlenme süresi (5 dk).

## Notlar
- WooCommerce ve eklentiler ilk çalıştırmada temel yapılandırma ile gelir; ödeme altyapısı için ekstra ayarlar gerekir.
- Header sağ “Hesabım” ve “Sepet” menü öğeleri eklenmiştir. Footer 3 kolon için widget içeriklerini **Görünüm > Bileşenler** kısmından düzenleyin.
