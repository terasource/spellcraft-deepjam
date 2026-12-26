# SpellCraft — Deepjam'26

**Team Aşure** · 1–4 oyunculu co-op aksiyon, rün tabanlı asa kurma oyunu.

## Teknik Yığın
- **Motor:** Godot `4.7.2` (Forward Plus, Jolt Physics)
- **Dil:** GDScript
- **Ağ:** Godot High-Level Multiplayer (ENet, host yetkili)
- **3B:** Blender (`1 birim = 1 m`, `+Y` yukarı, `−Z` ileri, ayak ortası kök)

## Klasör Yapısı
- `game/` — Godot proje kökü (`game/project.godot`, `res://` buraya karşılık gelir)
- `art_src/` — Özgün Blender kaynak dosyaları (`.blend`)
- `docs/` — Tasarım, geliştirme planı ve ortak teknik sözleşme

Godot ile projeyi açarken **`game/project.godot`** dosyasını seçin.

## Başlıca Belgeler
- [İlerleme ve Plan Farkı](docs/progress.md)
- [Geliştirme Planı (v0.5)](docs/SpellCraft-v0.5.md)
- [Ortak Teknik Sözleşme](docs/contracts.md)
- [Oyun Tasarımı ve Yol Haritası](docs/Deepjam'26%20%E2%80%94%20Oyun%20Tasar%C4%B1m%C4%B1%20ve%20Yol%20Haritas%C4%B1%20.md)

## Otomatik Headless Testler
Proje kök dizininden:

```bash
godot --headless --path game --import
godot --headless --path game --script res://tests/move_test.gd
godot --headless --path game --script res://tests/health_test.gd
godot --headless --path game --script res://tests/foundation_test.gd
godot --headless --path game --script res://tests/arena_player_test.gd
godot --headless --path game --script res://tests/net_test.gd
godot --headless --path game --script res://tests/attack_test.gd
godot --headless --path game --script res://tests/rune_test.gd
godot --headless --path game --script res://tests/dash_test.gd
godot --headless --path game --script res://tests/network_movement_test.gd
godot --headless --path game --script res://tests/infantry_test.gd
godot --headless --path game --script res://tests/coop_test.gd
godot --headless --path game --script res://tests/rune_combat_test.gd
godot --headless --path game --script res://tests/wave_test.gd
```

## Rün Arenası (T22–T30)

F5 ile oyunu açın. **Rün Arenası** ekranında **Tek Oyna** veya **Oda Kur** seçin. Ortak oyunda en az iki kişi gerekir. Tüm oyuncular hazır olunca dalga başlar. İkinci pencerede **IP ile Katıl** seçin. Aynı makinede `127.0.0.1`, yerel ağda host bilgisayarın LAN IP adresi ve aynı UDP portunu kullanın (varsayılan 7777).

1. Atölyede çantadan bir element seçin ve **Asa 1’e tak** düğmesine basın. Silahı da aynı şekilde takın. Dolu yuvaya tıklamak rünü çantaya geri koyar.
2. İsterseniz 2 ile diğer asayı kurun. 1 ve 2 arasında geçiş yapabilirsiniz. Hazır olduğunuzda etkin asada hem element hem silah bulunmalı.
3. İlk iki piyadeyi yenin. E ile kendi Çember ödülünüzü alın. Atölyeyi Tab ile açıp kapatabilirsiniz. Dövüş sırasında atölye oyunu durdurmaz.
4. İkinci dalgada dört piyade var. Sonuç ekranında host veya tek oyuncu E ile yeni bir tur başlatabilir.

WASD ile yürüyün, fareyle nişan alın, sol tıkla saldırın ve Boşluk ile atılın. Kırmızı alan belirdiğinde menzilden çıkın. Esc ile menüye dönün. Kukla ve kamera kontrolleri Arena Deneme Alanı'nda kaldı.

## Windows x64

Godot 4.7.2 Windows şablonlarını kurun. Depo kökünden çalıştırın.

```powershell
New-Item -ItemType Directory -Force ../builds
godot --headless --path game --export-release "Windows Desktop" ../../builds/SpellCraft.exe
```

`SpellCraft.exe` ve `SpellCraft.pck` aynı klasörde kalmalı. GDD kabulü için aynı paketi iki bilgisayarda çalıştırın. Deneme kaydını [T30 kartına](docs/T30.md) ekleyin.

Yerel otomatik test için paket klasöründe `.\SpellCraft.exe -- --t30 solo 28777` çalıştırın. İki ayrı terminalde önce `.\SpellCraft.exe -- --t30 host 28777`, sonra `.\SpellCraft.exe -- --t30 client 28777` kullanın. Otomasyon iki dalga, ödül ve sıfırlama sonrasında kapanır. İlk tek piyade testi için aynı host ve client komutlarında `--t20` kullanılabilir.

## Mevcut Temel (v0.5)
- **T00 / T01:** Klasör yapısı, `.gitignore`, `game/project.godot`, 13 giriş eylemi ve `main.tscn`
- **T02:** `game/actors/move_math.gd` ve `game/tests/move_test.gd`
- **T04:** `game/lab/arena_lab.tscn` (16×12 m arena, 4 doğuş noktası, 1 m ölçek küpü, perspektif/ortografik kamera ve düşen küp testi)
- **T05:** `game/net/session.gd` (`NetSession` Autoload), `game/lab/net_lab.tscn` ve `game/net/match_sync.gd` RPC sözleşmesi
- **T07:** `game/actors/player.tscn` (kamera düzlemine göre hareket, fare nişan halkası)
- **T08:** `game/combat/health.gd`, `game/lab/dummy.tscn` ve `game/tests/health_test.gd`

## Görüntü ayarları

[Coding Quests videosu](https://www.youtube.com/watch?v=0792U-wuwjA) ve [teknik rehberindeki](https://codingquests.io/blog/how-to-make-godot-3d-look-better) ışık düzeni arenaya uyarlandı. Güneş 30° yükseklikte, enerji 2,6. Gökyüzü ortam ışığı 0,6. AgX pozlaması 1,12 ve kontrastı 1,32. Temas gölgeleri, SSIL, hafif sis, 2× MSAA, TAA ve renk bantlarını azaltma açık. Kamera ve nişan açısı korunur.

Ana menüdeki **Dolaylı aydınlatma (SDFGI)** seçeneği sonraki arena açılışında uygulanır. Varsayılan kapalıdır. Fenerler ve toz yalnız dövüş alanında görünür.
