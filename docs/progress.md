# SpellCraft — İlerleme ve Plan Farkı (`docs/progress.md`)

**Referans plan:** [SpellCraft-v0.5.md](SpellCraft-v0.5.md) · **Teknik sözleşme:** [contracts.md](contracts.md)  
**Motor:** Godot `4.7.2` (Forward Plus, Jolt Physics) · **Depo:** `https://github.com/terasource/spellcraft-deepjam` · **Temel commit:** `49bc173` (`main`)<br>
**Güncelleme:** 2026-12-26

> Plan kuralı gereği `SpellCraft-v0.5.md` içindeki onay kutuları aşama kapanışında topluca işaretlenir. Bu dosya, mevcut kod tabanı ile plan arasındaki güncel farkı (ne yapıldı, ne doğrulandı, ne açık kaldı) göstermek için tutulur.

---

## 1. Aşama 1 (`T00–T10`) Plan vs. Mevcut Durum

| Görev | Durum | Yapılanlar / Dosyalar | Kalan / Beklenen |
|---|---|---|---|
| **T00** · Ortak başlangıç | 🟡 Kısmen tamamlandı | Depo (`main`), `docs/`, `game/`, `art_src/`, `.gitignore` (C#/Mono koruması dahil), `.gitattributes`, `.editorconfig`, `README.md` kuruldu. Düz Godot `4.7.2` ikinci makinede de eşlendi. | Ekip içi: tek ortak pano seçimi, **iskelet** ve **ağ** son kontrol sorumlularının atanması, jam duyurusu / lisans teyidi. |
| **T01** · Godot projesini aç | ✅ Tamamlandı | `game/project.godot` (`SpellCraft`, `1280×720`, `NetSession` Autoload, 13 giriş eylemi), `game/main/main.tscn`, `game/main/main.gd`. İkinci makinede (Godot `4.7.2`, Vulkan Forward+) hatasız pencere açılışı doğrulandı. | — |
| **T02** · İlk kodu yaz | ✅ Tamamlandı | `game/actors/move_math.gd` (`MoveMath.planar_velocity`), `game/tests/move_test.gd`. | — (4/4 otomatik test geçti.) |
| **T03** · İlk modeli yap | ✅ Taslak eklendi | `art_src/hero/chibi_base.blend` (`build_chibi_base.py`) → `game/art/hero/chibi_base.glb` (`1,40 m`, ayak ortası `(0,0,0)` kök, `-Z` ileri, `294` üçgen). | İleride kıyafet/saç ayrımı ve `T13` ortak iskelet (`hero.blend`). |
| **T04** · Gri deneme alanı | 🟡 Kamera oylamada | `game/lab/arena_lab.tscn`, `game/lab/arena_lab.gd` (16×12 m zemin, 4 sınır duvarı, 4 doğuş noktası, 1 m ölçek küpü, ön/arka 2 referans gövde, 42° perspektif FOV 30° / ortografik size 11.5 geçişi, düşen küp + hedef halkası, HUD `FOCUS_NONE`). | **Timuçin’in oyu:** Perspektif (`42°` eğim, `FOV 30°`) derinlik ve gölge okunurluğu açısından daha uygun bulundu. Diğer iki ekip üyesinin oylaması bekleniyor. |
| **T05** · İlk bağlantı kodu | ✅ Tamamlandı | `game/net/session.gd` (`NetSession` Autoload: çevrimdışı, host, IP ile katıl, ayrıl, `5 sn` kapalı port zaman aşımı ve bağlanırken `peer_id = 0` koruması), `game/lab/net_lab.tscn`, `game/tests/net_test.gd`. | — (Hem `net_test.gd` hem iki ayrı Godot penceresiyle canlı Host/Join doğrulandı.) |
| **T06** · İlk eşya ve tutuş | ⬜ Açık (Sanat) | — | `T03` sonrası `art_src/staff_base.blend` → `game/art/hero/staff_base.glb` (~1,15 m yamuk ahşap sopa, kök `(0,0,0)` kavrama noktasında, uçta `Tip` işareti). |
| **T07** · Oyuncu hareketi ve nişan | ✅ Doğrulandı | `game/actors/player.tscn`, `game/actors/player.gd` (kamera izdüşümlü XZ hareketi, `MoveMath`, fare zemin ışını + `AimReticle`), `game/tests/arena_player_test.gd`. Kontroller ve merkez/köşe nişanı canlı denendi ve onaylandı. | `T04` kamera oylaması farklı çıkarsa son kamera ile kısa teyit. |
| **T08** · Can ve deneme kuklası | ✅ Tamamlandı | `game/combat/health.gd` (`Health`: `health_changed`, tek seferlik `died`), `game/lab/dummy.tscn`, `game/lab/dummy.gd`, `game/tests/health_test.gd`. | — (Tüm otomatik ve oyun içi kontroller geçti.) |
| **T09** · İlk oyun içi görünüm | ✅ Taslak modelle bağlandı | `game/art/hero/hero_view.tscn`, `game/art/hero/hero_view.gd` (`ChibiBase` kökü bozulmadan `hand_r`, `Grip` ve `1,15 m` taslak sopa + `Tip` sözleşme adlarıyla kuruldu). | `T06` nihai `staff_base.glb` gelince `Grip` altındaki taslak sopa mesh'i değiştirilecek. |
| **T10** · İlk parçaları birleştir | ✅ Tamamlandı | `player.tscn` altındaki eski geçici primitifler kaldırılıp `Visual/HeroView` bağlandı; `main.tscn` → `arena_lab.tscn` / `net_lab.tscn` geçişleri, yürüyüş ve iki pencerede bağlantı doğrulandı. | — |

---

## 2. Aşama 2 & 3 (`T11`, `T12`, `T14`, `T21`) — Tamamlanan Çekirdekler

| Görev | Durum | Yapılanlar / Dosyalar | Doğrulama |
|---|---|---|---|
| **T11** · Ağda hareket | Dalda doğrulandı | `network_players.gd` ile kimliğe göre doğuş, yalnız yerel kamera ve nişan, host fizik hesabı, sıra ve girdi kontrolü, bağlantı kapanınca temizlik. | `network_movement_test.gd` iki ENet sürecinde ve iki pencerede geçti. Dört cihaz ve WAN denenmedi. |
| **T14** · Atılma | Dalda doğrulandı | Boşluk ile hareket yönüne, dururken bakış yönüne 0,18 sn atılma. İlk 0,12 sn `take_damage` koruması, başlangıçtan itibaren 0,8 sn bekleme. Deneme hızı 15 m/sn. | `dash_test.gd` ve ağda çift istek kontrolü geçti. T15 düşman hasarını `player.take_damage` üzerinden vermeli. |
| **T12** · İlk gerçek vuruş | ✅ Tamamlandı | `game/combat/attack_runner.gd` (`AttackRunner`: ön yay geometrisi, `IDLE → WINDUP → ACTIVE → RECOVERY`, benzersiz `attack_id` + `attack_id:entity_id:hit_step` tekrar koruması, `10` hasar). `player.tscn`/`player.gd` içine sol tık (`_unhandled_input`) + geçici `SwingArcMesh` ve `arena_lab.tscn`/`arena_lab.gd` içine ön/arka kukla (`Dummy` `#1001`, `BackDummy` `#1002`) bağlandı. | `game/tests/attack_test.gd` — **geçti** (ön kukla tek savuruşta `10` hasar, arka kukla `0` hasar, meşgulken tekrar saldırı reddi, ikinci saldırıda yeni benzersiz kimlik). |
| **T21** · Rün verisini kur | ✅ Tamamlandı | `game/runes/rune_data.gd` (`RuneData`: 5 yuva, 4 element, 2 silah tipi, genel + sınıfa özel açıklama), `game/runes/staff.gd` (`Staff`: iki bağımsız 5 yuvalı asa, kademe reddi, kilitli 5. yuva, zorunlu yuva eksikse temel sopaya dönüş), `game/runes/rune_catalog.gd`, `game/runes/data/{fire,water,earth,air,sword,mage,circle}.tres`. `Player` üzerinde `1`–`2` ile asa geçişi bağlandı. | `game/tests/rune_test.gd` — **geçti** (7 başlangıç rünü, `Çember` Kılıç/Büyü açıklamaları, yanlış kademe reddi, kilitli/açık 5. yuva, zorunlu yuva eksikliği, bağımsız 2 asa). |

---

## 3. Teknik Sözleşme (`docs/contracts.md`) Uyum Durumu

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

- `/root/Main/World/Players/<peer_id>` doğuş ve ağ kontrolü (`T11`), güvenilir `roster` olayı ve `dash` isteği (`T14`).

### Henüz Eklenmeyenler
- Ortak `Skeleton3D` (`hand_r` kemiği) ve klipler `idle`, `run`, `staff_hit` (`T13`, `T16` — `HeroView` üzerinde düğüm adları `hand_r`, `Grip`, `Tip` olarak hazır)
- `Encounter` sinyalleri: `enemy_died(enemy_id: int)`, `wave_cleared(wave_id: int)` (`T22`)
- `Inventory` sinyali: `staff_changed(peer_id: int, slot: int)` (`T25`)

---

## 4. Doğrulanan Kontroller (`godot --headless`, 4.7.2)

- `--import`: hatasız tamamlandı, tüm `.uid` dosyaları üretildi.
- `game/tests/move_test.gd`: **4/4 geçti** (boş `0`, sağ `5`, çapraz toplam `5`, yarım sağ `2.5`, `y = 0`).
- `game/tests/health_test.gd`: **geçti** (4×25 tek ölüm, fazla hasar negatife inmiyor, sıfırlama sonrası 100 ve yeni ölüm döngüsü).
- `game/tests/attack_test.gd`: **geçti** (ön yay geometrisi, `WINDUP → ACTIVE → RECOVERY → IDLE`, ön kukla `10` hasar, arka kukla `0` hasar, tekrar koruması ve benzersiz `attack_id`).
- `game/tests/rune_test.gd`: **geçti** (7 `.tres` rün, iki katmanlı açıklama, kademe reddi, kilitli 5. yuva, iki bağımsız asa).
- `game/tests/arena_player_test.gd`: **geçti** (4 açık doğuş noktası, ön/arka referans gövdeler, HUD `FOCUS_NONE`, `W` ile `-Z` hareketi, çapraz hız `5.0`, 4 duvar çarpışması, merkez ve 4 köşe nişan `< 0.1 px`).
- `game/tests/net_test.gd`: **geçti** (çevrimdışı mod, kapalı port zaman aşımı ve bağlanırken `peer_id = 0`, ENet Host+Client el sıkışması, ayrılma ve `Main` menü geçişleri).
- `game/tests/foundation_test.gd`: **geçti** (`main_scene`, `NetSession` Autoload, 13 giriş eylemi, 5 sahne yükleme/script/düğüm kontrolü — `AttackRunner`, `SwingArcMesh` ve `BackDummy` dahil).
- `--quit-after 3` ve canlı Vulkan pencere kontrolü (Timuçin): `main.tscn`, `arena_lab.tscn` kontrolleri ve iki pencereli `net_lab.tscn` Host/Join akışı doğrulandı (`T04` kamera seçimi için diğer iki ekip üyesinin oylaması bekleniyor).

---

## 5. Şimdi Alınabilecek Sonraki İşler

### Blender beklemeden alınabilecek kod işleri
1. **T15 · İlk düşman: Piyade** (`game/enemies/infantry.tscn`) — Geçici gövdeyle en yakın canlıyı seçme, yaklaşma, hazırlık göstergesi, vuruş ve komşu düşmanlardan ayrılma (`T12` tamamlandı).
2. **T18 · Dövüşü eşitle** (T15 sonrası) — Ortak can, saldırı ve ölüm sonuçlarını iki ekranda doğrula.
3. **T24 · Kılıç ve büyü saldırıları** (`T12` + `T21` tamamlandı) — 3 vuruşluk yakın kombo, menzilli tek mermi, mana harcama/yenilenme ve `Çember` için kılıçta 360° kesik / büyüde delici top.
4. **T17 · Vuruş hissi** (`game/fx/hit_view.tscn`, `T12` tamamlandı) — Kısa parlama, kıymık, temas sesi, yerel kamera tepkisi ve hazırlık uyarısı.
5. **T26 · İlk kurulum ekranı** (`game/ui/craft.tscn`, `T21` tamamlandı) — Etkin asa, 5 dallı yuva, diğer asa, kişisel çanta ve sınıfa özel açıklama düğmesi.
6. **T19 · İlk Windows paketi** (`T01` tamamlandı) — Export şablonu ve proje dışı paketleme kontrolü.

### Paralel Sanat / Blender Hattı
- **T03 → T06 → T09:** Çırak blockout (`hero_blockout.blend`) → ahşap sopa (`staff_base.blend`) → `game/art/hero/hero_view.tscn`.

### Hızlı Ekip İçi Kapanışlar
- **T04 Kamera Oylaması:** Timuçin Perspektif (`42°`, `FOV 30°`) yönünde oy verdi; diğer iki ekip üyesinin oyuyla kamera sabitlenecek.
