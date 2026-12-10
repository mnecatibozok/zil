> Güncelleme tarihi: 9 Aralık 2026

**🇹🇷 Türkçe** | [🇬🇧 English](README.en.md)

# 🔔 Okul Zil Sistemi

Okullarda ders saatlerini, tenefüsleri, İstiklâl Marşı törenlerini ve deprem tatbikatlarını otomatik yöneten, **Arduino destekli akıllı zil sistemi**. Program bir bilgisayardan çalışır; ses kartı üzerinden mevcut anfi/hoparlör sistemine bağlanır. Zil saatleri web arayüzünden kolayca ayarlanır, RF kumandayla uzaktan kontrol edilir.

---

## 📋 İçindekiler

1. [Sistem Nasıl Çalışır?](#-sistem-nasıl-çalışır)
2. [Gereksinimler](#-gereksinimler)
3. [Kurulum (Adım Adım)](#-kurulum-adım-adım)
4. [Klasör Yapısı](#-klasör-yapısı)
5. [Programı Başlatma](#-programı-başlatma)
6. [Web Arayüzü — Sekme Sekme Açıklama](#-web-arayüzü--sekme-sekme-açıklama)
7. [Zil Planları (A / B / C)](#-zil-planları-a--b--c)
8. [Anfi (Amplifikatör) Kontrolü](#-anfi-amplifikatör-kontrolü)
9. [Arduino Nedir ve Nasıl Kullanılır?](#-arduino-nedir-ve-nasıl-kullanılır)
10. [Arduino Bağlantı Şeması](#-arduino-bağlantı-şeması)
11. [RF Uzaktan Kumanda (Fiziksel)](#-rf-uzaktan-kumanda-fiziksel) — tuş atamaları dahil
12. [📱 Telefondan / Mobil Cihazdan Bağlanma (Uzaktan Kumanda)](#-telefondan--mobil-cihazdan-bağlanma-uzaktan-kumanda)
13. [Ses Dosyaları](#-ses-dosyaları)
14. [Deprem Tatbikatı Modu](#-deprem-tatbikatı-modu)
15. [Ezan Entegrasyonu](#-ezan-entegrasyonu)
16. [Sık Sorulan Sorular](#-sık-sorulan-sorular)
17. [Sorun Giderme](#-sorun-giderme)
18. [Sürüm Notları](#-sürüm-notları)

---

## 🧠 Sistem Nasıl Çalışır?

```
[zil-baslat.bat]
       │
       ├──▶ [Python Sunucu] ──▶ localhost:PORT üzerinden dosyaları ve API'yi sunar
       │         │
       │         └──▶ zil-port.txt'e port numarasını yazar
       │
       └──▶ [Google Chrome] ──▶ http://localhost:PORT/zil.html
                   │
                   ├── Zil programını gösterir (tarayıcı = kontrol paneli)
                   ├── Seri port (USB) üzerinden Arduino'ya bağlanır
                   ├── Arduino röleyi açar → anfi 220V alır → ses çalınır
                   └── RF kumandadan gelen sinyalleri Arduino alır → tarayıcıya iletir
```

**Kısaca:** Bilgisayar + Python sunucu + Chrome tarayıcı + Arduino = tam otomatik zil sistemi.

- **Python sunucu** (`zunucu/sunucu.py`): ses dosyalarını ve API'yi tarayıcıya sunar.
- **Chrome tarayıcı**: zil programını çalıştırır, saatleri kontrol eder, sesi çalar.
- **Arduino Uno**: USB üzerinden tarayıcıya bağlıdır. Anfi rölesini açıp kapar. RF kumanda sinyallerini alır.
- **RF Kumanda (433 MHz, 4 kanal)**: kablosuz olarak İstiklâl Marşı, zil, anfi toggle ve durdur komutları gönderir.
- <u>**DİKKAT:**</u> <span style="color:red"><u>Orjinal Arduino Uno kullanın. Klon çipli olan arduino unolar seri port bağlantısında sürekli sorun çıkarıyor.</u></span>

---

## 📦 Gereksinimler

### Yazılım

| Yazılım | Sürüm | Nereden İndirilir |
|---------|-------|-------------------|
| **Python** | 3.10 veya üzeri | [python.org](https://www.python.org/downloads/) |
| **Google Chrome** | Güncel sürüm | [chrome.google.com](https://www.google.com/chrome/) |
| **Arduino IDE** | 2.x | [arduino.cc](https://www.arduino.cc/en/software) |

> ⚠️ Python kurulumunda **"Add Python to PATH"** kutucuğunu işaretlemeyi unutmayın!

### Donanım

| Parça | Adet | Açıklama |
|-------|------|----------|
| Arduino Uno | 1 | Röle ve RF kumanda kontrolü için |
| 5V Röle Modülü (30A) | 1 | Anfi 220V besleme kontrolü |
| RF 433MHz 4 Kanallı Alıcı | 1 | Uzaktan kumanda sinyali almak için |
| RF 433MHz 4 Kanallı Verici (kumanda) | 1 | Elle zil/marş başlatmak için |
| Çift Renkli LED (ortak katot) | 1 | Anfi durumu göstergesi |
| Direnç 100Ω | 1 | Yeşil LED için |
| Direnç 150Ω | 1 | Kırmızı LED için |
| Buton | 1 | Manuel anfi açma/kapama |
| USB Kablo (A-B, Arduino kablosu) | 1 | Arduino'yu bilgisayara bağlamak için |
| Bilgisayar (Windows 10/11) | 1 | Sistemi çalıştırmak için |

---

## 🚀 Kurulum (Adım Adım)

### 1. Dosyaları İndirin ve Yerleştirin

1. Bu repodaki tüm dosyaları indirin (ZIP olarak indirip çıkartın **veya** `git clone` yapın).
2. Çıkartılan `zil/` klasörünü istediğiniz bir yere koyun. Örnek: `C:\ZilSistemi\`
3. Klasörün içinde şunlar olmalı:
   - `zil-baslat.bat`
   - `zil.html`
   - `zunucu/` klasörü
   - `zilsesleri/` klasörü (mp3 dosyaları burada)

### 2. Python'un Kurulu Olduğunu Doğrulayın

Başlat menüsünü açın → `cmd` yazın → Enter'a basın → şunu yazın:

```
python --version
```

`Python 3.x.x` gibi bir çıktı görüyorsanız hazırsınız. Hata alıyorsanız Python'u kurun (yukarıdaki linkten).

### 3. Arduino Kodunu Yükleyin

1. **Arduino IDE**'yi açın.
2. `zil/Arduino/anfi.ino` dosyasını açın (`Dosya → Aç`). Arduino IDE "dosya `anfi` adlı bir klasör içinde olmalı" diye sorarsa **Tamam**'a basın.
3. Arduino Uno'yu USB ile bilgisayara bağlayın.
4. Arduino IDE'de `Araçlar → Port` menüsünden Arduino'nun bağlı olduğu COM portunu seçin (örn. `COM3`).
5. `Araçlar → Kart` menüsünden `Arduino Uno`'yu seçin.
6. **Yükle** butonuna (→ oku) tıklayın. Yükleme tamamlanana kadar bekleyin.

### 4. Arduino'yu Devreye Bağlayın

Bağlantı şeması için [Arduino Bağlantı Şeması](#-arduino-bağlantı-şeması) bölümüne bakın.

### 5. Masaüstü Kısayolu Oluşturun (İsteğe Bağlı)

1. `zil-baslat.bat` dosyasına sağ tıklayın.
2. `Kısayol Oluştur` seçin.
3. Oluşan kısayolu masaüstüne taşıyın.
4. Kısayola sağ tıklayıp `Özellikler → Gelişmiş → Yönetici Olarak Çalıştır`'ı işaretleyin (firewall kuralı eklemek için gerekli).

---

## 📁 Klasör Yapısı

```
zil/
├── zil-baslat.bat          ← Sistemi başlatan dosya — ÇİFT TIKLA
├── kisayol-olustur.bat     ← Masaüstüne zil simgeli "Zil Sistemi" kısayolu oluşturur (bir kez çalıştırın)
├── zil.ico                 ← Kısayol simgesi (Windows)
├── zil.png                 ← Aynı simge, PNG (Raspberry Pi / Linux masaüstü kısayolu için)
├── arduino-usb-fix.bat     ← Arduino USB sorunlarını kalıcı çözer (bir kez yönetici olarak çalıştır)
├── zil.html                ← Ana kontrol paneli (Chrome'da açılır)
├── zil-port.txt            ← Sunucunun kullandığı port (otomatik oluşur)
├── zil-anons-ayar.json     ← Anons ses ayarları (otomatik kaydedilir)
├── zil-ses-ayar.json       ← Zil ses dosyası seçimleri (otomatik kaydedilir)
├── blacklist.json          ← Devre dışı ses dosyaları listesi (otomatik)
├── zil-ayarlar.json        ← Tüm ayarların sunucu yedeği (otomatik)
├── yedek/                  ← zil-ayarlar.json günlük kopyaları, son 14 gün (otomatik)
├── log/                    ← Tüm günlükler (otomatik oluşur): zil-sunucu.log + zil-etkinlik.log
│   ├── zil-sunucu.log      ← Sunucu günlüğü (otomatik; 1 MB × 3 dosya döner)
│   ├── zil-etkinlik.log    ← Browser activity log + JS errors (same rotation)
│
├── Arduino/
│   ├── anfi.ino            ← Arduino kodu (karta bir kez yüklenir)
│   ├── devre-semasi.svg    ← Devre bağlantı şeması (Türkçe)
│   └── circuit-diagram.svg ← Devre bağlantı şeması (İngilizce)
│
├── zilsesleri/             ← TÜM SES DOSYALARI BURAYA GELECEK (kumanda_A.mp3 … kumanda_D.mp3: kumandaya bilgisayardan atanan dosyalar)
│   ├── zil.mp3              ← Genel zil + tüm zil tiplerinin varsayılanı
│   ├── zil_tenefus.mp3      ← (isteğe bağlı) Tenefüs/son zil için özel ses
│   ├── zil_ogrenci.mp3      ← (isteğe bağlı) Öğrenci girişi için özel ses
│   ├── zil_ogretmen.mp3     ← (isteğe bağlı) Öğretmen girişi için özel ses
│   ├── zil_toplanma.mp3     ← (isteğe bağlı) Sabah toplanma için özel ses
│   ├── IstiklalMarsi.mp3    ← İstiklâl Marşı
│   ├── saygi1.mp3           ← Saygı duruşu (1 dakika)
│   ├── saygi2.mp3           ← Saygı duruşu (2 dakika)
│   ├── depremikaz.mp3       ← Deprem ikaz sesi
│   ├── siren.mp3            ← Deprem tahliye sireni
│   ├── anons_tenefus.mp3    ← Tenefüs çıkışı anonsu (zil sonrası) (varsayılan; pakette var)
│   ├── anons_toplanma.mp3   ← Toplanma anonsu (zil sonrası)
│   ├── anons_mars.mp3       ← İstiklâl Marşı / Tören anonsu (Pazartesi toplanma anonsu yerine)
│   ├── anons_ogretmen.mp3   ← Öğretmen girişi anonsu (zil sonrası)
│   ├── anons_ogrenci.mp3    ← Öğrenci girişi anonsu (zil sonrası)
│   └── anons_gunsonu.mp3    ← Son zil / gün sonu anonsu
│
├── mp3/                    ← MÜZİK KLASÖRLERİ: mp3/KlasörAdı/şarkı.mp3 (tenefüs müziği ve MP3 zil modu)
│   └── README.txt          ← GitHub boş klasör kabul etmediği için yer tutucu; silmeyin
│
├── temp/                   ← Geçici olarak devre dışı bırakılan sesler
│
└── zunucu/                 ← Python sunucu dosyaları (dokunmayın)
    ├── sunucu.py
    ├── handler.py
    ├── utils.py
    ├── ezan.py
    ├── zilsesler.py
    ├── app_settings.py      ← ayar yedeği
    ├── kumanda_auth.py      ← telefon kumandası PIN/oturum
    └── watchdog.py          ← Chrome bekçisi
```

---

## ▶️ Programı Başlatma

1. `zil-baslat.bat` dosyasına **çift tıklayın** (veya masaüstü kısayoluna). Masaüstü kısayolunu zil simgesiyle oluşturmak için `kisayol-olustur.bat` dosyasına bir kez çift tıklayın; masaüstünde **Zil Sistemi** simgesi belirir. (`.bat` dosyalarının kendi simgesi olmaz; simge kısayola verilir. Zil klasörünü başka yere taşırsanız dosyayı yeniden çalıştırın.)
2. Kısa bir süre siyah bir konsol penceresi görürsünüz — bu normaldir, küçültülmüş kalır.
3. Birkaç saniye içinde Chrome tarayıcı tam ekran açılır ve zil programı **otomatik olarak ön plana** gelir.
4. Program açıldıktan sonra **ilk kez herhangi bir yere tıklayın** — bu, tarayıcının ses çalma iznini etkinleştirir.

> 💡 Programı kapatmak için: Arayüzün sağ üstündeki **Sistemi Kapat** butonunu kullanın. Doğrudan Chrome'u kapatırsanız Python sunucu arka planda çalışmaya devam edebilir; bir sonraki açılışta otomatik kapatılır.

> 🛡️ **Chrome bekçisi:** Program çalışırken sayfa her ~5 sn'de sunucuya "canlıyım" sinyali gönderir. Sinyal 90 sn kesilirse (Chrome çöktü/dondu) sunucu kiosk Chrome'u kendiliğinden yeniden açar (saatte en fazla 5 kez). **Sistemi Kapat** düğmesi bekçiyi devre dışı bırakır; Chrome'u Alt+F4 ile kapatırsanız yaklaşık 90 sn içinde geri açılır. Bekçiyi tamamen kapatmak için `ZIL_WATCHDOG=0` adlı bir ortam değişkeni tanımlayın.

---

## 🖥️ Web Arayüzü — Sekme Sekme Açıklama

### Ana Ekran (Sol Panel)

Programı açtığınızda sol tarafta sabit bir kontrol paneli görürsünüz:

- **Saat**: Bilgisayarın güncel saati (büyük rakamlarla).
- **Sonraki Zil**: Bir sonraki zilin kaç dakika sonra çalacağı.
- **🔔 Zil / 🎖 Marş / 🤲 Saygı / ⚠️ İkaz** butonları: Elle istediğiniz sesi çalabilirsiniz.
- **⏹ Durdur**: Çalan sesi anında keser.
- **🔉 Anfi**: Anfi açma/kapama durumunu gösterir ve manuel kontrol sağlar.
- **Zil saatleri tablosu ve tarih çubuğu**: Tablonun üstündeki **‹ 📅 tarih ›** çubuğuyla başka bir günün zil programına bakabilirsiniz (ileri/geri düğmeleri, takvimden tarih seçme, **Bugün** düğmesiyle dönüş). Seçilen güne göre Plan B/C, **sessiz gün** ("Bu gün zil çalmaz") ve **yarım gün** (öğleden sonra zil çalmaz) otomatik gösterilir. Takvimde sessiz günler kırmızı, yarım günler turuncu, Plan B/C günleri mor/turuncu noktayla işaretlidir. Önizleme **salt okunurdur** ve gerçek zil programını etkilemez; Pzt–Paz sekmelerinden birine tıklayınca bugünkü görünüme dönülür. Tabloda şu anki ders satırı büyük (ilerleme çubuklu), diğer satırlar küçük ve kısa gösterilir.

### 🔌 Arduino Sekmesi

Arduino üzerinden anfi kontrolünü buradan yönetirsiniz. **Ayarlar'ın ilk sekmesidir** — sol menüden **Ayarlar**'a her tıkladığınızda önce bu sekme açılır.

- **🔌 Yeni Port**: İlk kurulumda tıklayın. Chrome bir USB cihaz listesi açar, Arduino'yu seçin. Seçim hatırlanır, bir daha sormaz.
- **Anfi Öncesi Gecikme**: Zil çalmadan kaç saniye önce anfi açılsın? (Anfi ısınma süresi için; varsayılan 3 sn, 0 girilirse gecikme olmaz.) Anfi kapalıyken zil sesi bu süre kadar geciktirilir.
- **Anfi Sonrası Gecikme**: Zil bittikten kaç saniye sonra anfi kapansın?
- **Durum göstergesi**: Yeşil = Anfi açık, Kırmızı = Anfi kapalı.

### 🎛 Uzaktan Kumanda Sekmesi

RF kumandanın **A, B, C, D** tuşlarına ne olacağını buradan seçersiniz (ayrıntı: [Tuş Atamalarını Değiştirme](#-tuş-atamalarını-değiştirme-ayarlar--uzaktan-kumanda)). Varsayılanlar eski davranışla aynıdır: A = Marş, B = Zil, C = Anfi aç/kapat, D = Dur.

### 🏫 Okul / Dil Sekmesi

Okul bilgilerini ve arayüz dilini buradan ayarlarsınız.

- **Okul Adı / İl-İlçe**: Üst çubukta görünen okul bilgisi.
- **🌐 Dil / Language**: Arayüzü **Türkçe** veya **İngilizce** olarak değiştirir. Seçtiğiniz dil tarayıcıya kalıcı olarak kaydedilir — program veya bilgisayar kapanıp yeniden açılsa da **son seçtiğiniz dilden devam eder**. Hiç dil seçimi yapılmadıysa (ilk açılış) program bilgisayarın/tarayıcının işletim sistemi diline bakılmaksızın **her zaman Türkçe** açılır.
- **💾 Ayar Yedekleme / Geri Yükleme**: Okul bilgisi, zil programı, sessiz mod takvimi, ses ayarları, ezan/anfi ayarları dahil TÜM ayarları tek bir JSON dosyasına aktarır (**📤 Tüm Ayarları Dışa Aktar**) veya bu dosyadan geri yükler (**📥 Yedekten Geri Yükle**). Başka bir bilgisayara/Raspberry Pi'ye taşırken veya felaket kurtarma için kullanın. Ayrıca tüm `zil*` ayarları sunucuda `zil-ayarlar.json` dosyasına otomatik yedeklenir ve günlük kopyalar `yedek/` klasörüne alınır (son 14 gün).

### 🔔 Zil Planlama Sekmesi

Zil saatlerini buradan ayarlarsınız. **Plan A / Plan B / Plan C artık kendi içinde sekmeli** — panelin üstündeki **Ⓐ Plan A · Ⓑ Plan B · Ⓒ Plan C** sekmelerinden istediğiniz planın ayarlarına (ve varsa takvimine) tek tıkla geçebilirsiniz; aynı anda yalnızca seçili planın ayarları görünür, böylece üç planın birbirine karışması engellenmiş olur. Panel her açıldığında, o an gerçekten aktif olan plana ait sekme otomatik olarak öne gelir.

- **Ders sayısı**: Günlük kaç ders olduğunu girin (4–12).
- **Ders süresi**: Her dersin kaç dakika sürdüğünü girin.
- **Tenefüs süreleri**: Açılır listeden 5 dakika aralıklarla seçilir (tenefüs 5–30 dk, öğle arası 15–90 dk). Plan B'de her tenefüs tek tek, Plan C'de her grubun arası ayrı ayarlanır.
- **İlk ders başlangıcı**: İlk dersin başladığı saati girin (örn. 08:00).
- **Öğle arasını düzenle**: Öğle tatil başlangıcını ve bitişini ayarlayın.
- **Gün seçimi**: Pazartesi–Cuma için ayrı ayrı ayar yapılabilir.
- **Hafta sonu**: Cumartesi/Pazar zil çalmasını etkinleştirmek için işaretleyin.
- **Cuma Tören Modu**: Aktif edilirse, her Cuma belirtilen ders daha kısa işlenir ve tören için erken çıkış sağlanır; bu dersten sonraki satırlar programda pasif (soluk) gösterilir. **Plan C'de** bu mod yalnızca zilleri susturur, ders süresini kısaltmaz.
- **Plan B / Plan C Takvimi**: Belirli günlerde veya tek seferlik tarihlerde otomatik olarak Plan B ya da Plan C'ye geçilmesini sağlayan haftalık/tarihsel takvim. Tarih eklerken **Tüm haftayı ekle** kutusunu işaretlerseniz seçilen günün haftası (Pzt–Cum; hafta sonu zili açıksa Cmt/Paz da, geçmiş günler hariç) tek seferde listeye eklenir.

Plan A, B ve C'deki alanlar **değiştirildiği anda otomatik kaydedilir ve uygulanır**; "Uygula & Kaydet" düğmesine basmak zorunlu değildir. Bir planı kullanmak için kart başlığına tıklayın ya da takvimden gün/tarih atayın. Gün sekmelerinin (Pzt–Paz) altındaki küçük tarih, sekmenin hangi tarihi temsil ettiğini gösterir.

### 🔇 Sessiz Mod Sekmesi

Belirli gün, hafta veya aylarda **otomatik zillerin tamamen çalmamasını** sağlar (örn. tatil dönemleri, sınav haftaları).

- Takvimden bir tarih seçip **gün / hafta / ay** olarak sessiz mod listesine ekleyebilirsiniz.
- Sessiz mod aktif olduğu günlerde otomatik ziller çalmaz; **manuel butonlar (🔔 Zil, 🎖 Marş vb.) bundan etkilenmez**, elle her zaman çalınabilir.
- Liste üzerinden kayıtları tek tek veya **🗑 Tümünü Sil** ile toplu silebilirsiniz.

### 🔊 Zil Ses Dosyaları Sekmesi

- Ses dosyalarının yüklü olup olmadığını gösterir. **Zil sesleri artık tek bir ortak sesle sınırlı değildir** — Tenefüs, Öğrenci, Öğretmen ve Toplanma zilleri için ayrı ayrı dosya tanımlanabilir (`zil_tenefus.mp3`, `zil_ogrenci.mp3`, `zil_ogretmen.mp3`, `zil_toplanma.mp3`), ayrıca Marş/Saygı/Deprem sesleri de buradadır.
- Her kutucuğun yanındaki 📁 butonuyla dosya seçtiğinizde, seçim **anında ve kalıcı olarak** `zilsesleri/` klasörüne kaydedilir — ayrıca bir "Kaydet" tuşuna basmanıza gerek yoktur, bilgisayar kapanıp açılsa da seçim kaybolmaz. (Bu otomatik kayıt yalnızca program yerel sunucu üzerinden — `zil-baslat.bat` ile — çalışırken geçerlidir.)
- **Ana ses seviyesi**: Zil ve anonsların ses yüksekliği. (Ses çıkış kanalı seçimi artık **⏻ Kapat / Kanal** sekmesindedir.)
- **Marş ses seviyesi**: İstiklâl Marşı ve saygı duruşu için ayrı seviye.
- **MP3 ses seviyesi (🎵 MP3)**: Şarkıların sesi, **Ana sesin yüzdesi** olarak ayarlanır (varsayılan **%70**): şarkı sesi = Ana ses × MP3 çubuğu. Şarkılar zil seslerine göre genelde daha yüksek kayıtlı olduğu için varsayılan Ana sesin biraz altındadır. Bu çubuk playlist'te, tenefüs müziğinde ve MP3 zil modunda çalan tüm şarkıları etkiler; Ana ses değişince şarkı da orantılı değişir. Çubuğun yanındaki **Norm** kutusu ses normalizasyonunu açar/kapatır (aşağıya bakın).
- **🎚 Ses normalizasyonu (Norm):** Her şarkının algılanan ses yüksekliği bir kez ölçülür (ITU-R BS.1770 / LUFS yöntemi) ve saklanır; şarkı çalarken yüksek sesli olan kısılır, kısık olan yükseltilir (en çok 3 kat, ses çıkış sınırı 1.0 olduğundan çok kısık şarkılar sınırda kalabilir). Böylece şarkılar arasındaki ses farkı azalır; genel seviyeyi MP3 çubuğu belirler. Ölçüm ses çalmıyorken ve zil yaklaşmıyorken arka planda yapılır (önce bugünün tenefüs şarkıları); henüz ölçülmemiş şarkı geçici olarak biraz kısık başlar, ölçüm bitince (birkaç sn) düzelir. Akıllı kesit analizi sırasında ölçüm zaten yapılır. Ölçümler `zilMp3Loud` anahtarıyla saklanır. Kapatmak için **Norm** kutusunun işaretini kaldırın.
- Her ses için ▶ butonu ile test çalması yapabilirsiniz.
- **Zil Sonrası Anons Ayarları**: Her zil tipinden (Tenefüs, Öğretmen, Öğrenci, Toplanma, Son Zil) hemen sonra hangi anons dosyasının otomatik çalacağını belirleyin. Dropdown'dan seçim yapmanız yeterli — değişiklik anında kaydedilir, ayrıca "Kaydet" tuşuna basmaya gerek yoktur. *— Anons yok —* seçiliyse sadece zil çalar, anons çalmaz.

### 🎵 MP3 Zil Sekmesi

Tenefüs zili olarak standart zil.mp3 yerine kendi MP3 müziklerinizi çalabilirsiniz.

1. Program klasöründeki `mp3/` klasörü içinde alt klasörler oluşturun (örn. `mp3/Pop/`, `mp3/Enstrumantal/`). `mp3/` içine doğrudan konan şarkılar da çalışır (**Genel** klasörü olarak görünür); alt klasörlerin içindeki alt klasörler de taranır.
2. MP3 dosyalarınızı o klasöre koyun. **Program açılırken `mp3/` klasörünü otomatik yükler** (klasör seçmeniz gerekmez); program açıkken şarkı eklerseniz **🔄 Yeniden tara** düğmesine basın.
3. Bu sekmede ilgili klasörü seçin ve modu etkinleştirin. **Güne Göre Klasör Seçimi** bölümünde en üstteki tikle tüm günlerin tüm klasörlerini, her günün başlığındaki tikle o günün klasörlerini tek seferde açıp kapatabilirsiniz.

### 🎶 Tenefüs Müziği Sekmesi

Ders bitiş zilinden sonra çalan müziğin tüm ayarları **Ayarlar → 🎶 Tenefüs Müziği** sekmesindedir. Ana sayfadaki çalma modu yalnızca elle çalmayı etkiler.

- **Müziğin çalacağı tenefüsler:** Müzik yalnızca Düzenle tablosunda **MP3 çal** tiki işaretli tenefüslerde çalar (**varsayılan kapalıdır**; sekmenin üstünde de uyarı vardır). Ders bitiş zili ve anonsundan sonra başlar, öğrenci zili çalınca kesilir; ezan vaktine denk gelirse başlamaz. Tik atıldığı anda kaydedilir; **↻ tüm günlere uygula** düğmesi tiki haftanın tüm günlerine yayar.
- **Çalma Modu:** **Tenefüs** (tenefüs süresi kadar; öğle arası için ayrı süre), **Süreli** (dk/sn; en az 1 sn — 0 dk 0 sn girilirse kutu otomatik 1 sn yapılır), **Adet** (N şarkı), **Süresiz** (öğrenci zili gelene kadar) ya da **🧠 Akıllı** (N akıllı kesit; "Kesit" süresi 0 ise otomatik: bitiş noktası **75–90 sn** arasında, bölüm bittiği yerde ya da ölçü sonunda ses kısılarak seçilir).
- **Çalma sırası:** **Karışık** ya da **Sıralı**. Çalınan şarkı, tüm şarkılar bitene kadar tekrar çalmaz; sonra liste başa döner (tur dönerken az önce çalan şarkı yeni turun başına gelmez). **Aynı şarkı farklı klasörlerde bulunsa da** (dosya adı aynıysa; büyük/küçük harf ve uzantı farkı sayılmaz) tek şarkı sayılır. **Tüm klasörler için tek ortak "tablo" vardır:** çalan şarkı, hangi gün olursa olsun tablodan düşer; program her seferinde o günün seçili klasörlerinde **tabloda kalan** şarkılardan rastgele seçer. Cuma ile diğer günlerin ortak klasörleri varsa o şarkılar da ortak tablodan düşer (Pazartesi çalan şarkı Cuma tabloda olmaz). Bugünün seçimindeki tüm şarkılar tablodan düşünce **yalnızca bu şarkılar** tabloya geri konur ve yeni tur başlar; diğer klasörlerin ilerlemesi silinmez (tüm klasörler seçiliyse bu, tablonun tamamen yeniden dolması demektir). Sekmenin alt satırında bugünün durumu ve **tabloda kalan** şarkı sayısı görünür. **Turu sıfırla** düğmesi tabloyu tamamen doldurur. **Turu sıfırla** düğmesi turu elle başa alır.
- **Klasörler:** **Genel** (tüm günler aynı klasörlerden çalar) ya da **Güne Göre**. Güne Göre'de en üstteki tik tüm günlerin tüm klasörlerini, her günün başlığındaki tik o günün klasörlerini açıp kapatır. **Bir günün bütün klasörleri kapatılırsa o gün müzik çalmaz** (günlüğe not düşülür); hiç ayarlanmamış bir gün Genel seçimi kullanır. Ekranda işaretli görünen klasörler ile çalmada kullanılanlar her zaman aynıdır. Sayı kutuları (süre, adet vb.) kutudan çıkınca izin verilen aralığa çekilir ve gösterilen değer kaydedilen değerle aynı olur.
- **Kayıt:** Bu sekmede **Kaydet düğmesi yoktur**; her değişiklik anında tarayıcıya ve sunucudaki `zil-ayarlar.json` yedeğine yazılır. Bilgisayar ve program kapanıp açılınca ayarlar (ve bu turda çalınan şarkılar) olduğu gibi gelir. (Sunucu yedeği yalnızca program `zil-baslat.bat` ile yerel sunucu üzerinden açıldığında çalışır; `zil.html` çift tıklanarak açılırsa yalnızca tarayıcı kaydı kullanılır.)

#### 🧠 Akıllı Kesit (tenefüs, öğrenci ve öğretmen/ders zili)

MP3 modunda **Tenefüs Çıkış**, **Öğrenci Girişi** ve **Öğretmen Girişi (ders zili)** kartlarının her birinde ayrı bir **🧠 Akıllı kesit** kutusu (ve ayrı **en çok** süresi) vardır. Hangi kartın kutusu işaretliyse o zil, sabit "X. saniyeden başla / Y saniye çal" yerine şarkıya özel hesaplanan bir kesitle çalar. Üç zil aynı şarkı sırasını kullanır:

1. **Analiz boş vakitte önceden yapılır:** Hiçbir ses çalmıyorken ve en yakın zile en az 150 sn varken (ders saatleri, öğle arası vb.) program her 30 sn'de bir şarkıyı — önce kuyrukta sıradakileri — arka planda analiz eder. Bilgisayar geceleri kapalı olsa da bir ders gününde kütüphane hazır olur. Hâlâ analizi olmayan bir şarkı, **kendisinden önceki zil çalınca** (tenefüs, öğrenci ya da öğretmen zili) sıradaki MP3 zili için seçilip o zaman analiz edilir; tenefüs müziği çalıyorsa bitmesi beklenir (en çok 5 dk). Arayüzü ve zil zamanlayıcısını yavaşlatmaz (Web Worker).
2. Analiz; ses seviyesi (enerji), vuruş/tempo ve şarkının tekrar eden bölümlerine (nakarat) bakarak **en coşkulu başlangıcı** bulur, **ilk vuruşa** oturtur.
3. Kesit **75–90 sn** uzunluğundadır (şarkı 75 sn'den kısaysa bütün çalar). Her kartta **en çok** süresi 20–120 sn arası değiştirilebilir (varsayılan 90). Bölüm bittiğinde, değilse üst sınırda **ölçü sonunda** ses kısılarak (2,5–4 sn fade-out) bitirilir. Ayrıca süre, **bir sonraki zilden en az 4 sn önce** biter (örn. öğrenci zili → öğretmen zili).
4. Analiz yapay zekâ servisi gerektirmez; tamamen bilgisayarda çalışır, internet gerekmez. Sonuç şarkı başına kaydedilir (`zilMp3Analiz`), aynı şarkı bir daha analiz edilmez.
5. **Güvenlik:** Analiz hazır değilse, başarısız olduysa ya da şarkı çözülemediyse zil **eski sabit ayarlarla** (süreli / tam şarkı) çalar — zil aksamaz. Kutusu işaretli olmayan zil türleri bu özellikten etkilenmez.
6. **🧪 Dene** düğmesi sıradaki şarkıyı analiz edip gerçek öğrenci zili gibi çalar; sonuç günlükte (başlangıç, süre, BPM) görünür.
7. **▶ Sürekli çal / ⏹ Durdur:** Sürekli çal, akıllı kesitleri art arda çalar; bir kesit bitince sıradaki şarkı başlar (sıradaki arka planda hazırlanır). Durdur, sesi kısarak keser. Başka bir ses (zil, anons vb.) devralırsa sürekli çalma kendiliğinden sona erer. 🧪 Dene gibi bilgisayarın ses çıkışından çalar; amfi rölesini açmaz.
8. Fade-in/out zamanlayıcıya değil sesin kendi saatine bağlıdır; dosya geç yüklense bile ses ani yükselmez veya kesilmez. Analiz arka planda düşük işlemci payıyla çalışır.
9. **Bellek dostu çözme:** MP3 ~20 sn'lik parçalar hâlinde çözülüp hemen hafif (22,05 kHz mono) diziye indirilir; ses çıkış aygıtı açılmaz. Tepe bellek şarkı uzunluğuna bağlı değildir (4 dk'lık şarkıda yaklaşık +105 MB; eskiden +226 MB). En çok ilk 6 dk analiz edilir. MP3 kareleri ayrıştırılamazsa eski tam çözüme dönülür.
10. **🔄 Farklı kesit seç:** Çalma geçmişi tablosunda, analizi kayıtlı şarkıların yanındaki 🔄 düğmesi o şarkı için **farklı bir bölüm** seçer (önceki kesitin ±25 sn'sinden uzak durur; son 4 reddedilen hatırlanır). Aynı analizi tekrarlamak aynı sonucu vereceğinden bu yöntem kullanılır. Başarısız olursa eski kesit korunur.

### 🕌 Ezan Sekmesi

- Ezan vakitlerinde otomatik zil çalmayı durdurmak için kullanılır (**🕌 Aktif** kutucuğuyla açılıp kapatılır).
- **Önce dk / Sonra dk toleransı**: Tek bir "± dk" toleransı yerine artık **ezandan önceki** ve **ezandan sonraki** süre ayrı ayrı belirlenebiliyor (örn. Önce: 2dk, Sonra: 2dk). Varsayılan her ikisi de **2 dakika**. Bir zil, ezan vaktinden "Önce dk" kadar erken ile "Sonra dk" kadar geç arasına denk geliyorsa çakışma sayılır.
- İl/İlçe seçilince günlük vakit bilgisi otomatik çekilir. Sistem tek bir kaynağa bağımlı değildir — Sunucu Proxy → Diyanet, Diyanet (doğrudan), diyanethaber.com.tr, Habertürk, NTV ve Aladhan API gibi birden fazla kaynağı sırayla dener; biri başarısız olursa otomatik olarak bir sonrakine geçer. İsterseniz vakitleri elle de girebilirsiniz (Manuel Vakit Girişi).
- **Manuel vakit düzeltmesi artık kalıcı kalıyor:** Manuel Vakit Girişi kutucuklarından tek bir namaz vaktini elle değiştirirseniz (örn. Öğle saatini düzeltirseniz), bu değer **o gün için** kalıcı olarak kullanılır — program tekrar otomatik vakit çekse (elle 🕌 Çek butonuna basılsa veya günlük otomatik çekim çalışsa) bile **elle girdiğiniz değerin üzerine yazılmaz**. Değiştirmediğiniz diğer vakitler normal şekilde otomatik güncellenmeye devam eder. Elle düzenlenmiş bir vakit, "Bugünkü Vakitler" listesinde ✎ simgesiyle işaretlenir. **↺ Bugünü Sıfırla** butonuyla o günkü tüm elle düzeltmeleri kaldırıp tekrar tamamen otomatik vakitlere dönebilirsiniz. (Bu düzeltmeler tarihe bağlıdır; ertesi gün otomatik olarak yeni çekilen vakitler kullanılır.)
- Ezan modu aktifken çakışan zil, **Çakışma Modu** ayarına göre davranır: sessizlik / sadece zil / sadece anons / ikisi de. **"⚠️ Zil Çalınamadı"** bildirimi yalnızca zilin gerçekten çalmayacağı modlarda (sessizlik, sadece anons) gösterilir. Çakışan tenefüste MP3 playlist de başlatılmaz.
- **Zil tablosundaki çakışma uyarısı**: Ana ekrandaki Zil Programı tablosunda, o satırda çalacak olan bir zil saati ezan vaktiyle çakışıyorsa, ilgili zilin altında kırmızı renkli bir uyarı görünür (örn. *"Öğle Ezanı Saati. Ses Kapalı"*) — böylece hangi zilin neden çalmayacağı zil çalmadan önce, tablodan görülebilir. Aynı satırdaki birden fazla zilden (örn. Tenefüs Çıkış + Öğrenci Zili) birden fazlası çakışıyorsa, her biri kendi altında ayrı ayrı uyarı gösterir.

### ⏻ Kapat / Kanal Sekmesi

- **Otomatik Kapatma**: Belirlediğiniz saatte bilgisayarın güvenli şekilde kapanmasını sağlar (önce anfi kapatma sinyali gönderilir, birkaç saniye sonra sunucu üzerinden `shutdown` komutu çalışır). Yalnızca program yerel sunucu üzerinden (`zil-baslat.bat`) çalışırken kullanılabilir. İki modu vardır: **🔁 Toplu Saat** — tek bir saat girilir, tüm günler o saatte kapanır (eski davranış). **📅 Güne Göre** — Pazartesi'den Pazar'a her gün için ayrı ayrı **aktif/pasif** tiki ve kendi **saat/dakika** seçimi yapılabilir (örn. hafta içi 17:00, hafta sonu kapatma pasif). Hangi mod seçiliyse durum satırı ("⏻ Kapatma: 17:00 — aktif" gibi) ona göre güncellenir; Güne Göre modunda o günün ayarı gösterilir.
- **Ses Çıkış Kanalı**: Bilgisayarda birden fazla ses çıkışı varsa (örn. HDMI + kulaklık) hangi kanaldan ses çıkacağını buradan seçip **🔄 Tara** ile cihazları yeniden tarayabilir, seçiminizi **💾 Kaydet** ile kalıcı hâle getirebilirsiniz.

### 📋 Manifest Sekmesi

Teknik bilgiler, versiyon geçmişi ve sistem mimarisi burada bulunur. Geliştirici referans belgesidir, normal kullanımda gerek yoktur.

---

## 📅 Zil Planları (A / B / C)

Sistem üç farklı zil planını destekler. Aynı gün için iki farklı program uygulamak gerektiğinde (örn. sınav günü) kullanılır.

| Plan | Ne Zaman Kullanılır? |
|------|----------------------|
| **Plan A** | Normal okul günü (varsayılan) |
| **Plan B** | Kısa gün, sınav günü veya özel program |
| **Plan C** | Blok ders programı (dersler çiftler/gruplar hâlinde birleştirilir, aralarında zil çalmaz) |

Her gün için hangi planın aktif olduğunu **Zil & Okul** sekmesinden seçebilirsiniz. Değişiklik anında kaydedilir.

Bir gün için hangi planın uygulanacağı tek bir kurala göre belirlenir: **elle seçim › Plan C tarih listesi › Plan B tarih listesi › günün kayıtlı planı**. Plan B ve C haftalık takvimleri aynı güne denk gelirse Plan C önceliklidir. İleri bir tarihte hangi planın çalışacağını ana sayfadaki **tarih çubuğuyla** önceden görebilirsiniz (elle seçim yalnızca bugün için geçerlidir).

---

## 🔉 Anfi (Amplifikatör) Kontrolü

Sistem, anfiyi her zil çalmadan önce otomatik olarak açar ve zil bittikten sonra kapatır. Bu sayede anfi sürekli açık kalmaz, enerji tasarrufu sağlanır.

**İlk Kurulum:**
1. Arduino'yu USB ile bilgisayara bağlayın.
2. Zil programını başlatın.
3. **Arduino** sekmesine gidin → **🔌 Yeni Port** butonuna tıklayın.
4. Açılan pencerede Arduino'yu seçin ve **Bağlan**'a tıklayın.
5. "Arduino otomatik bağlandı" mesajı görünürse başarılı.

**Sonraki Açılışlarda:** Arduino bağlı olduğu sürece sistem otomatik olarak tanır ve bağlanır, el ile bir şey yapmanıza gerek yoktur.

### 🛡️ Güvenlik Zaman Aşımı (Arduino)

Program çökerse, Chrome donarsa veya USB bağlantısı kesilirse anfi açık kalmasın diye `Arduino/anfi.ino` içinde bir güvenlik zaman aşımı vardır:

- Anfi **bilgisayar komutuyla** açıldıysa ve **2 dakika** boyunca bilgisayardan hiç komut gelmezse röle kendiliğinden kapanır (`UYARI:HOST_ZAMAN_ASIMI`). Program bağlıyken her 10 sn'de bir durum sorgusu gönderdiği için bu süre normalde dolmaz. Süre `HOST_ZAMAN_ASIMI_MS` sabitiyle değiştirilebilir.
- Anfi **butonla** (veya bilgisayar sessizken RF kumandayla) elle açıldıysa zaman aşımı uygulanmaz.
- Arduino bağlı değilken "Anfi Aç" denirse arayüz sahte "açık" göstermez; aktivite günlüğüne uyarı yazılır.
- RF kumanda yedeğinin bilgisayar kapalıyken de çalışması için Arduino'yu ayrı bir USB adaptörle besleyin.

---

## 🧩 Arduino Nedir ve Nasıl Kullanılır?

Arduino Uno, zil programı (Chrome) ile gerçek dünya arasındaki köprüdür. Ses, bilgisayarın ses çıkışından anfiye gider; Arduino ses üretmez, yalnızca üç iş yapar:

1. **Anfiyi açıp kapatır:** Röleyi sürerek anfinin 220V beslemesini anahtarlar. Program zilden önce anfiyi açar, ses bitince kapatır.
2. **RF kumandayı dinler:** 433 MHz alıcıdan gelen tuş sinyallerini bilgisayara iletir (Marş, Zil, Anfi, Dur).
3. **Elle kullanım ve güvenlik:** Fiziksel buton ve iki renkli LED ile anfi elle açılıp kapatılır; program sustuğunda anfi kendiliğinden kapanır (bkz. Güvenlik Zaman Aşımı).

### Parçalar ve Görevleri

| Parça | Pin | Görevi |
|-------|-----|--------|
| Röle modülü | D7 (IN) | Anfinin 220V hattını açar/kapatır. Aktif-LOW: pin LOW → anfi **AÇIK**, HIGH → **KAPALI** |
| Buton | D4 | Elle anfi aç/kapat (diğer ucu GND) |
| İki renkli LED | D11 (yeşil), D12 (kırmızı) | Yeşil = anfi açık, kırmızı = anfi kapalı |
| RF alıcı (4 kanal) | D2, D3, D5, D6 | CH1 Marş, CH2 Zil, CH3 Anfi, CH4 Dur |
| USB kablo | — | Bilgisayarla seri haberleşme (9600 baud) ve besleme |

### Buton ve LED Nasıl Çalışır?

- Kart açıldığında **kırmızı LED** yanar, röle kapalıdır (anfi kapalı).
- Butona bir kez basınca anfi değişir: kapalıysa açılır (**yeşil**), açıksa kapanır (**kırmızı**).
- **Elle açılan anfi otomatik kapanmaz;** kapatmayı unutmayın. Program komutuyla açılan anfi ise program 2 dakika sessiz kalırsa kendiliğinden kapanır.

### Bilgisayarla Haberleşme

Normal kullanımda bunları görmezsiniz; sorun gidermek veya test etmek için gerekir. Bağlantı USB seri port üzerinden, 9600 baud ile yapılır.

**Komutlar (bilgisayar → Arduino):**

| Komut | Ne yapar | Cevap |
|-------|----------|-------|
| `ANFI_AC` | Anfiyi açar (röle çeker) | `OK:ANFI_ACILDI` |
| `ANFI_KAP` | Anfiyi kapatır | `OK:ANFI_KAPATILDI` |
| `DURUM` | Durumu sorar (program bağlıyken 10 sn'de bir gönderir) | `DURUM:ACIK` veya `DURUM:KAPALI` |
| başka bir şey | — | `HATA:BILINMEYEN_KOMUT:<komut>` |

**Mesajlar (Arduino → bilgisayar):**

| Mesaj | Anlamı |
|-------|--------|
| `ZIL_ARDUINO_HAZIR` | Kart açıldı veya yeniden başladı |
| `OK:ANFI_ACILDI` / `OK:ANFI_KAPATILDI` | Anfi durumu değişti (komutla, butonla veya zaman aşımıyla) |
| `DURUM:ACIK` / `DURUM:KAPALI` | `DURUM` sorusunun cevabı |
| `MARS:TETIKLEME` | Kumanda CH1 — İstiklal Marşı |
| `ZIL:TETIKLEME` | Kumanda CH2 — zil çal |
| `ANFI:TOGGLE` | Kumanda CH3 — anfi aç/kapat (program canlıyken) |
| `DUR:TETIKLEME` | Kumanda CH4 — hepsini durdur |
| `BUTON:MANUEL_TETIKLEME` | Fiziksel butona basıldı |
| `ANFI:YEREL_TOGGLE` | CH3, bilgisayar sessizken anfiyi Arduino'da değiştirdi |
| `UYARI:HOST_ZAMAN_ASIMI` | 2 dakika komut gelmediği için anfi otomatik kapatıldı |

### İlk Kullanım ve Test

1. Devreyi aşağıdaki şemaya göre kurun. **İlk testi 220V tarafını bağlamadan yapın;** röle tıkını duymanız yeterlidir.
2. Kodu karta yükleyin (Kurulum bölümü, 3. adım).
3. Arduino IDE'de **Araçlar → Seri Monitör**'ü açın (9600 baud, satır sonu "Yeni satır") ve şunları deneyin:
   - Kart açılınca `ZIL_ARDUINO_HAZIR` görünmeli.
   - `DURUM` yazın → `DURUM:KAPALI`.
   - `ANFI_AC` yazın → röle tıklar, LED yeşil olur, `OK:ANFI_ACILDI` görünür. `ANFI_KAP` ile kapatın (komutla açılan anfi 2 dakika sonra kendiliğinden kapanır).
   - Butona basın → LED değişir, `BUTON:MANUEL_TETIKLEME` görünür.
   - Kumanda tuşlarına basın → ilgili mesajlar görünür.
4. Seri Monitörü **kapatın** (Seri Monitör ve Chrome aynı anda porta bağlanamaz), sonra zil programında **Arduino** sekmesinden **Yeni Port** ile bağlanın.

> 💡 Uno, seri port her açıldığında yeniden başlar; bu sırada röle kapalıya döner (anfi kısa süre kapanır). Bilgisayar kapalıyken RF kumanda yedeğinin çalışması için Arduino'yu ayrı bir USB adaptörle besleyin. Zaman aşımı süresi gibi ayarları değiştirmek için `Arduino/anfi.ino` dosyasını IDE'de düzenleyip kartı yeniden yükleyin.

---

## 🔌 Arduino Bağlantı Şeması

![Arduino devre bağlantı şeması](Arduino/devre-semasi.svg)

*Şema: `Arduino/devre-semasi.svg`. Aşağıdaki metin şeması aynı bağlantıların kısa listesidir.*

```
Arduino Uno
├── Pin 7  ──── Röle IN (anfi 220V kontrolü)
├── Pin 11 ──[100Ω]──── Yeşil LED + (anfi açık göstergesi)
├── Pin 12 ──[150Ω]──── Kırmızı LED + (anfi kapalı göstergesi)
├── Pin 4  ──── Buton (diğer ucu GND — manuel anfi aç/kapat)
│
├── Pin 2  ──── RF Alıcı CH1-A (İstiklâl Marşı)
├── Pin 3  ──── RF Alıcı CH2-A (Zil çal)
├── Pin 5  ──── RF Alıcı CH3-A (Anfi aç/kapat)
├── Pin 6  ──── RF Alıcı CH4-A (Her şeyi durdur)
│
├── 5V     ──── Röle VCC
│               RF Alıcı VCC (5V veya 12V — modele göre)
└── GND    ──── Röle GND, LED(-), Buton, RF Alıcı tüm CH-B(COM), LED ortak katot
```

**Röle Bağlantısı (Anfi Tarafı):**
```
220V Şebeke ──[SİGORTA]──── Röle COM
                             Röle NO ──── Anfi 220V girişi
                             (Anfi açıldığında NO-COM kısa devre olur)
```

> ⚠️ 220V ile çalışırken mutlaka **yetkili bir elektrikçiye** yaptırın!

---

## 📡 RF Uzaktan Kumanda (Fiziksel)

433 MHz 4 kanallı RF kumanda ile sınıf dışından sistemi kontrol edebilirsiniz.

| Kumanda Tuşu | Varsayılan Fonksiyon (değiştirilebilir) |
|--------------|-----------|
| **A (CH1)** | 🎖 İstiklâl Marşı çal |
| **B (CH2)** | 🔔 Zil çal |
| **C (CH3)** | 🔉 Anfi aç / kapat (toggle) |
| **D (CH4)** | ⏹ Her şeyi durdur |

> 🎛 Tuşların işlevi sabit değildir: **Ayarlar → Uzaktan Kumanda** sekmesinden her tuşa farklı bir ses, bilgisayardan seçilen bir MP3 ya da başka bir eylem atanabilir (aşağıya bakın).

**C (CH3) yerel yedek:** Zil programı çalışırken C tuşu yalnızca programa haber verir, anfiyi program açıp kapatır. Bilgisayardan son **25 saniyedir** komut gelmiyorsa (program kapalı/çökmüş) Arduino anfiyi doğrudan kendisi açıp kapatır (`ANFI:YEREL_TOGGLE`). A, B ve D tuşları ses gerektirdiği için bilgisayara bağlı kalır.

**Kumanda Menzili:** Açık alanda ~30–50 metre, duvarlar arasında ~10–20 metre.

**RF Alıcı Bağlantısı:**
- Her kanalın **A (NO)** çıkışı → ilgili Arduino pinine (2, 3, 5, 6)
- Her kanalın **B (COM)** çıkışı → Arduino GND
- Dahili pull-up direnci kullanıldığı için harici direnç **gerekmez**

### 🎛 Tuş Atamalarını Değiştirme (Ayarlar → Uzaktan Kumanda)

**Ayarlar → 🎛 Uzaktan Kumanda** sekmesinde dört tuşun her biri için bir açılır liste bulunur. Seçince ayar **anında ve kalıcı** kaydedilir (`zilKumandaAtama`, `zil-ayarlar.json` yedeğine de yazılır). Listede şunlar vardır:

| Seçenek | Ne yapar? |
|---------|-----------|
| **Program sesleri** — Zil, İstiklâl Marşı, Saygı Duruşu 1 dk, Saygı Duruşu 2 dk | Bir kez çalar |
| **Program sesleri** — Deprem İkaz (alarm), Deprem Tahliye / Siren | Ana sayfada ayarladığınız **tekrar sayısı (süre)** kadar çalar |
| **zilsesleri klasöründeki dosyalar** | Klasördeki herhangi bir ses bir kez çalar |
| **💻 Bilgisayardan MP3 seç…** | Bilgisayarınızdan istediğiniz bir ses dosyasını seçersiniz; dosya `zilsesleri/kumanda_A.mp3` (B/C/D için `kumanda_B…`) adıyla kopyalanır, böylece program yeniden açılınca da çalışır |
| **Anfi aç / kapat** | Anfiyi değiştirir (eski C davranışı) |
| **Dur** | Çalan her şeyi durdurur (eski D davranışı) |
| **Hiçbir şey yapma** | Tuş devre dışı kalır |

- Her satırdaki **▶ Dene** düğmesi, kumandaya basmadan atamayı dener. **↺ Varsayılanlara dön** dört tuşu da eski haline getirir.
- Çalan sesin kendi tuşuna tekrar basmak zil/marş/dosyayı **duraklatır / devam ettirir**, alarm ve sireni **durdurur**. Sesi kesmek için bir tuşa **Dur** atanmış olmalıdır (varsayılan olarak D).
- Bilgisayardan dosya seçmek için programın **bilgisayarın kendisinde** (`localhost`) açık olması gerekir; üst sınır 50 MB.
- Arduino kodunu değiştirmeniz gerekmez: kart yine aynı dört mesajı gönderir, program bunları A–D tuşu olarak yorumlar.
- C tuşunun **yerel yedeği** (bilgisayar 25 sn sessizse Arduino anfiyi kendisi değiştirir) atamadan bağımsızdır; yalnızca program kapalıyken devreye girer.

> 💡 Bu RF kumanda, aşağıdaki **telefon kumandasından farklı, fiziksel bir
> donanımdır** — Wi-Fi/ağ gerektirmez, sadece kısa menzilde çalışır. İkisi
> birbirinin yerine geçmez, ihtiyaca göre birlikte kullanılabilir.

---

## 📱 Telefondan / Mobil Cihazdan Bağlanma (Uzaktan Kumanda)

Öğretmen veya idareci, sınıf dışında/koridorda/bahçedeyken **cep
telefonunun tarayıcısından** zili, marşı veya saygı duruşunu tetikleyebilir
— ayrı bir uygulama kurmaya gerek yoktur, herhangi bir tarayıcı yeterlidir.

### Nasıl çalışır — büyük resim

```
[Cep Telefonu — herhangi bir tarayıcı]
         │  Wi-Fi (aynı yerel ağ)
         ▼
http://<bilgisayarın-yerel-IP'si>:<port>/kumanda
         │
         ▼
[Python sunucu — zunucu/handler.py]
   ├── PIN doğru mu? → oturum çerezi ver
   ├── Butona basılan komutu bellekte tut (POST /api/remote)
         │
         ▼  (okul bilgisayarındaki Chrome sekmesi her 1 saniyede bir sorar)
[zil.html — okul bilgisayarındaki Chrome, GET /api/remote-poll]
         │
         ▼
executeRemoteCmd(cmd) → manualPlay() / stopAll()
         │
         ▼
Ses gerçekten okul bilgisayarından, anfi üzerinden çalar
```

**Önemli:** Telefon **doğrudan ses çalmaz**. Telefon yalnızca okul
bilgisayarına "şu sesi çal" komutunu gönderir; sesi asıl çalan ve anfiyi
tetikleyen her zaman okul bilgisayarındaki `zil.html` sekmesidir. Bu yüzden:

- Okul bilgisayarındaki program (Chrome sekmesi) **açık ve çalışır durumda
  olmalıdır**. Program kapalıysa telefon üzerinden gönderilen komutun bir
  etkisi olmaz.
- Telefon sadece **aynı yerel ağda (aynı Wi-Fi)** olduğu sürece çalışır.
  İnternet üzerinden, farklı bir ağdan (örn. mobil veri ile evden)
  **bağlanılamaz** — port yönlendirme (port forwarding) yapılmadığı sürece
  bu bir yerel ağ özelliğidir, genel internete açık değildir.
- Sunucu `0.0.0.0` üzerinde dinlediği için ağdaki tüm cihazlardan
  erişilebilir; yani `/kumanda` adresine bir başka bilgisayarın
  tarayıcısından da girilebilir — özellik yalnızca telefona özgü değildir,
  "ağdaki herhangi bir tarayıcıdan uzaktan kumanda" olarak düşünülmelidir.

### Adım adım kullanım

**1) Adresi ve PIN'i öğrenin**

Program başlatıldığında (`zil-baslat.bat`), açılan siyah konsol penceresinde
şu satırlar görünür:

```
[ZIL] Network : http://192.168.1.10:8765/zil.html
[ZIL] Remote  : http://192.168.1.10:8765/kumanda
[ZIL] Kumanda PIN : 384729  (kumanda-pin.json dosyasından değiştirilebilir)
```

- `192.168.1.10` ve `8765` sizin ağınıza ve o anki porta göre farklı olacaktır.
- **PIN her açılışta aynıdır** (rastgele üretilip `kumanda-pin.json` dosyasına
  kaydedilir); değiştirmek isterseniz bu dosyayı elle düzenleyebilirsiniz.
- Konsol penceresi kapatılırsa bu bilgiyi tekrar görmek için programı yeniden
  başlatmanız gerekir (veya `kumanda-pin.json` dosyasını doğrudan açarsınız).

**2) Telefondan bağlanın**

Telefonunuzun **okul Wi-Fi ağına bağlı olduğundan** emin olun, ardından
tarayıcıdan (Chrome, Safari, hangisi olursa) `http://192.168.1.10:8765/kumanda`
adresine gidin (kendi IP/port bilginizle).

**3) PIN girin**

Karşınıza koyu temalı, ortalanmış bir "🔒 Zil Kumanda — PIN Girin" ekranı
gelir. 6 haneli PIN'i girip **Giriş**'e basın. PIN doğruysa oturum 24 saat
boyunca hatırlanır — bu süre içinde aynı telefon/tarayıcıdan tekrar PIN
girmenize gerek kalmaz. (Tarayıcı verileri temizlenirse veya 24 saat
dolarsa PIN tekrar sorulur.)

**4) Kumanda ekranını kullanın**

Giriş başarılıysa 5 büyük dokunmatik buton görünür:

| Buton | Etki |
|---|---|
| 🎖 **İstiklâl Marşı** | Okul bilgisayarında marşı çalmaya başlatır |
| 🤲 **Saygı Duruşu 1dk** | 1 dakikalık saygı duruşu sesini çalar |
| 🤲 **Saygı Duruşu 2dk** | 2 dakikalık saygı duruşu sesini çalar |
| 🔔 **Zil Çal** | Manuel zil sesini çalar |
| ⏹ **DURDUR** | O an çalan her şeyi anında durdurur |

Sağ üstte **TR / EN** dil seçimi de vardır; seçim telefonda hatırlanır.
Bir butona basıldığında ekranda kısaca "Gönderiliyor..." ardından
"✅ ..." veya "❌ ..." durum mesajı görünür.

**5) Okul bilgisayarında ne olur?**

Komut, okul bilgisayarındaki `zil.html` sekmesine ulaştığında ekranın
aktivite kaydına (log) 📡 simgesiyle birlikte "Kumanda: ..." şeklinde bir
satır eklenir; ilgili ses normal şekilde anfi üzerinden çalar. Program henüz
açılış aşamasındaysa ve ses dosyaları tam yüklenmediyse, gelen komut
kaybolmaz — ses yüklenene kadar beklemeye alınır ve yüklenir yüklenmez
çalınır.

### Aynı anda birden fazla kişi kullanabilir mi?

Evet — sistemde ayrı kullanıcı hesapları yoktur, tek bir PIN vardır. PIN'i
bilen (veya tarayıcısında oturumu açık kalan) herkes kumanda sayfasını
kullanabilir. Bu, birden fazla idareci/öğretmenin aynı PIN ile farklı
telefonlardan bağlanabileceği anlamına gelir; aynı zamanda PIN'in
paylaşılmaması gereken bir "ortak şifre" gibi davranması gerektiği anlamına
da gelir.

### Güvenlik notu

Sunucu kodundaki geliştirici notuna göre, bu özelliğin **önceki bir
sürümünde** `/kumanda` sayfasına ağdaki **herkes şifresiz** erişebiliyordu.
PIN + oturum çerezi katmanı bunu kapatmak için sonradan eklendi. Güncel
sürümde doğru PIN girilmeden ne kumanda butonları görünür ne de
`/api/remote` komutu sunucu tarafından kabul edilir. Okulun Wi-Fi ağına
giren herkes teorik olarak `/kumanda` adresini deneyebileceğinden (adres
gizli değildir, sadece PIN'lidir), PIN'i okul dışına yaymamak ve gerekirse
`kumanda-pin.json` dosyasından periyodik olarak değiştirmek önerilir.

**Kasım 2026 güvenlik sertleştirmesi** (`zunucu/guvenlik.py`):

- **Dosya allowlist'i:** Sunucu artık yalnızca arayüzün ihtiyaç duyduğu dosyaları (`zil*.html`, `svg/`, `locales/`, `zilsesleri/`, `mp3/`, `twemoji.min.js`) sunar. `kumanda-pin.json`, `zil-ayarlar.json`, `log/`, `yedek/`, `zunucu/*.py` ve `chrome-profil/` ağdan **okunamaz**.
- **API kimlik denetimi:** Tüm `/api/*` uçları (kapatma, çıkış, ses yükleme, ayarlar, dosya taşıma…) yalnızca **bu bilgisayardan** (kiosk Chrome) veya **PIN ile giriş yapmış** oturumdan çalışır. Ağdaki diğer cihazlar `401` alır.
- **PIN kaba kuvvet koruması:** Aynı IP'den 5 hatalı denemeden sonra 5 dakika kilit.
- **CORS kaldırıldı + Host/Origin denetimi:** Başka bir web sitesi (ör. öğrencinin açtığı sayfa) API'ye istek gönderemez; DNS-rebinding engellenir.
- **Girdi doğrulama:** Uzaktan komutlar beyaz listeyle sınırlı (`anthem, tribute, tribute2min, bell, stop`); dosya taşıma/geri yükleme yalnızca `zilsesleri/` ve `mp3/` altındaki ses dosyalarında çalışır; yüklenen dosya adı ve ezan `ilce` parametresi doğrulanır.
- **Güvenlik başlıkları:** `nosniff`, `X-Frame-Options: DENY`, `frame-ancestors 'none'`.
- Windows güvenlik duvarı kuralı artık yalnızca **yerel alt ağdan** (`remoteip=localsubnet`) gelen bağlantılara izin verir.

> ⚠️ Eski sürümden güncellerken `kumanda-pin.json` dosyasındaki PIN'i **mutlaka değiştirin** (eski sürümde ağdan okunabiliyordu).

### Sık karşılaşılan sorunlar (telefon kumandası)

| Belirti | Olası Sebep / Çözüm |
|---|---|
| Telefon adrese hiç ulaşamıyor | Telefon farklı bir Wi-Fi ağında veya mobil veride olabilir; aynı ağa bağlanın. Okul bilgisayarında/ağında güvenlik duvarı port'u engelliyor olabilir. |
| PIN'i bilmiyorum | Program konsol penceresinde (`[ZIL] Kumanda PIN : ...`) yazar; pencere kapandıysa `kumanda-pin.json` dosyasını açın. |
| Butona basıyorum ama ses çalmıyor | Okul bilgisayarındaki `zil.html` sekmesinin açık ve çalışır durumda olduğundan emin olun — sesi telefon değil, o sekme çalar. Ayrıca bilgisayarda tarayıcı ses izninin bir kez tıklanarak etkinleştirilmiş olması gerekir. |
| "❌ Bağlantı hatası" yazıyor | Sunucu (Python) kapanmış olabilir; okul bilgisayarında programın hâlâ açık olduğunu kontrol edin. |
| 24 saat sonra PIN tekrar soruluyor | Bu normaldir — oturum çerezinin süresi (24 saat) dolmuştur, PIN'i tekrar girmeniz yeterlidir. |

---

## 🎵 Ses Dosyaları

Tüm ses dosyaları `zilsesleri/` klasöründe bulunmalıdır. Sistem açılışta bu klasörü tarar ve dosyaları otomatik yükler.

> 💡 **Varsayılan ses:** Tüm zil tipleri (Tenefüs, Öğrenci, Öğretmen, Toplanma) varsayılan olarak `zil.mp3` ile çalar. Özel dosya yüklemek **isteğe bağlıdır** — 📁 ile farklı bir MP3 seçtiğinizde o zil tipi kendi sesiyle çalar, diğerleri `zil.mp3` ile devam eder. Ayarlar panelinde varsayılan (zil.mp3) çalan tipler turuncu, özel dosyası olanlar yeşil gösterilir.

| Dosya Adı | Açıklama | Kullanıldığı Yer |
|-----------|----------|------------------|
| `zil.mp3` | Genel zil | Manuel "🔔 Zil" butonu, RF kumanda |
| `zil_tenefus.mp3` | Tenefüs/son zil sesi | Ders bitişi, gün sonu zili |
| `zil_ogrenci.mp3` | Öğrenci girişi zili | Tenefüs sonu (öğrenci girişi) |
| `zil_ogretmen.mp3` | Öğretmen girişi zili | Ders başlangıcı (öğretmen girişi) |
| `zil_toplanma.mp3` | Sabah toplanma zili | Toplanma saati |
| `IstiklalMarsi.mp3` | İstiklâl Marşı | Tören, RF-A tuşu |
| `saygi1.mp3` | Saygı duruşu (1 dk) | Tören öncesi |
| `saygi2.mp3` | Saygı duruşu (2 dk) | Tören öncesi |
| `depremikaz.mp3` | Deprem ikaz tonu | Deprem tatbikatı |
| `siren.mp3` | Tahliye sireni | Deprem tatbikatı |
| `anons_tenefus.mp3` | Tenefüs çıkışı anonsu (varsayılan; pakette var) | Zil sonrası (Ses → Anons ayarı) |
| `anons_toplanma.mp3` | Toplanma anonsu | Zil sonrası (Ses → Anons ayarı) |
| `anons_mars.mp3` | İstiklâl Marşı / Tören anonsu | Pazartesi toplanma zilinden sonra, toplanma anonsu yerine; Cuma tören zili ezanla çakışırsa (Ses → Anons ayarı → "İstiklâl Marşı / Tören Anonsu") |
| `anons_ogretmen.mp3` | Öğretmen girişi anonsu | Zil sonrası (Ses → Anons ayarı) |
| `anons_ogrenci.mp3` | Öğrenci girişi anonsu | Zil sonrası (Ses → Anons ayarı) |
| `anons_gunsonu.mp3` | Son zil / gün sonu anonsu | Zil sonrası (Ses → Anons ayarı) |

**Kendi Ses Dosyanızı Eklemek:**
- MP3 formatında olmalı.
- **Yöntem 1 (önerilen):** Ses sekmesinde ilgili kutucuğun 📁 butonuna tıklayıp dosyayı seçin — sistem otomatik olarak doğru adla (örn. `zil_ogrenci.mp3`) `zilsesleri/` klasörüne kalıcı kaydeder, ek bir işlem gerekmez.
- **Yöntem 2 (manuel):** Dosyayı doğru adla `zilsesleri/` klasörüne kendiniz kopyalayın, ardından programı yeniden başlatın (veya sayfayı F5 ile yenileyin). Dosya adı bu sayfadaki tabloyla **birebir eşleşmelidir** (`zil_ogrenci.mp3` gibi), aksi halde sistem dosyayı tanıyamaz.

---

## 🚨 Deprem Tatbikatı Modu

Ana ekrandaki **⚠️ İkaz** ve **🚨 Siren** butonları deprem tatbikatı için kullanılır.

- **İkaz**: `depremikaz.mp3` dosyasını tekrar tekrar çalar (tatbikat başladı sinyali).
- **Siren (Tahliye)**: `siren.mp3` dosyasını çalar (tahliye başladı sinyali).
- Her iki mod için çalma süresi ve tekrar sayısı arayüzden ayarlanabilir.
- **⏹ Durdur** butonu ile tatbikat anında sonlandırılır.

---

## 🕌 Ezan Entegrasyonu

- **Zil & Okul** sekmesinden ezan özelliğini etkinleştirin.
- İlçenizi seçin — Diyanet İşleri Başkanlığı API'sinden günlük vakit bilgisi otomatik alınır.
- Ezan vakitlerinde zil çalmaz. Ezan süresi dolunca normal programa devam eder.
- İnternet bağlantısı yoksa bu özellik devre dışı kalır, program normal çalışmaya devam eder.

---

## ❓ Sık Sorulan Sorular

**S: Programı her gün manuel başlatmak zorunda mıyım?**
C: Windows Görev Zamanlayıcısı ile `zil-baslat.bat` dosyasını her gün sabah belirli bir saatte otomatik başlatabilirsiniz. Görev Zamanlayıcısı → Görev Oluştur → Tetikleyici: Her gün saat 07:30 → Eylem: `zil-baslat.bat`.

**S: Zil saatlerini değiştirdim ama etki etmedi?**
C: **Kaydet** butonuna bastığınızdan emin olun. Kaydetmeden sekmeden ayrılırsanız değişiklikler kaybolur.

**S: Arduino bağlı ama anfi çalışmıyor?**
C: Arduino sekmesine gidin, bağlantı durumunu kontrol edin. "Bağlı değil" yazıyorsa **🔌 Yeni Port** butonuyla tekrar bağlanın.

**S: Chrome'u kapattım ama kendiliğinden yeniden açıldı?**
C: Bu Chrome bekçisidir (bkz. Programı Başlatma). Programı kapatmak için arayüzdeki **Sistemi Kapat** düğmesini kullanın; Alt+F4 ile kapatılan Chrome yaklaşık 90 saniye içinde geri açılır.

**S: Tarayıcı profili silindi, ayarlarım gitti mi?**
C: Hayır. Tüm ayarlar `zil-ayarlar.json` dosyasında da tutulur ve program açılışta buradan geri yükler. Dosya bozulursa `yedek/` klasöründeki en yeni günlük kopyayı `zil-ayarlar.json` adıyla yerine koyun.

**S: Ses çıkmıyor?**
C: (1) Bilgisayar sesinin açık olduğundan emin olun. (2) Ses sekmesinde doğru ses kanalının seçili olduğunu kontrol edin. (3) Arayüzde herhangi bir yere tıklayın (tarayıcı ses iznini etkinleştirmek için bir kez tıklama gerektirir).

**S: "Python bulunamadı" hatası alıyorum?**
C: Python kurulu değil veya PATH'e eklenmemiş. Python'u [python.org](https://www.python.org/downloads/)'dan indirin, kurulum sırasında **"Add Python to PATH"** seçeneğini işaretleyin.

**S: Chrome açılıyor ama sayfa gelmiyor?**
C: Python sunucusunun başlaması birkaç saniye alır. 15 saniye bekleyin. Hâlâ açılmıyorsa BAT penceresinde hata mesajı var mı kontrol edin.

**S: Ağdaki başka bir bilgisayardan veya telefondan kumanda edebilir miyim?**
C: Evet. `http://[sunucu-ip]:[port]/kumanda` adresine gidin (örn. `http://192.168.1.10:8765/kumanda`) ve konsol penceresinde yazan 6 haneli PIN'i girin. Bu, telefon dahil aynı Wi-Fi ağındaki herhangi bir cihazın tarayıcısından çalışır. Ayrıntılı kullanım, adres/PIN'i nereden bulacağınız ve olası sorunlar için bkz. [📱 Telefondan / Mobil Cihazdan Bağlanma](#-telefondan--mobil-cihazdan-bağlanma-uzaktan-kumanda).

**S: Tenefüs, öğrenci ve öğretmen zilleri için ayrı ses tanımladım ama hâlâ eski zil çalıyor?**
C: Dosya adının tabloyla birebir eşleştiğinden emin olun (`zil_ogrenci.mp3`, `zil_ogretmen.mp3`, `zil_tenefus.mp3`, `zil_toplanma.mp3`). Ses sekmesinden 📁 ile yüklediyseniz otomatik kaydedilir; klasöre elle kopyaladıysanız sayfayı F5 ile yenilemeniz gerekir.

**S: Hakkında panelindeki telefon numarasına tıklayınca ne oluyor?**
C: WhatsApp sohbeti açılır (bilgisayarda WhatsApp masaüstü uygulaması kuruluysa onu, değilse WhatsApp Web'i açar). Sadece numarayı kopyalamak isterseniz yanındaki 📋 butonunu kullanın.

---

## 🔧 Sorun Giderme

### Siyah Konsol Ekranı Açılıp Kapanıyor

`zil-baslat.bat` dosyasına sağ tıklayın → **Yönetici Olarak Çalıştır**. Firewall kuralı ekleme yetkisi gerekiyor.

### "Port Bulunamadı" veya Sunucu 15 Saniyede Başlamadı

- Python kurulu mu? (`python --version` komutuyla kontrol edin)
- `zunucu/sunucu.py` dosyası mevcut mu?
- Antivirüs yazılımı Python'u engelliyor olabilir. Python.exe için istisna tanımlayın.

### Anfi Sürekli "Kapalı" Görünüyor / Elle Açılmıyor

Anfinin durumunu program değil **Arduino'nun yanıtı** belirler: program `ANFI_AC` gönderir, Arduino `OK:ANFI_ACILDI` yanıtını verince ekranda "açık" olur. Sırayla kontrol edin:

1. **Port bağlı mı?** Ayarlar → 🔌 Arduino sekmesinde USB noktası yeşil ve "Bağlı" yazmalı. Arduino'yu ilk kez takıyorsanız (ya da `chrome-profil` klasörü silindiyse) **Yeni Port Seç** düğmesiyle Arduino'yu bir kez seçmeniz gerekir; sonraki açılışlarda otomatik bağlanır. Bağlı değilken soldaki anfi düğmesine basarsanız program artık önce bağlanmayı dener, olmazsa port seçme penceresini açar.
2. **Doğru adrese mi girdiniz?** Web Serial yalnızca `localhost` (yani `zil-baslat.bat` ile açılan sayfa) ve Chrome/Edge'de çalışır. Telefondan ya da başka bilgisayardan IP adresiyle açılan sayfada Arduino'ya bağlanılamaz.
3. **Başka program portu tutuyor mu?** Arduino IDE'nin Seri Monitörü veya başka bir terminal açıksa port meşgul olur; kapatıp tekrar bağlanın.
4. **Arduino kodu yüklü mü?** `Arduino/anfi.ino` dosyasını karta yükleyin (kart: Arduino Uno, 9600 baud). Bağlanınca Anfi sekmesinin olay satırında **"Arduino hazır"** görünmelidir; kart 5 saniye içinde hiç mesaj göndermezse program **"Arduino bağlandı ama hiç mesaj göndermedi"** uyarısı yazar (çoğunlukla `anfi.ino` karta yüklenmemiştir). Kodu yükledikten sonra Arduino IDE'nin Seri Monitörünü (9600 baud) kapatmayı unutmayın. Komuta yanıt gelmezse program 3 saniye sonra **"Arduino ANFI_AC komutuna yanıt vermedi"** uyarısı yazar; "Arduino: ..." ile başlayan satırlar kartın gönderdiği beklenmeyen mesajlardır.
5. **Yanıt var ama röle çekmiyor mu?** Ekranda "açık" yazıyor, Arduino'daki yeşil LED yanıyor ama anfi gelmiyorsa sorun röle tarafındadır: röle modülünüz HIGH ile çalışıyorsa `anfi.ino` içindeki `ROLE_ACIK`/`ROLE_KAPALI` değerlerini değiştirin, röle VCC/GND ve IN (D7) kablolarını ve anfinin 220V bağlantısını kontrol edin.
6. **Windows USB güç tasarrufu:** Bağlantı sık kopuyorsa `arduino-usb-fix.bat` dosyasını bir kez yönetici olarak çalıştırın.

### COM Port Otomatik Bağlanmıyor

1. Arduino'nun USB kablosunun takılı olduğundan emin olun.
2. Arduino sekmesine gidin → **🔌 Yeni Port** butonuna tıklayın → listeden Arduino'yu seçin.
3. Arduino sürücüsü kurulu olmayabilir. Arduino IDE'yi kurmak sürücüleri de yükler.
4. **USB bağlantı sorunları için:** `arduino-usb-fix.bat` dosyasını sağ tıklayıp **Yönetici olarak çalıştır** ile bir kez çalıştırın. Windows'un USB güç yönetimini devre dışı bırakır — bilgisayar artık Arduino'yu uyutmaz. Sorun tekrarlarsa Arduino'yu çıkarıp yeniden takın; program otomatik olarak yeniden bağlanır.

### Kumandadan Ses Çalmıyor

- Program açıldıktan sonra **en az bir kez arayüze tıklayın**. Chrome güvenlik politikası gereği ilk tıklamaya kadar ses çalmaz.
- Ses dosyaları yüklü mü? Ses sekmesinde kontrol edin.
- Tuşa ne atandığını **Ayarlar → Uzaktan Kumanda** sekmesinden kontrol edin; ▶ Dene düğmesi sesin çalıp çalmadığını gösterir. Bilgisayardan seçilen dosya silindiyse tuşa yeniden atayın.

### Neden Çalmadığını Bulma (Log)

Sunucu çıktısı program klasöründeki `log/zil-sunucu.log` dosyasına da yazılır (1 MB'a ulaşınca döner, 3 eski dosya saklanır). Chrome'un yeniden başlatılması, ayar kaydı hataları veya sistem kapatma komutunun çalışmaması gibi durumların nedenini buradan görebilirsiniz.

### Zil Çalmıyor

- Bilgisayar saatinin doğru olduğundan emin olun.
- Doğru gün planının seçili olduğunu kontrol edin (Plan A/B/C).
- O gün için ilgili zil satırında onay kutucuğunun işaretli olduğuna bakın.
- Ses sekmesinden ses dosyasının yüklü olduğunu doğrulayın.

---

## 🆕 Sürüm Notları

**9 Aralık 2026**
- **Akıllı kesit uzadı (75–90 sn) ve tenefüs/ders zillerine de eklendi:** Akıllı kesit artık her yerde **75–90 sn** uzunluğunda (eskiden 20–60 sn): tenefüs müziğindeki 🧠 Akıllı mod, ana sayfadaki elle akıllı çalma ve MP3 zil modundaki zillerde. MP3 Zil Modu ayarlarında **Tenefüs Çıkış** ve **Öğretmen Girişi (ders zili)** kartlarına, öğrenci kartındaki gibi **🧠 Akıllı kesit** kutusu ve **en çok** süresi eklendi; üç kartın ayarı birbirinden bağımsız. Her kesit bir sonraki zilden en az 4 sn önce biter; sıradaki MP3 zilinin şarkısı, kendinden önceki zil çalınca hazırlanır. Eski kayıtlı "en çok 60 sn" değeri 90'a taşındı; eski 20–60 sn analizleri geçersiz sayıldı, şarkılar boş vakitte bir kez yeniden analiz edilir (analiz hazır değilse zil eski sabit ayarlarla çalar, aksamaz).
- **MP3 ses seviyesi çubuğu ve ses normalizasyonu:** Ana sayfadaki ses panelinde Ana ve Marş çubuklarının yanına **🎵 MP3** çubuğu eklendi (varsayılan **%70**, Ana sesin yüzdesi); şarkılar artık zil/anons sesinden bağımsız ayarlanabiliyor. **Norm** kutusu açıkken her şarkının ses yüksekliği ölçülüp (LUFS) saklanır ve çalarken yüksek sesli şarkı kısılır, kısık olan yükseltilir. Ölçüm boş vakitte arka planda yapılır; ölçülmemiş şarkı geçici kısık başlayıp ölçüm bitince düzelir. Dar ekranlarda çubuklar alt satıra geçer.
- **Tenefüs müziği: tüm günler için tek ortak "tablo":** Cuma gibi farklı klasör seçilen günün turu bitince liste tamamen sıfırlanıyor, diğer günlerin ilerlemesi de siliniyordu. Artık tek bir ortak tablo var: çalan şarkı hangi gün olursa olsun tablodan düşer, program seçili klasörlerde tabloda kalanlardan rastgele seçer, ortak klasörlerdeki şarkılar günler arasında tekrar etmez. Bugünün seçimindeki şarkılar bitince yalnızca onlar tabloya geri konur (diğer klasörlerin ilerlemesi korunur). Sekmenin durum satırı "tabloda kalan: x/y" gösterir. Eski kayıtlı liste aynen kullanılır (`zilTenefusCalinan`).
- **Tenefüs müziğinde aynı şarkı tur bitmeden tekrar çalıyordu (düzeltildi):** "Çalınanlar" takibi şarkıyı klasör adıyla birlikte tuttuğu için, aynı şarkı iki ayrı klasörde bulunuyorsa program onları farklı şarkı sayıyor ve aynı şarkı bir seride (örn. 1. ve 3. kesit) iki kez çalabiliyordu. Artık şarkı kimliği yalnızca dosya adından (uzantısız, büyük/küçük harfsiz) oluşur: aynı şarkı tek sayılır ve turda yalnızca bir kez çalar. Ayrıca tur bittiğinde yeni tur az önce çalan şarkıyla başlayıp art arda tekrar etmez. Eski kayıtlı "çalınanlar" listesi aynen kullanılır. (Seçili klasörlerde toplam şarkı sayısı seri uzunluğundan azsa, örn. 2 şarkı için 3 kesit, tekrar kaçınılmazdır; olay kaydına "yeni tur başladı" yazılır.)
- **Akıllı tenefüs müziği anfi kapalıyken çalıyordu (düzeltildi):** Zil ve anons bitince anfinin "kapat" sayacı (Anfi sekmesindeki zil sonrası süre) başlıyordu; 🧠 Akıllı mod ise şarkıyı analiz ederken (birkaç saniye) bu sayaç dolup anfi kapanıyor, kesit sessiz çalıyordu. Artık seri başlarken sayaç iptal edilir, her kesitten hemen önce anfi açık değilse yeniden açılır ve ısınma süresi beklenir; seri bitince (ya da tenefüs süresi dolunca) anfi ayarlı süre sonra kapanır. Öğrenci zili ya da DUR serinin ortasında kesince anfiyi o akış yönetir. Ana sayfadaki elle akıllı çalma da her kesitten önce anfiyi kontrol eder.
- **Anfi düğmesi bağlantı yokken sessizce "manuel açık" oluyordu (düzeltildi):** Arduino bağlı değilken ya da yanıt vermezken soldaki anfi düğmesine basınca durum "kapalı" kalıyor, ama program iç durumunu "manuel açık" sayıyordu; bu yüzden sonraki zillerde de anfi açılmıyor, hiçbir uyarı görünmüyordu. Artık: bağlı değilken düğmeye basınca önce kayıtlı porta bağlanılır, olmazsa port seçme penceresi açılır; komuta Arduino 3 saniye içinde yanıt vermezse olay kaydına net bir uyarı yazılır ve "manuel açık" durumu geri alınır; Arduino'nun beklenmeyen mesajları (`HATA:...` vb.) da olay kaydında görünür. Sorun Giderme bölümüne "Anfi sürekli kapalı görünüyor" kontrol listesi eklendi.
- **Tenefüs müziği çalarken anfi açılmıyordu (düzeltildi):** Zamanlanmış tenefüs müziği (Tenefüs / Süreli / Adet / Süresiz modları) başlarken anfiye açma komutu (`ANFI_AC`) gönderilmiyordu; anfi zil sonrası kapanma süresinde kapandığı için müzik anfisi kapalı bir sistemde sessiz çalıyor, olay kaydında ise "şarkılar çaldı" yazıyordu. Artık müzik başlamadan önce anfi açılır, ısınma süresi (Anfi sekmesindeki "zil öncesi açılma") beklenir ve müzik ondan sonra başlar; anfi elle ya da zaten açıksa beklenmez, kart bağlı değilse müzik yine çalar. Isınma beklenirken öğrenci zili çalarsa bekleyen müzik başlatılmaz. 🧠 Akıllı mod ise bu düzeltmenin dışında kalmıştı; o da aşağıdaki "4 Aralık" maddesinde düzeltildi.
- **Tenefüs Müziği — gün seçimi ekranla çalma uyumlu:** Güne Göre klasör seçiminde bir günün bütün klasör tikleri kapatılınca ekran "kapalı" gösteriyor ama müzik tüm klasörlerden çalıyordu. Artık o gün müzik **çalmaz** ve günlüğe "tüm klasörler kapalı" notu düşer. Hiç ayarlanmamış bir günde "Genel" seçim varsa ekran da çalma da aynı seçimi kullanır (eskiden ekran tüm klasörleri işaretli gösterirken genel seçim çalıyordu).
- **Süreli modda 0 dk 0 sn artık sınırsız çalmaz:** Süre sıfır girilince otomatik durdurma kurulmadığı için müzik öğrenci zilini bekliyordu. Çalma sırasında en az 1 sn uygulanır; sayı kutusundan çıkılınca da 0/0 durumu 1 sn'ye çekilir.
- **Sayı kutuları gösterilen değeri kaydeder:** Sınır dışı bir değer (örn. öğle süresine 1) yazılıp kutudan çıkılınca, kutu eski değeri gösterirken sınırlanmış değer (5) kaydediliyordu; artık kutu kaydedilen değeri gösterir. Ana sayfadaki "adet" kutusu, tenefüs müziği çalarken hedef şarkı sayısını kaydırmaz.
- **Günlük ayar yedeği doğru zamanda alınıyor:** `yedek/zil-ayarlar-GÜN.json` artık günün ilk değişikliğinden **önce** alınır; yani bir önceki günün son hâlini içerir ve hatalı bir değişiklikten gerçekten geri dönülebilir (7 Kasım düzeltmesinde yedek ilk kayıttan sonra alındığı için o günün ilk değişikliğini de içeriyordu).
- **Tenefüs Müziği sekmesine uyarı satırı eklendi:** "Müzik yalnızca tabloda 🎵 MP3 Çal işaretli tenefüslerde çalar (varsayılan kapalı)". Yeni metinler Türkçe/İngilizce dil dosyalarına ve gömülü yedek sözlüklere işlendi.
- **Ayar kalıcılığı denetlendi:** Tenefüs Müziği ayarları (`zilTenefusMuzik`) ve tur listesi (`zilTenefusCalinan`) her değişiklikte localStorage'a ve `zil-ayarlar.json` dosyasına yazılır, açılışta geri yüklenir; bozuk ayar dosyası günlük yedekten kurtarılır.
- **`zil-baslat` için simge:** Çan çizimli, lacivert zeminli, portakal–sarı geçişli ve yarış şeritli yeni `zil.ico` (16–256 piksel) ve aynı simgenin `zil.png` hâli eklendi. `kisayol-olustur.bat` masaüstüne simgeli "Zil Sistemi" kısayolu oluşturur.
- **MP3 panelindeki desenin rengi RGB olarak değişiyor + açma/kapama kutusu:** Desenin rengi yaklaşık 75 saniyede bir tur atarak yavaşça gökkuşağı renklerinden geçer. Üstüne her 20–45 saniyede bir rastgele hareket karışımı girer: farklı renkte bir **dalga** deseni süzülür (yönü her seferinde değişir), bazen desen **nefes alır** (parlaklık yavaşça artıp azalır). Geçişler yumuşaktır. Panelin sağ altındaki **🎨 Desen** kutusu işaretini kaldırırsanız desen, animasyon ve zamanlayıcı tamamen durur, panel eski sade görünümüne döner; seçim `zilMp3Desen` anahtarıyla kaydedilir ve program yeniden açılınca korunur. Zayıf bilgisayarda takılma olursa kutuyu kapatmak yeterlidir; Windows'ta "animasyonları azalt" ayarı açıksa renk hareketleri otomatik durur.
- **Ana sayfadaki MP3 çalar paneline spor tasarım:** Panelin zeminine 60° eğik, küçük boyutlu, portakal–sarı geçişli ve kenarları kabartmalı "MP3" yazıları, hız çizgileri ve çapraz yarış şeritleri (arka planda yumuşak tonda; yazılar net okunsun diye düğme ve etiketlerin arkası koyu) eklendi. Süs tamamen arka plandadır (tıklamayı engellemez); kutular yarı saydam yapıldı, düğme ve yazıların okunurluğu korunur.
- **README:** Tenefüs Müziği bölümü yeni sekmeye göre baştan yazıldı; güncelleme tarihleri 9 Aralık 2026 yapıldı.

**3 Aralık 2026**
- **Tenefüs MP3 tiki düzeltildi:** Düzenle tablosundaki tenefüs "MP3 çal" tiki yalnızca bellekte kalıyor, kaydedilmiyordu; sayfa/program yenilenince kayboluyor ve müzik çalmıyordu. Tik artık atıldığı anda kaydedilir. Zil aç/kapa tikleri de "kaydedilmemiş değişiklik" sayılır ve Düzenle'den çıkarken kaydedilir. Şarkı kuyruğu yalnızca tek klasör değil, çoklu klasör seçiminde de kurulur; şarkı bulunamazsa günlük ne yapılacağını söyler.
- **Tenefüs müziği seçili moda göre çalar:** *Tenefüs* (tenefüs süresi; öğle arası için ayrı süre), *Süreli* (dk/sn), *Adet* (N şarkı; sayaç her tenefüste sıfırlanır), *Süresiz* (öğrenci zili gelene kadar; önceden 15 dk'da kesiliyordu) ve yeni **🧠 Akıllı** (N akıllı kesit art arda; şarkılar MP3 Zil Modu listesinden, "en çok … sn" ayarıyla; tenefüs bitmesine 15 sn kala yeni kesit başlamaz). Öğrenci zili müziği/kesiti keser.
- **↻ Tüm günlere uygula:** Düzenle tablosunda tenefüs MP3 tikinin altındaki düğme, o tenefüsün tikini haftanın tüm günlerine uygular ("her gün 4. tenefüste çal").
- **MP3 Zil Modu — güne göre klasör seçimi:** En üste "Tüm günler / tüm klasörler" tiki (hepsini aç/kapat) ve her günün başlığına o günün klasörlerini aç/kapat tiki eklendi; kısmen seçili durum yarım tikle gösterilir. Bir gün tamamen kapatılırsa o gün genel klasör seçimi kullanılır.
- **MP3 klasörü otomatik yüklenir:** Program açılışta kendi `mp3/` klasörünü tarar; 📂 Klasör Seç ile elle klasör göstermek gerekmez ve yeniden açılışta liste kaybolmaz (elle seçilen klasör dosyaları tarayıcı oturumuna aittir, program kapanınca silinirdi). `mp3/` içine doğrudan konan şarkılar (**Genel**) ve iç içe alt klasörler de bulunur; boşluk, Türkçe harf ve `#` içeren dosya adları çalar; program LAN IP'si ile açılsa da liste yüklenir. Önceki oturumdan kalan, artık var olmayan klasör seçimleri temizlenir. Yeni **🔄 Yeniden tara** düğmesi program açıkken eklenen şarkıları bulur.
- **`mp3/` klasörü pakete eklendi:** GitHub boş klasör kabul etmediği için içinde açıklama dosyası (`mp3/README.txt`) vardır. Şarkılar `mp3/KlasörAdı/` alt klasörlerine konur; README'deki hatalı `zilsesleri/muzik/` yolu düzeltildi. Üst başlık ve Hakkında panelindeki sürüm tarihi **Aralık 2026** yapıldı.

**22 Kasım 2026**
- **Güvenlik sertleştirmesi:** PIN dosyası, ayarlar, günlükler ve kaynak kod artık ağdan okunamaz; tüm `/api/*` uçları yalnızca bu bilgisayardan veya PIN'li oturumdan çalışır; PIN denemesinde IP başına hız sınırı, CORS kaldırıldı, Host/Origin denetimi, komut ve dosya yolu doğrulamaları eklendi; güvenlik duvarı kuralı yerel alt ağla sınırlandı. Ayrıntı: "Güvenlik notu" bölümü. **Güncellerken `kumanda-pin.json` içindeki PIN'i değiştirin.**
- Eksik `svg/1f39b.svg` ve `svg/1f9e0.svg` simgeleri eklendi (404 veriyordu).

**14 Kasım 2026**
- **Akıllı kesit — bellek ve ses akıcılığı:** Analiz artık şarkıyı tamamen belleğe açmak yerine ~20 sn'lik parçalar hâlinde çözüyor ve gerçek bir ses çıkış aygıtı açmıyor (`OfflineAudioContext`). Ölçümde 4 dk'lık şarkıda tepe bellek ~226 MB'tan ~105 MB'a, 10 dk'lıkta ~497 MB'tan ~190 MB'a indi; çalan müzik sırasında oluşan takılma/"tünel gibi titrek ses" riski azaltıldı. En çok ilk 6 dk analiz edilir. Parçalı yol başarısız olursa eski tam çözüm yedek olarak kalır.
- **Boş vakit ön analizi:** Ses çalmıyorken ve zile ≥150 sn varken (ders/öğle arası) kütüphane her 30 sn'de bir şarkı olacak şekilde arka planda analiz edilir; tenefüs zilinde ağır iş yapılmaz. Tenefüs müziği (`mp3Player`) de "ses çalıyor" sayılır; zilden hemen önce/sonra beklenir. Analizi hazır şarkı için beklenmez. Tamamlanınca günlüğe "N şarkının analizi hazır" yazılır.
- **🔄 Farklı kesit seç (Çalma Geçmişi):** Beğenilmeyen kesit yerine aynı şarkıdan farklı bir bölüm seçtirir; seçim önbelleğe yazılır ve sonraki öğrenci zillerinde kullanılır.
- Yeni günlük/ipucu metinleri TR/EN dil dosyalarına ve gömülü sözlüklere eklendi (`verify_i18n.py` temiz). Eski analiz kayıtları geçerli kalır, yeniden analiz gerekmez.

**11 Kasım 2026**
- **Ayarlar → 🎛 Uzaktan Kumanda sekmesi:** RF kumandanın A, B, C, D tuşlarına istenen eylem atanabilir: program seslerinden biri (Zil, Marş, Saygı Duruşu 1/2 dk, Deprem İkaz, Siren — alarm ve siren ana sayfadaki tekrar sayısı kadar çalar), `zilsesleri/` klasöründeki herhangi bir ses, anfi aç/kapat, Dur ya da hiçbir şey. İsterseniz **bilgisayarınızdan herhangi bir MP3** seçilir; dosya `zilsesleri/kumanda_A.mp3` (B/C/D için de aynı) olarak kopyalanır, böylece program yeniden açılınca da çalışır. Varsayılanlar eski davranışla aynıdır: A = İstiklâl Marşı, B = Zil, C = Anfi aç/kapat, D = Dur. Ayar `zilKumandaAtama` anahtarıyla saklanır ve `zil-ayarlar.json`a yedeklenir. Bilgisayardan dosya seçmek için program bilgisayarın kendisinde (localhost) açılmalıdır.

**8 Kasım 2026**
- **Ana sayfadan seçilen plan, Plan B/C tarih listelerine yansır:** Ana sayfada (gün sekmesi, plan düğmeleri ya da önizlenen tarih) bir tarih için B veya C seçildiğinde tarih, Ayarlar → Zil Planlama → Plan B / Plan C → **Tek Seferlik Tarihler** listesine eklenir; diğer listede varsa oradan çıkar. A seçilirse tarih iki listeden de çıkar ve haftalık B/C tiklerini ezmek için tarihe özel A kaydı tutulur. Listeden eklenen/silinen tarih de aynı tarihe daha önce elle verilmiş bir seçim tarafından gölgelenmez.
- **Plan B/C saatleri artık anında geçerli:** Plan B veya C'deki bir alanı değiştirip "Uygula & Kaydet"e basmadan takvime tarih eklerseniz, ana sayfadaki önizleme "Plan B" rozetini gösteriyor ama saatler eski kayıtlı ayardan geliyordu. Plan A, B ve C'deki tüm alanlar artık değiştirildiği anda otomatik kaydedilir, tüm programlara ve önizlemeye yansır. "Uygula & Kaydet" düğmeleri duruyor ama zorunlu değil. (Yarım girilmiş bir saat uygulanmaz.)
- **Tenefüs ve öğle arası süreleri açılır liste (5 dk aralıklı):** Plan A (tenefüs 5–30, öğle arası 15–90), Plan B (her tenefüs ayrı ayrı, öğle arası) ve Plan C (her grubun arası; tenefüste 5–30, öğlede 15–120). 5'in katı olmayan eski değerler silinmez, listede `●` işaretiyle görünür.
- **Plan seçimi önizlenen tarihe uygulanır:** Ana sayfada ileri bir tarih önizlenirken A/B/C seçilirse, seçim eskiden o günün *en yakın* gelişine yazılıyordu; bu yüzden ileri tarihe verilen plan zamanla kayboluyordu. Artık önizlenen tarihe yazılır. Plan kartlarındaki "Aktif plan" satırı hangi tarih için geçerli olduğunu da gösterir.
- **Gün sekmelerinde tarih:** Pzt–Paz sekmelerinin altında, sekmenin temsil ettiği tarih (günün en yakın gelişi) yazar; üzerine gelince tam tarih ve plan görünür.
- **Plan B'de ders sayısı / öğle dersi değişince tenefüs kutuları anında yenilenir** (girilen değerler korunur); öğle arasına denk gelen tenefüsün eski değeri kayıtta sıfırlanmaz.
- **Plan C:** Son grubun sonuna yeni grup eklenince eski son grubun arası ekranda 10 dk görünüp kayıtta 0 kalıyordu; düzeltildi. Toplam süre özeti artık program ile tutarlı ve her değişiklikte güncellenir.
- **Bozuk/eski kayıtlara dayanıklılık:** Plan B/C takvim veya ayar kaydı bozuk ya da eski biçimdeyse program artık açılışta çökmüyor; değerler doğrulanarak yüklenir. (Eskiden bozuk bir Plan B takvim kaydı tüm sayfanın açılmasını engelleyebilirdi.)
- **Plan A "Uygula" ve eski kayıtlar:** Eski kayıtlardan kalan günlük özel tenefüs dizisi (`tenSureArr`) yeni tenefüs/öğle süresini yok sayabiliyordu; "Uygula" artık bunu temizler.
- **"Uygula & Kaydet" uyarısı:** Kaydedilen plan o gün için geçerli değilse (ör. Plan A seçiliyken Plan B kaydedildi) bunu açıkça belirten bir mesaj çıkar.
- Plan A/B/C için tam gün zil simülasyonu, ana sayfa görünümleri ve bozuk kayıtlarla açılış otomatik testlerle denendi.

**7 Kasım 2026**
- **Plan seçimi artık tek seferlik (A/B/C):** Gün sekmesinden (Pzt–Paz), plan kartından ya da radyo düğmesinden yapılan A/B/C seçimi eskiden o günün **her haftasına** uygulanıyordu (örn. ileri bir Perşembe'ye Plan B vermek tüm Perşembeleri B yapıyordu). Artık yalnızca o günün **bir sonraki gelişi** (bugünse bugün) için geçerli olur. Her hafta tekrar için Plan B/C sekmesindeki **"Her Hafta Plan B/C Günleri"** tikleri kullanılır. Öncelik: tarihe özel seçim > Plan C tarih listesi > Plan B tarih listesi > haftalık tik.
- **Gün sekmeleri artık ilerideki tarihi gösterir:** Bugünden sonra gelen bir günün sekmesi, o günün bir sonraki tarihinin planını (tarih listeleri dahil) gösterir.
- **Eski haftalık atamalar bir kez temizlendi:** Önceki sürümde sekmeden yapılan seçimler istemeden haftalık kayıt oluşturuyordu; ilk açılışta haftalık tiklerle uyuşmayanlar sıfırlanır ve Etkinlik kaydına yazılır.
- **Tarih ekleme/silme haftalık planlara dokunmaz:** Plan B/C tarih listesine ekleme, silme ve geçmişi temizleme artık başka günlerin haftalık atamalarını sıfırlamaz.
- **Plan kartlarında yanlışlıkla plan değişmez:** Karttaki boş alana tıklamak eskiden o günün planını değiştiriyordu; artık yalnızca kart başlığı/radyo seçer.
- **Ayar kaybı giderildi:** Ayar değiştirdikten hemen sonra (0,5 sn içinde) sayfa yenilenirse sunucudaki eski değer geri yükleniyordu; artık sayfa kapanırken bekleyen değişiklikler sunucuya yazılır.
- **Ayar yedeği düzeltmeleri (`zil-ayarlar.json`):** Günlük yedek (`yedek/`) artık gerçekten günde **bir** kez, günün ilk kaydında alınır (eskiden her kayıtta üzerine yazıldığı için hatalı bir değişiklikten dönülemiyordu). Ayar dosyası bozulursa (ör. elektrik kesintisi) program bozuk dosyayı `zil-ayarlar.json.bozuk-...` adıyla kenara alır ve en yeni günlük yedekten geri yükler; eskiden bir sonraki kayıt tüm ayarları tek anahtarla ezebilirdi. Açılışta sunucudan geri yüklenen ayarlar artık sunucuya geri yazılmaz.
- **Gece yenilemesi kaldırıldı:** 5 Kasım'da eklenen "her gece 03:30'da sayfayı yenile" önlemi kaldırıldı; bilgisayar geceleri kapalı olduğu ve program her sabah sıfırdan açıldığı için gereksizdi. Günlük durum (bugünün planı, zil kilitleri, otomatik kapatma bayrağı) açılışta zaten sıfırlanıyor.
- Zil motoru, tüm günler için saniye saniye sahte saatle denendi: tekrar çalan, geç çalan ya da eksik kalan zil yok.

**6 Kasım 2026**
- **Sabah toplanma anonsu yalnızca güneşli ve açık havada çalar:** Ayarlar → 🕌 Ezan / Hava'daki seçenek artık **"Sabah toplanma anonsu yalnızca güneşli ve açık havada çalsın"** (varsayılan işaretli). Yalnızca hava durumu kodu *açık* veya *çoğunlukla açık* ve yağış yoksa anons çalar; parçalı bulutlu, bulutlu, sisli, yağışlı veya karlı havada atlanır (alt seçenek: yalnız anons / zil+anons). İnternet yoksa ya da veri 40 dakikadan eskiyse eskisi gibi normal çalar. Pazartesi İstiklâl Marşı anonsu da aynı kurala bağlıdır. Aşağıdaki "yağışlı" ifadeleri bu değişiklikten önceki davranışı anlatır.

**5 Kasım 2026**
- **Arayüz donması / yavaşlama düzeltmeleri:** Gizli "Düzenle" tablosu (yaklaşık 7.500 seçenek) her dakika yeniden çiziliyordu; artık yalnızca "Düzenle" açıkken çizilir (sayfa ~11.000 yerine ~2.700 öğeye indi). Kumanda sorgusu (`/api/remote-poll`) ve heartbeat önceki istek bitmeden yenisini göndermez, zaman aşımı eklendi. Sunucu asılı bağlantıları 60 sn sonra kapatır.
- **Zil düğmesi sağlamlaştırıldı:** Takılı/ölü bir ses nesnesi yüzünden düğme "çalışmıyormuş" gibi davranabiliyordu; artık ölü ses algılanıp temizlenir, ses çıkış cihazı yanıt vermezse 3 sn sonra varsayılana dönülür, ses 6 sn içinde yüklenmezse bir kez yeniden denenir.
- **Tüm loglar `log/` klasöründe:** Klasör yoksa otomatik oluşturulur. `log/zil-sunucu.log` sunucu çıktısını, yeni `log/zil-etkinlik.log` tarayıcıdaki Etkinlik kayıtlarını ve JavaScript hatalarını tutar (her biri 1 MB × 3 eski dosya).
- **Tenefüs anonsu:** Yeni `anons_tenefus.mp3` pakete eklendi ve "Zil Sonrası Anons → Tenefüs Zili" için varsayılan yapıldı. "Anons yok" seçilirse tercih korunur.

**2 Kasım 2026**
- **Anfi sekmesi "🔌 Arduino" oldu ve Ayarlar'ın ilk sekmesi:** Ayarlar sayfasındaki eski "🔉 Anfi" sekmesi artık **"🔌 Arduino"** adını taşıyor ve sekme sırasının en başında. Sol menüden **Ayarlar**'a her tıklandığında ilk olarak Arduino sekmesi açılır (eskiden en son bakılan ayar sekmesi hatırlanırdı). Sekmenin içeriği (seri port, anfi aç/kapat, zil öncesi/sonrası gecikme, otomatik kapatma bilgisi) aynıdır. Sol menüdeki 🔉 **Anfi Açık/Kapalı** butonu da olduğu gibi çalışır.
- Türkçe/İngilizce dil dosyaları (`locales/`) ve gömülü yedek sözlükler yeni sekme adıyla güncellendi; README'deki "Anfi sekmesi" ifadeleri "Arduino sekmesi" olarak düzeltildi. Üst başlıktaki ve Hakkında panelindeki sürüm tarihi **Kasım 2026** yapıldı.

**1 Kasım 2026**
- **Yağışlı hava seçeneği varsayılan olarak açık:** Ayarlar → 🕌 Ezan / Hava'daki **"Yağışlı havada sabah toplanma anonsu çalmasın"** kutusu artık ilk kurulumda işaretli gelir ("Yağışta" varsayılanı: *Yalnızca anons atlansın, zil çalar*). Kutuyu kendiniz kapatırsanız tercihiniz saklanır. Daha önce siz değiştirmemişken konum bulunurken kendiliğinden kaydedilmiş "kapalı" değeri de açığa çevrilir.
- **Ezan / Hava sekmesi iki sütun:** Ayarlar → 🕌 Ezan / Hava sekmesinde **Ezan Vakitleri** kartı solda, **Hava Durumu** kartı sağda yan yana durur (geniş ekranlarda). Dar ekranlarda (yaklaşık 1180 piksel ve altı) kartlar eskisi gibi alt alta dizilir; Ezan kartının üst satırı ve manuel vakit kutuları da yer daraldıkça kendiliğinden alt satıra sarar.
- **İstiklâl Marşı / Tören anonsu tek anons:** Eskiden ayrı olan "Tören Anonsu" ile "Pazartesi marş anonsu" birleştirildi. Ayarlar → **🔊 Zil Ses Dosyaları** → *Zil Sonrası Anons Ayarları* → **"🎖 İstiklâl Marşı / Tören Anonsu"** kutusundaki tek anons iki yerde kullanılır: (1) **Pazartesi sabahı** toplanma zilinden sonra normal toplanma anonsu yerine çalar; (2) **Cuma tören zili ezan vaktine denk gelirse** (aşağıdaki seçeneğe göre) çalar. Varsayılan dosya `zilsesleri/anons_mars.mp3` (pakette hazır gelir). "Anons yok" seçilirse ya da dosya klasörde yoksa Pazartesi normal toplanma anonsu çalar (günlüğe uyarı düşer, sessiz kalmaz). Eski sürümdeki seçimler otomatik devralınır.
- **Cuma Tören Modu — ezan seçenekleri:** "Tören zili ezan vaktine denk gelirse" artık dört seçenek sunar: **Sadece zil**, **Sadece anons** (zil çalmaz), **Zil + anons** (önce zil, ardından İstiklâl Marşı / Tören anonsu) ve **Sessizlik**. Bu seçim, tören zili için Ezan sekmesindeki genel çakışma modunun yerine geçer. Anons seçilmemişse zil çalar. **Varsayılan seçim "Sadece zil"dir.** Eski sürümdeki "Zil yerine tören anonsu" ve "Ezan sekmesindeki mod geçerli olsun" kayıtları da **Sadece zil**'e döner; bilinçli yapılmış diğer seçimler (Sadece anons, Zil + anons, Sessizlik) aynen korunur.
- **Yağışlı sabah:** Ayarlar → 🕌 Ezan / Hava'daki **"Yağışlı havada sabah toplanma anonsu çalmasın"** seçeneği açıksa, yağışlı sabahta (hangi gün olursa olsun, Pazartesi marş anonsu dahil) anons çalmaz. "Yağışta" seçeneği **"Yalnızca anons atlansın (zil çalar)"** ise toplanma zili yine çalar; **"Zil ve anons atlansın"** ise ikisi de atlanır.

**31 Ekim 2026**
- **Tören zili ezan vaktine denk gelirse (seçenekli):** Zil Planlama → Cuma Tören sekmesine **"Tören zili ezan vaktine denk gelirse"** seçeneği eklendi: **Zil yerine tören anonsu çalsın** (varsayılan; zil çalmaz, yalnızca anons okunur), **Zil çalsın (anons yok)** ya da **Ezan sekmesindeki çakışma modu geçerli olsun**. Anons, Ses sekmesindeki yeni **🎖 Tören Anonsu** kutusundan seçilir (dosyayı `zilsesleri/` klasörüne koyun); anons seçilmemişse zil çalar. Ezana denk gelmeyen tören zili eskisi gibi çalar.
- **Ezan ve hava durumu tek sekmede:** Ayarlar'daki sekme **🕌 Ezan / Hava** oldu. Seçili il/ilçeye göre hem ezan vakitleri hem hava durumu gelir; il/ilçe değişince hava konumu da otomatik yenilenir (isteğe bağlı elle enlem/boylam girilebilir). Hava durumu internetten (Open-Meteo, ücretsiz, anahtarsız) 10 dakikada bir alınır.
- **Ana sayfa başlığında hava durumu:** Saatin soluna sıcaklık, durum ve ilçe adı eklendi (veri yoksa kutu gizlenir).
- **Yağışlı havada toplanma anonsu çalmaz (seçenekli, varsayılan kapalı):** Yağmur, çisenti, sağanak, kar veya fırtınada toplanma anonsu atlanır; **Yağışta** seçeneğiyle yalnızca anonsun mu, zil ve anonsun mu atlanacağı seçilir. İnternet yoksa ya da veri 40 dakikadan eskiyse toplanma her zamanki gibi çalar.

**29 Ekim 2026**
- **Ana sayfada tarih çubuğu:** Zil saatleri tablosunun üstüne ‹ gün geri · 📅 takvim · gün ileri › ve **Bugün** düğmesi eklendi. Seçilen tarihin programı salt okunur önizlenir: o güne ait Plan B/C, sessiz gün, yarım gün ve (kapalıysa) hafta sonu zili durumu rozet ve kartla gösterilir. Önizleme gerçek zil motoruna dokunmaz. Takvim açılır penceresi sessiz/yarım gün ve Plan B/C günlerini renkle işaretler.
- **Kompakt satırlar:** Şu anki (ilerleme çubuklu) satır aynı kalır; diğer satırların yazısı küçültüldü ve yükseklikleri kısaltıldı, böylece ekrana daha çok satır sığar.
- **Plan B / Plan C tarih listesi:** **Tüm haftayı ekle** seçeneği eklendi (Pzt–Cum; hafta sonu zili açıksa Cmt/Paz dahil; geçmiş günler eklenmez). Günler listeye tek tek girer ve ayrı ayrı silinebilir.
- Yeni arayüz metinleri Türkçe/İngilizce dil dosyalarına eklendi.

**8 Ekim 2026**
- **Ayar yedeği genişletildi:** Tüm `zil*` ayarları (planlar, takvimler, sessiz mod, ezan, anfi, MP3 matrisi) sunucuda `zil-ayarlar.json` dosyasına da yazılır; günlük kopya `yedek/` klasörüne alınır (14 gün). Açılışta sunucuda eksik olan anahtarlar tamamlanır. Hacimli `zilCalmaGecmisi` ve `zilMp3ZilQueue` hariçtir. (7 Ekim'deki "yalnızca 4 ayar" notunun yerini alır.)
- **Chrome bekçisi (`zunucu/watchdog.py`):** Sayfa ~5 sn'de bir `/api/heartbeat` çağırır; 90 sn kesilirse kiosk Chrome yeniden açılır (saatte en fazla 5). `/api/exit` ve `/api/shutdown` bekçiyi kapatır; `ZIL_WATCHDOG=0` ile devre dışı bırakılır.
- **Zamanlayıcı:** `zil-baslat.bat`, Chrome'un arka planda/örtülüyken zamanlayıcıları yavaşlatmasını engelleyen bayraklarla açar.
- **Arduino (`Arduino/anfi.ino`):** Bilgisayar komutuyla açılan anfi için 2 dakikalık güvenlik zaman aşımı; bilgisayar sessizken RF CH3 ile yerel anfi aç/kapat; açılışta rölenin kısa süre tetiklenmesi engellendi. Firmware artık pakette `Arduino/` klasöründedir; kartı yeniden yüklemek gerekir.
- **Anfi uyarısı:** Arduino bağlı değilken "Anfi Aç" artık sahte "açık" göstermez; aktivite günlüğüne uyarı düşer.
- **Anons:** `anons_tenefus.mp3` pakete eklendi ve "Tenefüs Zili" anonsu için varsayılan yapıldı; "Anons yok" seçilip kaydedilirse tenefüste anons çalmaz (tercih korunur).
- **Anneler Günü:** Tarih seçicideki hızlı buton Mayıs'ın 2. Pazarına gider; 5 Mayıs'ta yanlışlıkla tema görünmez.
- **Sunucu günlüğü:** Çıktı `log/zil-sunucu.log` dosyasına da yazılır (1 MB × 3 dosya).
- **Sistem kapatma:** `/api/shutdown` komutu başarısız olursa sunucu artık kapatılmaz (Windows dışı için yedek dal eklendi).
- **i18n:** `verify_i18n.py` gömülü yedek sözlüklerin dil dosyalarıyla aynı olduğunu da denetler; `python3 verify_i18n.py --yaz` yeniden üretir.

**7 Ekim 2026**
- **Kaçırılan zillerin geç çalınması sınırlandı:** Bilgisayar uykudan dönerse veya program uzun süre donarsa, geçmişe dönük zil tarama penceresi 30 dakikadan **3 dakikaya** indirildi (`MAX_CATCHUP_MINS`). Bundan eski zil artık geç çalınmaz; kilitlenir ve ekranda "zil kaçırıldı" uyarısı + günlük kaydı düşer. Birden fazla zil birikmişse yalnızca en son olanı çalar, öncekiler uyarıyla atlanır (art arda üst üste binmez).
- **Chrome kapatma düzeltildi:** Kiosk Chrome profili `chrome-profil/` klasörüne taşındığından, `zil-baslat.bat` ve `/api/exit` içindeki `wmic ... ZilSistemi` eşleşmesi Chrome'u artık bulamıyordu (yeniden başlatmada eski pencere kapanmıyor, çıkışta Chrome açık kalıyordu). Eşleşme artık Chrome'un `--user-data-dir` yoluna göre PowerShell ile yapılıyor; `wmic` (yeni Windows 11 sürümlerinde yok) kullanılmıyor.
- **Python sürüm kontrolü:** `zil-baslat.bat` artık Python 3.10+ olup olmadığını denetler ve açık bir hata gösterir; `sunucu.py` de eski Python'da anlaşılmaz bir hata yerine açık mesaj verip pencereyi açık tutar.
- **Zamanlayıcı hataları artık görünür:** Zil güvenlik katmanlarındaki (Katman 1/2/3) ve ana döngüdeki sessiz `catch` blokları hatayı konsola ve etkinlik günlüğüne yazar. Katman 3 (geri sayım doğrulama), eski bir mantık kopyası yerine `nextBellEvent` kullanacak şekilde sadeleştirildi.
- **Ezan verisi (hata düzeltmesi):** Sunucu yanıtı `times`/`source` alanlarıyla dönüyordu ama arayüz `vakitler`/`kaynak` bekliyordu; bu yüzden sunucu üzerinden ezan vakti alma başarısız sayılıyordu. Arayüz artık iki adı da kabul eder. Sayfadan çekilen saatler için makul aralık doğrulaması eklendi.
- **Anons ayarı (hata düzeltmesi):** Arayüzdeki varsayılan anons anahtarları eski adlarda (`ogretmen`…) kalmıştı; sunucudan yükleme tamamlanana kadar anonslar çalmıyordu. Anahtarlar `teacher/student/assembly/lastBell/break` olarak eşitlendi.
- **Dayanıklılık:** Zil sesi/anons ayarı ve kara liste yazmaları atomik ve kilitli yapıldı; ses yükleme geçici dosyaya yazıp yerine koyar; istek gövdesi boyutu okunmadan sınırlandı; `restore-from-temp` artık tam ad eşleşmesini öncelikler ve `.origin` dosyalarını aday saymaz; güvenlik duvarı kuralı her açılışta birikmek yerine yenilenir; NTP uyarı eşiği 30 sn → 10 sn ve NTP kesirli saniyeyi kullanır.
- **Dil:** Günlük/onay iletilerindeki sabit Türkçe metinler (ezan çakışma mesajı, kumanda durdur, sıfırlama onayları, ses izni vb.) dil dosyalarına taşındı; gömülü yedek sözlükler dil dosyalarıyla yeniden eşitlendi. Dini bayram tablosu 2026–2030'u kapsar; yıl tablodan çıkarsa program uyarı verir.
- **Doküman düzeltmesi:** Sunucu tarafı yedek, planlama (Plan A/B/C seçimi) dahil 4 ayarı değil, yalnızca haftalık program (satır tikleri, hafta sonu tikleri, elle düzenlemeler) ve okul bilgisini yedekler; diğer ayarlar tarayıcı profilinde (`chrome-profil/`) tutulur.

**6 Ekim 2026**
- **Zil motoru ve plan sistemi baştan düzenlendi (denetim):** Günün tüm zilleri tek bir olay listesinden (`listBellEvents`) üretilir; çalma, kilitleme, "Sonraki Zil" ve tablo aynı kuralı kullanır. Plan seçimi tek bir çözümleyiciden (`_planOfDay`) gelir: bugün için öncelik **elle seçim › Plan C tarih listesi › Plan B tarih listesi › günün kayıtlı planı**. Plan B/C haftalık takvimleri çakışırsa C önceliklidir; tik kalkınca diğer takvime ya da Plan A'ya dönülür.
- **Zilin çalıp çalmamasını etkileyen düzeltmeler:**
  - Duraklatma / sessiz mod artık 1. ders öğretmen zilini bütün gün kilitlemez; kilit zil olayı bazlıdır ve yalnızca zamanı gelmiş zili tutar.
  - Saat veya ayar değişince geçmiş zillerin art arda çalması önlendi. Çalma penceresi içindeki zil serbest kalır; öğretmen zili penceresi 3 dk ile sınırlıdır (7 Ekim 2026'da 30 dk'dan düşürüldü).
  - Açılışta Plan B/C gününün Plan A saatleriyle çalması düzeltildi; program, plan/takvim/tören ayarları yüklendikten sonra tek seferde kurulur.
  - Plan B/C tarih listeleri artık gerçekten etkilidir; takvim kontrolü Plan C'yi de tanır.
  - Ders satırındaki **"Öğretmen girişi"** tiki artık o zili gerçekten yönetir.
  - Günün son dersinde çift zil çalmaz: tek bir "son zil" çalar ve tik, son dersin "Ders Bitti" tikidir.
  - Deprem alarmı çalarken planlı zil çalmaz (atlanır, günlüğe yazılır, uyarı gösterilir).
  - Plan B "öğretmen erken" ayarı artık günün planına göre okunur.
- **Ayar ve durum çelişkileri giderildi:**
  - Plan A "Uygula" her günü kendi planıyla kurar, başka günün planını ezmez; `saveAll` günün planını kalıcı yazmaz.
  - Plan C satır tikleri `c_` önekiyle tutulur, Plan A/B ile karışmaz.
  - Ders sayısının zorla 10'a yükseltilmesi yalnızca eski sürüm kayıtlarında bir kez yapılır.
  - **Elle düzenlenen saatler kaydedilir ve yeniden açılışta korunur;** ders ayarları değişirse düzenleme düşer.
  - Cuma tören kuralı tek yerden (`_ceremonyCut`) uygulanır; satır tiklerine dokunulmaz, mod kapanınca tikler aynen kalır.
- **Anfi ve ses:**
  - **Anfi Öncesi Gecikme** artık uygulanır (varsayılan 3 sn, 0 geçerli bir değerdir). Anfi kapalıyken zil sesi bu süre kadar gecikir.
  - MP3 zile iptal kancası eklendi; elle çalma (`manualPlay`) sonrası anfi her zaman kapanır.
  - Öğrenci ve öğretmen zilinde tenefüs playlist'i durur.
  - Ezan çakışmasında "Zil çalınamadı" bildirimi yalnızca zilin gerçekten çalmayacağı modlarda gösterilir; tablo uyarısı moda göre değişir; çakışan tenefüste playlist başlamaz.
- **Küçük düzeltmeler:** sanal (test) saatte bilgisayar kapanmaz; ses yüklü mü kontrolü gerçek ses anahtarına bakar ve "ses bekleniyor" günlüğü tek satır yazılır; `|| 10` / `|| 30` kalıplarının sıfırı yutması giderildi; öğretmen-erken birim göçü düzeltildi; "Sabah Toplanma" dil dosyalarına alındı.
- **Kod yapısı:** 14 kullanılmayan fonksiyon (109 satır) ve 3 kullanılmayan değişken silindi; script başına KOD HARİTASI eklendi; dosyadaki 360 fonksiyonun tamamının üstünde amaç yorumu vardır.
- **Bilinçli kararlar:** Cuma tören sonrası gün sonu anonsu çalmaz (Cuma haftanın son okul günüdür). **Plan C'de Cuma tören modu yalnızca zilleri susturur, ders süresini kısaltmaz;** kısaltma Plan A ve B'de çalışmaya devam eder. Eski kayıtlardaki `bellOgrT` / `bellD1` tikleri artık okunmaz; kullanıcı tikleri `bellOgretmen` üzerindedir.

**7 Eylül 2026**
- **README: Telefon/Mobil Kumanda özelliği tam olarak belgelendi:** Önceden SSS bölümünde tek cümleyle geçen `/kumanda` sayfası artık ayrı, ayrıntılı bir bölümde anlatılıyor — adresin/PIN'in nereden bulunacağı, adım adım kullanım, güvenlik notu (önceki sürümde şifresiz erişim, sonradan eklenen PIN katmanı) ve sık karşılaşılan sorunlar dahil.

**1 Eylül 2026 (5)**
- **Otomatik Kapatma: güne göre ayrı saat + toplu saat modu:** Kapat/Kanal sekmesindeki Otomatik Kapatma artık iki modlu: **🔁 Toplu Saat** (eskisi gibi tek saat, tüm günlere uygulanır) ve **📅 Güne Göre** (Pazartesi'den Pazar'a her günün kendi aktif/pasif tiki ve kendi saat/dakika seçimi vardır — örn. hafta içi 17:00, hafta sonu kapatma kapalı). Kaydedilmiş eski tek-saat ayarınız otomatik olarak hafta içi günlere aktarılıp Güne Göre tablosuna da hazırlanır; Toplu Saat modunda kaldığınız sürece davranış değişmez.
- **Ayar Yedekleme/Geri Yükleme kartı Okul/Dil sekmesine taşındı:** "📤 Tüm Ayarları Dışa Aktar" / "📥 Yedekten Geri Yükle" butonları artık Kapat/Kanal sekmesi yerine 🏫 Okul/Dil sekmesinin altında, dil seçiminin hemen altında yer alıyor.

**1 Eylül 2026 (4)**
- **"10. Ders Ders Bitti" gibi tekrarlı yazı düzeltildi:** Sağ üst köşedeki "Sonraki Zil" kutusu ve aktivite kaydı, ders bitiş zilini etiketlerken dersin adına ("10. Ders" — bu isim zaten "Ders" kelimesini içeriyor) ayrıca "Ders Bitti" ekliyordu; sonuç "10. Ders Ders Bitti" gibi kafa karıştırıcı bir tekrar oluyordu. Saatin/zilin kendisinde bir hata yoktu — 17:25, 10. dersin gerçekten bittiği saattir — sorun sadece metindeydi. Artık "10. Ders **Bitti**" şeklinde, tekrarsız gösteriliyor.

**1 Eylül 2026 (3)**
- **Sessiz Mod listesindeki yazılar büyütüldü:** tarih etiketleri ve alt bilgi (gün/hafta/ay · tarih) satırları okunamayacak kadar küçüktü (0.5rem); okunaklı boyutlara çıkarıldı.
- **Resmi (millî) bayramların artık arifesi yok — bir gün önceki gün normal okul günü, zil çalar:** "Cumhuriyet Bayramı Arifesi" otomatik ekleme listesinden tamamen kaldırıldı. Arife/yarım gün kavramı Türkiye'de yalnızca dini bayramlara (Ramazan/Kurban) özgüdür; millî bayramların böyle bir arifesi yoktur.
- **Ramazan/Kurban Bayramı arifesi artık gerçek bir "yarım gün":** önceden arife günü tamamen sessize alınıyordu (sabah dahil hiç zil çalmıyordu). Artık arife günü sabahtan öğlene (12:00) kadar okul normal işler, ziller normal çalar; öğleden sonra otomatik ziller susar. Bunun için sessiz mod listesine yeni bir kayıt türü eklendi ("Yarım Gün — Öğleden Sonra"), sadece saat 12:00'den sonra aktif olur. **Not:** Daha önce "🎉 Resmi Tatilleri Ekle" butonuna basılmış ve tarihler zaten kaydedilmişse, eski (tam gün sessiz) arife kayıtları otomatik güncellenmez — Sessiz Mod listesinden "🗑 Tümünü Sil" ile temizleyip butona tekrar basmanız, doğru (yarım gün) kayıtların yeniden oluşmasını sağlar.

**1 Eylül 2026 (2)**
- **Bazı simgelerin sürekli yanıp sönmesi (asıl sebep) giderildi:** Önceki düzeltme (aşağıdaki "1 Eylül 2026" kaydı) yalnızca DOM'a yazma anındaki gecikmeyi kapatmıştı; asıl sebep ayrıca üç eksik/uyumsuz SVG dosyasıydı. (1) `svg/` klasöründe **📤 (dışa aktar) ve 📥 (geri yükle)** simgelerinin dosyaları hiç yoktu — Kapat/Kanal panelindeki "Tüm Ayarları Dışa Aktar" ve "Yedekten Geri Yükle" butonları bundan etkileniyordu. (2) **🩺 (Sistem Sağlık Kontrolü)** simgesinin dosyası da eksikti — Manifest panelindeki başlık simgesi bu yüzden sürekli yanıp sönüyordu. (3) **⚠️ ve ℹ️** simgeleri için twemoji kütüphanesi kod adını "-fe0f" sonekiyle üretiyordu, ama diskteki dosyalar sonek olmadan adlandırılmış — bu iki simge de aynı sorunu yaşıyordu (uygulama genelinde birçok yerde kullanılıyorlar). Her üç durumda da eksik/uyumsuz dosya → tarayıcı 404 hatası → simge ham emoji karakterine geri dönüyor → arka plandaki gözlemci bunu fark edip yeniden SVG'ye çevirmeyi deniyor → aynı 404 → tekrar ham karaktere dönme... Bu döngü sonsuza kadar tekrarlanarak sürekli "yanıp sönme" görüntüsü veriyordu. Eksik üç SVG dosyası twemoji'nin kaynak deposundan eklendi, "-fe0f" sonek uyuşmazlığı koddan düzeltildi; ayrıca ileride benzer bir dosya eksikliği olursa aynı sonsuz döngü bir daha oluşmasın diye, başarısız olan bir simge bir daha hiç yeniden denenmeyecek şekilde bir güvenlik önlemi eklendi.
- **Üst başlık ve Hakkında panelindeki tarih artık gerçekten sabit kalıyor:** Bu iki alandaki (`topbarDate`, `infoDate`) sürüm tarihi metni, saniyede bir çalışan saat/tarih güncelleme fonksiyonu tarafından her seferinde bilgisayarın **gerçek/simüle güncel tarihiyle** eziliyordu — bu yüzden elle "Eylül 2026" yazılsa bile ekranda hep sistemin o anki ayı görünüyor, "tarih hiç değişmemiş" gibi algılanıyordu. Artık bu iki alan canlı saatten bağımsız; yalnızca HTML içindeki sabit metin değiştirilerek güncellenir.

**1 Eylül 2026**
- **Manifest ve Ezan panellerinde simge yanıp sönmesi giderildi:** Bu iki panel, içeriğini oluştururken ham emoji karakterlerini doğrudan sayfaya yazıyordu; SVG simgeye dönüşüm ise arka planda 200ms gecikmeli bir gözlemci ile yapılıyordu. Bu yüzden panel her yenilendiğinde (sekmeye tıklandığında, "🔄 Yenile" butonuna basıldığında veya ezan vakitleri 30 dakikada bir otomatik güncellendiğinde) ham emoji bir an görünüp ardından SVG'ye dönüşüyor, bu da "yanıp sönme" etkisi yaratıyordu. Diğer sık güncellenen alanlarda (VU metre, durum satırı vb.) daha önce çözülmüş olan bu sorun artık Manifest ve Ezan panellerine de uygulandı — simgeler artık sayfaya yazılır yazılmaz, aynı anda SVG olarak görünüyor.

**15 Ağustos 2026 (3)**
- **Zil Planlama sayfası: Plan A / B / C artık sekmeli:** Önceden üç plan da aynı sayfada üst üste (Plan A, ardından Plan B ayarları+takvimi, ardından Plan C ayarları+takvimi) sıralı duruyordu ve sayfaya yeni giren biri üç ayrı planın var olduğunu hemen fark edemiyordu. Artık panelin üstünde **Ⓐ Plan A / Ⓑ Plan B / Ⓒ Plan C** sekmeleri var; bir sekmeye tıklayınca yalnızca o planın ayarları (ve varsa takvimi) gösteriliyor. Panel her açıldığında, o an gerçekten aktif olan plana ait sekme otomatik seçili geliyor. Planı seçme/uygulama mantığında (kart üzerindeki radyo düğmesi, "Uygula & Kaydet" butonları) herhangi bir değişiklik yok — yalnızca görünüm daha anlaşılır hâle getirildi.

**15 Ağustos 2026 (2)**
- **Ezan toleransı: tek "± dk" yerine ayrı "Önce / Sonra" dakika:** Ezan Vakitleri sekmesindeki tek tolerans kutusu kaldırıldı; artık ezandan **önceki** ve ezandan **sonraki** süre ayrı ayrı dakika olarak girilebiliyor. Varsayılan değer eskiden 5 dk idi (çok uzun bulunuyordu), artık her ikisi de **2 dk**.
- **Manuel vakit düzeltmesi artık kalıcı:** Ezan Vakitleri sekmesinde bir namaz vaktini elle değiştirdiğinizde, sistem artık bir sonraki otomatik vakit çekiminde bu değeri **eski hâline geri döndürmüyor**. Düzeltme o gün için sabit kalıyor (✎ ile işaretleniyor), yalnızca dokunmadığınız diğer vakitler otomatik güncelleniyor. **↺ Bugünü Sıfırla** ile istenirse tekrar tam otomatiğe dönülebiliyor.
- **Zil tablosundaki ezan çakışma uyarısı artık zil bazında:** Önceki sürümde bir satırdaki birden fazla zilden (örn. Tenefüs Çıkış + Öğrenci Zili) yalnızca ilk çakışan tespit ediliyor, diğerleri için ayrı bir uyarı üretilmiyordu. Artık her zil kendi saatiyle bağımsız kontrol ediliyor; aynı satırda birden fazla zil çakışıyorsa hepsi ayrı ayrı kırmızı uyarıyla gösteriliyor (öğrenci zili dahil).

**15 Ağustos 2026**
- **Dil seçimi hatası düzeltildi (Raspberry Pi / İngilizce işletim sistemi):** Program artık ilk açılışta **her zaman Türkçe** ile başlıyor. Önceden, kullanıcı hiç dil seçmemişse program bilgisayarın/tarayıcının işletim sistemi diline (`navigator.language`) bakıyordu; işletim sistemi İngilizce olan cihazlarda (örn. bazı Raspberry Pi kurulumları) bu yüzden program Türkçe'yi hiç göstermeden doğrudan İngilizce açılıyordu. Bu davranış tamamen kaldırıldı. Kullanıcının **elle seçtiği dil** hâlâ olduğu gibi hatırlanıyor — bilgisayar/program kapanıp yeniden açılsa bile son seçilen dilden devam ediyor; bu yalnızca "hiç seçim yapılmadıysa" durumundaki hatalı işletim-sistemi-diline-bakma davranışı düzeltildi.
- **Zil tablosunda ezan çakışma uyarısı eklendi:** Ana ekrandaki Zil Programı tablosunda, Ezan modu aktifken bir satırdaki zil saati bir ezan vaktiyle (± tolerans) çakışıyorsa, artık o satırın **Açıklama** sütununda kırmızı renkli bir uyarı gösteriliyor (örn. *"Öğle Ezanı Saati. Ses Kapalı"*). Önceden bu çakışma yalnızca zil tam olarak çalma anında (toast bildirimiyle) görülebiliyordu; artık tablodan önceden de fark edilebiliyor. Yalnızca gerçekten çalacak olan (aktif/tikli) ziller için kontrol edilir — kapalı ziller uyarı üretmez.

**1 Ağustos 2026**
- **Kalıcı ayar kaybı sorunu giderildi:** Kiosk Chrome profili artık `%TEMP%` yerine program klasörünün içinde (`chrome-profil/`) tutuluyor — TEMP klasörünün bazı bilgisayarlarda periyodik olarak temizlenmesi yüzünden localStorage'daki (ve dolayısıyla tüm ayarların) sıfırlanması engellendi.
- **Sunucu tarafı ayar yedeği eklendi:** Haftalık zil programı (satır tikleri, hafta sonu zil tikleri, elle düzenlemeler) ve okul bilgisi (7 Ekim 2026 notuna bakın) artık `zunucu/app_settings.py` aracılığıyla `zil-ayarlar.json` dosyasına da yazılıyor. Program her açılışta önce bu dosyayı okuyup localStorage'a geri yazıyor — tarayıcı profili tamamen silinse bile ayarlar kaybolmuyor. Yeni uç noktalar: `GET/POST /api/app-settings`.
- Hafta sonu zil tikleri (Cumartesi/Pazar) varsayılan olarak pasif olduğu doğrulandı.
- Manifest sayfasındaki statik "Last updated" satırı kaldırıldı (her seferinde elle güncellenmesi gerekiyordu, sürekli eskiyordu). Eksik/yanlış birkaç satır düzeltildi: `zil-start.bat` → `zil-baslat.bat`, yeni `/api/app-settings` uç noktaları ve `zilAccordionView` localStorage anahtarı eklendi.
- Kullanılmayan, güncel olmayan kök dizindeki `en.json`/`tr.json` dosyaları kaldırıldı — uygulama zaten yalnızca `locales/en.json` ve `locales/tr.json` dosyalarını kullanıyor; eski dosyalar 385 eksik anahtarla kafa karıştırıcı bir kopyaydı.

**1 Temmuz 2026**
- **Plan C — Blok Dersler** tamamen yeniden tasarlandı. Eski "kesim noktası" mantığı yerine artık **grup tabanlı yapı** kullanılıyor: her grup Blok Ders veya Tekli Ders olarak tanımlanıyor, kaç ders birleştirileceği, süresi ve sonrasındaki ara (tenefüs/öğle) ayrı ayrı ayarlanabiliyor. Blok gruplarda dersler birleştirilir, aralarında zil çalmaz.
- **↺ Reset butonu:** Sekme çubuğundaki `↺ Default` ve toolbar'daki `↺ Sıfırla` butonları kaldırıldı, ikisi **tek Reset butonuna** birleştirildi. Reset'e basınca haftanın tüm günleri Plan A'ya döner (önceden `_gunPlanlar` sıfırlanmıyordu, B/C planındaki günler A'ya dönmüyordu — düzeltildi).
- **Arduino USB bağlantısı güçlendirildi:** `arduino-usb-fix.bat` eklendi (USB Selective Suspend kapatma). Web Serial API'de `port.forget()` desteği eklendi — Arduino fişi çekilip takılınca tarayıcı önbelleği temizlenir ve yeniden bağlanır. `beforeunload` olayında port düzgün kapatılır. USB `connect`/`disconnect` olayları dinleniyor.
- **Ses sekmesi** adı "Zil Ses Dosyaları" olarak güncellendi.
- **Hakkında paneli:** Telefon numarasının yanına WhatsApp simgesi eklendi; simgeye tıklayınca WhatsApp Web açılıyor (numara artık tıklanabilir değil, sadece simge).
- Manifest sayfasındaki versiyon geçmişi kaldırıldı.

**20 Haziran 2026**
- Ses sekmesinden seçilen zil/anons dosyaları artık **otomatik ve kalıcı** olarak kaydediliyor — "Kaydet" tuşuna basmaya veya yeniden seçmeye gerek kalmadan, bilgisayar kapanıp açılsa bile ayar korunuyor.
- **Varsayılan zil sesi (fallback):** Tenefüs, Öğrenci, Öğretmen, Toplanma zilleri için özel dosya yüklenmediyse artık otomatik olarak genel `zil.mp3` çalıyor — önceden bu ziller dedicated dosya yoksa tamamen sessiz kalıyordu, bu giderildi. Ayarlar panelinde varsayılan sesle çalışan ziller turuncu, özel dosyası olanlar yeşil renkte gösteriliyor.
- VU metre animasyonu, yan taraftaki ses kaydırıcılarını titretmeyecek şekilde yeniden yazıldı.
- Hakkında panelindeki telefon numarası artık tıklanınca doğrudan WhatsApp sohbeti açıyor.

**16 Haziran 2026**
- Zil sesleri ayrıştırıldı: Tenefüs, Öğrenci, Öğretmen ve Toplanma zilleri artık kendi ses dosyalarını kullanabiliyor (`zil_tenefus.mp3`, `zil_ogrenci.mp3`, `zil_ogretmen.mp3`, `zil_toplanma.mp3`). Eski tek `zil.mp3` artık sadece manuel buton/RF kumanda için kullanılıyor.
- Tenefüs çıkışı için yeni anons desteği eklendi (`anons_tenefus.mp3`).

---

## 👨‍💻 Geliştirici Bilgisi

- **Tasarım:** Mustafa Necati BOZOK
- **Kodlama:** Claude (Anthropic)
- **Lisans:** Eğitim amaçlı serbest kullanım
- **Son Güncelleme:** 9 Aralık 2026

---

*Bu README, sistemi hiç görmemiş bir kullanıcının tüm adımları takip ederek kurulum yapabilmesi için hazırlanmıştır.*
