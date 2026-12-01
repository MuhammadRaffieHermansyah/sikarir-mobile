# Build siKarir untuk iOS (di Mac)

Build iOS hanya bisa dilakukan di Mac dengan Xcode. Server yang dipakai adalah hosting
`https://sikarir.wstif-polije.com` (HTTPS, jadi tidak perlu pengecualian HTTP di iOS).

## Yang perlu terpasang

- Xcode versi terbaru dari App Store, lalu buka sekali dan setujui lisensinya.
- Flutter versi stable (proyek ini dikembangkan dengan Flutter 3.47).
- CocoaPods: `brew install cocoapods` (atau `sudo gem install cocoapods`).
- Cek dengan `flutter doctor`, bagian Xcode dan CocoaPods harus centang.

## Langkah

1. Clone repo, lalu dari folder `sikarir`:

   ```bash
   flutter pub get
   cd ios && pod install && cd ..
   ```

2. Atur penandatanganan (sekali saja):
   - Buka `ios/Runner.xcworkspace` di Xcode (bukan `.xcodeproj`).
   - Pilih target **Runner** → tab **Signing & Capabilities**.
   - Centang **Automatically manage signing**, pilih **Team** (Apple ID gratis bisa dipakai, tambahkan lewat Xcode → Settings → Accounts).
   - Jika muncul error bundle identifier sudah dipakai, ganti `com.example.sikarir` menjadi nama unik, misalnya `com.namakamu.sikarir`.

3. Sambungkan iPhone dengan kabel, aktifkan **Developer Mode** di iPhone
   (Settings → Privacy & Security → Developer Mode), lalu jalankan:

   ```bash
   flutter run --release --dart-define=SERVER_URL=https://sikarir.wstif-polije.com
   ```

   Saat pertama kali dipasang, buka Settings → General → VPN & Device Management di iPhone,
   lalu percayai (trust) akun developer-nya.

4. Untuk simulator (tanpa iPhone):

   ```bash
   open -a Simulator
   flutter run --dart-define=SERVER_URL=https://sikarir.wstif-polije.com
   ```

   GPS di simulator bisa diatur lewat menu Features → Location.

**Penting:** tanpa `--dart-define=SERVER_URL=...` aplikasi mencoba server lokal
(`http://IP:8000`) dan iOS akan memblokirnya karena bukan HTTPS.

## Catatan

- Dengan Apple ID gratis, aplikasi di iPhone kedaluwarsa setelah 7 hari dan harus di-`flutter run` ulang.
- Membagikan file `.ipa` ke iPhone lain (TestFlight / App Store) butuh Apple Developer Program berbayar.
- Izin yang diminta aplikasi (teksnya di `ios/Runner/Info.plist`): lokasi untuk presensi, kamera dan galeri untuk pas foto serta bukti izin/sakit.
- `ios/Podfile` mengaktifkan `PERMISSION_CAMERA` untuk `permission_handler`. Jika nanti memakai izin lain lewat `permission_handler`, tambahkan macro-nya di sana.
