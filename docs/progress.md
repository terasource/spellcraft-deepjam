# SpellCraft — İlerleme ve Plan Farkı (`docs/progress.md`)

**Referans plan:** [SpellCraft-v0.5.md](SpellCraft-v0.5.md) · **Teknik sözleşme:** [contracts.md](contracts.md)  
**Motor:** Godot `4.7.2` (Forward Plus, Jolt Physics) · **Depo:** `https://github.com/terasource/spellcraft-deepjam` · **Temel commit:** `cfe3898` (`main`)  
**Güncelleme:** 2026-12-23

> Plan kuralı gereği `SpellCraft-v0.5.md` içindeki onay kutuları aşama kapanışında topluca işaretlenir. Bu dosya, mevcut kod tabanı ile plan arasındaki güncel farkı (ne yapıldı, ne doğrulandı, ne açık kaldı) göstermek için tutulur.

---

## 1. Aşama 1 (`T00–T10`) Plan vs. Mevcut Durum

| Görev | Durum | Yapılanlar / Dosyalar | Kalan / Beklenen |
|---|---|---|---|
| **T00** · Ortak başlangıç | 🟡 Kısmen tamamlandı | Depo (`main`), `docs/`, `game/`, `art_src/`, `.gitignore`, `.gitattributes`, `.editorconfig`, `README.md` kuruldu. Godot `4.7.2` sabitlendi. | Ekip içi: tek ortak pano seçimi, **iskelet** ve **ağ** son kontrol sorumlularının atanması, jam duyurusu / lisans teyidi. |
| **T01** · Godot projesini aç | ✅ Tamamlandı | `game/project.godot` (`SpellCraft`, `1280×720`, `NetSession` Autoload, 13 giriş eylemi), `game/main/main.tscn`, `game/main/main.gd`. (Eski `spellcraft-deepjam/` klasörü `contracts.md` gereği `game/` altına taşındı.) | Temiz ikinci bir bilgisayarda editör açılış kontrolü. |
| **T02** · İlk kodu yaz | ✅ Tamamlandı | `game/actors/move_math.gd` (`MoveMath.planar_velocity`), `game/tests/move_test.gd`. | — (4/4 otomatik test geçti.) |
| **T03** · İlk modeli yap | ⬜ Açık (Sanat) | — | Blender: `art_src/hero/hero_blockout.blend` → `game/art/hero/hero_blockout.glb` (1,40 m, kök zeminde). |
| **T04** · Gri deneme alanı | 🟡 Kod/sahne hazır | `game/lab/arena_lab.tscn`, `game/lab/arena_lab.gd` (16×12 m zemin, 4 sınır duvarı, 4 doğuş noktası, 1 m ölçek küpü, 42° perspektif FOV 30° / ortografik size 11.5 geçişi, düşen küp + hedef halkası). | Editörde iki kamerayı kıyaslayıp seçilen kamera ayarını ve gerekçesini kaydetmek. |
| **T05** · İlk bağlantı kodu | 🟡 Kod/sahne hazır | `game/net/session.gd` (`NetSession` Autoload: çevrimdışı, host, IP ile katıl, ayrıl, temiz yeniden deneme), `game/lab/net_lab.tscn`, `game/lab/net_lab.gd`. | İki yerel Godot penceresiyle bağlantı kurup farklı kimlikleri ve başarısız bağlantı sonrası tekrar denemeyi elle doğrulamak. |
| **T06** · İlk eşya ve tutuş | ⬜ Açık (Sanat) | — | `T03` sonrası `staff_base.blend` (1,15 m sopa, `Grip` ve `Tip`) ve ayrı GLB. |
| **T07** · Oyuncu hareketi ve nişan | 🟡 Kod/sahne hazır | `game/actors/player.tscn`, `game/actors/player.gd` (kamera izdüşümlü XZ hareketi, `MoveMath`, fare zemin ışını + `AimReticle`, geçici chibi gövde ve `Visual/RightHand/Grip`). | `T04`'te seçilen kamerayla merkez ve köşelerde nişan doğruluğunu elle kontrol etmek. |
| **T08** · Can ve deneme kuklası | ✅ Tamamlandı | `game/combat/health.gd` (`Health`: `health_changed`, tek seferlik `died`), `game/lab/dummy.tscn`, `game/lab/dummy.gd`, `game/tests/health_test.gd`. | — (Tüm otomatik kontroller geçti.) |
| **T09** · İlk oyun içi görünüm | ⬜ Açık | — | `T06` sonrası `game/art/hero/hero_view.tscn`. |
| **T10** · İlk parçaları birleştir | 🟡 Geçici görünümle hazır | `main.tscn` üzerinden `arena_lab.tscn` (oyuncu + kukla) ve `net_lab.tscn` açılıyor, `Esc` ile ana menüye dönülüyor. | `T09` sonrası `HeroView` bağlanacak; temiz kopyada birlikte kontrol. |

---

## 2. Teknik Sözleşme (`docs/contracts.md`) Uyum Durumu

### Eklenenler
- **Sahne / Autoload yolları:**
  - `/root/NetSession` → `res://net/session.gd`
  - `/root/Main` → `res://main/main.tscn`
  - `/root/Main/World` → `Node3D`
  - `/root/Main/MatchSync` → `res://net/match_sync.gd`
- **Yerel sinyaller:**
  - `NetSession`: `peer_joined(peer_id: int)`, `peer_left(peer_id: int)`
  - `Health`: `health_changed(current: int, maximum: int)`, `died(entity_id: int)`
- **RPC iskeleti (`MatchSync`):**
  - `submit_input(seq: int, move: Vector2, aim: Vector3)` (`any_peer`, `unreliable_ordered`)
  - `request_action(seq: int, kind: String, data: Dictionary)` (`any_peer`, `reliable`)
  - `sync_state(tick: int, state: Dictionary)` (`authority`, `unreliable_ordered`)
  - `apply_event(event_id: int, kind: String, data: Dictionary)` (`authority`, `reliable`, `event_id` tekrar korumalı)
  - `sync_inventory(revision: int, data: Dictionary)` (`authority`, `reliable`)

### Henüz Eklenmeyenler
- `/root/Main/World/Players/<peer_id>` doğuş ve ağ kontrolü (`T11`)
- `HeroView`, `hand_r`, `Tip` ve klipler `idle`, `run`, `staff_hit` (`T09`, `T13`, `T16`)
- `Encounter` sinyalleri: `enemy_died(enemy_id: int)`, `wave_cleared(wave_id: int)` (`T22`)
- `Inventory` sinyali: `staff_changed(peer_id: int, slot: int)` (`T25`)

---

## 3. Doğrulanan Kontroller (`godot --headless`, 4.7.2)

- `--import`: hatasız tamamlandı, tüm `.uid` dosyaları üretildi.
- `game/tests/move_test.gd`: **4/4 geçti** (boş `0`, sağ `5`, çapraz toplam `5`, yarım sağ `2.5`, `y = 0`).
- `game/tests/health_test.gd`: **geçti** (4×25 tek ölüm, fazla hasar negatife inmiyor, sıfırlama sonrası 100 ve yeni ölüm döngüsü).
- `game/tests/foundation_test.gd`: **geçti** (`main_scene`, `NetSession` Autoload, 13 giriş eylemi, 5 sahne yükleme/script/düğüm kontrolü).
- `--quit-after 3`: `main.tscn` sıfır hatayla açılıp kapandı.

> Not: `arena_lab` ve `net_lab` sahnelerinin görsel/etkileşimli ve iki pencereli elle doğrulamaları henüz yapılmadı (`T04`, `T05`, `T07`).

---

## 4. Şimdi Alınabilecek Sonraki İşler

### Blender beklemeden alınabilecek kod işleri
1. **T12 · İlk gerçek vuruş** (`game/combat/attack_runner.gd`) — Sopa ön yay saldırısı, hazırlık/isabet/toparlanma, benzersiz saldırı kimliği, kuklada tek savuruşta `10` hasar. (Açtığı işler: `T15`, `T21`, `T24`.)
2. **T11 · Ağda hareketi göster** (`game/net/match_sync.gd` + çok oyunculu doğuş) — Oyuncuları `/root/Main/World/Players/<peer_id>` altında doğurma, istemci girdisi → host hareket → konum yayını, yalnızca yerel kamerayı açma. (Açtığı işler: `T14`, `T18`.)
3. **T14 · Atılma ve hareket sınırları** (`T11` sonrası) — Host üzerinde `0,18 sn` atılma, ilk `0,12 sn` korunma, `0,8 sn` bekleme.
4. **T15 · İlk düşman: Piyade** (`T12` sonrası, `game/enemies/infantry.tscn`) — Geçici gövdeyle en yakın hedefi seçme, yaklaşma, hazırlık, vurma, ayrılma.
5. **T21 · Rün verisini kur** (`T12` sonrası, `game/runes/rune_data.gd`, `game/runes/staff.gd`) — 5 yuva, kademe kontrolü, iki asa, ilk rün kayıtları (4 element, Kılıç/Büyü asası, Çember).
6. **T19 · İlk Windows paketi** (`T01` tamamlandı) — Export şablonu ve proje dışı paketleme kontrolü.

### Paralel Sanat / Blender Hattı
- **T03 → T06 → T09:** Çırak blockout (`hero_blockout.blend`) → ahşap sopa (`staff_base.blend`) → `game/art/hero/hero_view.tscn`.

### Hızlı Elle Doğrulamalar
- **T04:** `arena_lab.tscn` içinde perspektif (`FOV 30°`) vs. ortografik (`size 11.5`) kamera seçimi.
- **T05:** İki yerel Godot penceresinde `net_lab.tscn` ile host/join ve kopma sonrası yeniden deneme.
- **T07:** Seçilen kamerayla köşelerde fare nişanının zemine oturması.
