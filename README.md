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
```

## İki oyuncuyla hareket denemesi (T11 ve T14)

İki oyun penceresinde **Çok Oyunculu Arena** seçin. İlkinde **Oda Kur**, ikincisinde aynı portla **IP ile Katıl** düğmesine basın. Aynı bilgisayarda `127.0.0.1` kullanın. Her pencerede **Sen** etiketi yerel karakteri gösterir.

WASD ile yürüyün, fareyle nişan alın ve Boşluk ile atılın. Dururken bakış yönüne atılırsınız. Esc oturumu kapatır. Sopa ve kukla denemeleri tek oyunculu Arena Deneme Alanı'nda bulunur. Ağda dövüş T18 kapsamında eklenecek.

## Mevcut Temel (v0.5)
- **T00 / T01:** Klasör yapısı, `.gitignore`, `game/project.godot`, 13 giriş eylemi ve `main.tscn`
- **T02:** `game/actors/move_math.gd` ve `game/tests/move_test.gd`
- **T04:** `game/lab/arena_lab.tscn` (16×12 m arena, 4 doğuş noktası, 1 m ölçek küpü, perspektif/ortografik kamera ve düşen küp testi)
- **T05:** `game/net/session.gd` (`NetSession` Autoload), `game/lab/net_lab.tscn` ve `game/net/match_sync.gd` RPC sözleşmesi
- **T07:** `game/actors/player.tscn` (kamera düzlemine göre hareket, fare nişan halkası)
- **T08:** `game/combat/health.gd`, `game/lab/dummy.tscn` ve `game/tests/health_test.gd`
