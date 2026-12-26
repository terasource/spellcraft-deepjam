# SpellCraft — İlerleme ve Plan Farkı (`docs/progress.md`)

**Referans plan:** [SpellCraft-v0.5.md](SpellCraft-v0.5.md) · **Teknik sözleşme:** [contracts.md](contracts.md)  
**Motor:** Godot `4.7.2` (Forward Plus, Jolt Physics) · **Depo:** `https://github.com/terasource/spellcraft-deepjam` · **Temel commit:** `42a4d18` (`feat/t15-t20-coop-combat`)<br>
**Güncelleme:** 2026-12-26

> Plan kuralı gereği `SpellCraft-v0.5.md` içindeki onay kutuları aşama kapanışında topluca işaretlenir. Bu dosya, mevcut kod tabanı ile plan arasındaki güncel farkı (ne yapıldı, ne doğrulandı, ne açık kaldı) göstermek için tutulur.

---

## 1. Aşama 1 (`T00–T10`) Plan vs. Mevcut Durum

| Görev | Durum | Yapılanlar / Dosyalar | Kalan / Beklenen |
|---|---|---|---|
| **T00** · Ortak başlangıç | 🟡 Kısmen tamamlandı | Depo (`main`), `docs/`, `game/`, `art_src/`, `.gitignore` (C#/Mono koruması dahil), `.gitattributes`, `.editorconfig`, `README.md` kuruldu. Düz Godot `4.7.2` ikinci makinede de eşlendi. | Ekip içi: tek ortak pano seçimi, **iskelet** ve **ağ** son kontrol sorumlularının atanması, jam duyurusu / lisans teyidi. |
| **T01** · Godot projesini aç | ✅ Tamamlandı | `game/project.godot` (`SpellCraft`, `1280×720`, `NetSession` Autoload, 13 giriş eylemi), `game/main/main.tscn`, `game/main/main.gd`. İkinci makinede (Godot `4.7.2`, Vulkan Forward+) hatasız pencere açılışı doğrulandı. | — |
| **T02** · İlk kodu yaz | ✅ Tamamlandı | `game/actors/move_math.gd` (`MoveMath.planar_velocity`), `game/tests/move_test.gd`. | — (4/4 otomatik test geçti.) |
| **T03** · İlk modeli yap | ✅ Taslak eklendi | `art_src/hero/chibi_base.blend` (`build_chibi_base.py`) → `game/art/hero/chibi_base.glb` (`1,40 m`, ayak ortası `(0,0,0)` kök, `-Z` ileri, `294` üçgen). | İleride kıyafet/saç ayrımı üzerinde çalışılacak. |
| **T04** · Gri deneme alanı | 🟡 Kamera oylamada | `game/lab/arena_lab.tscn`, `game/lab/arena_lab.gd` (16×12 m zemin, 4 sınır duvarı, 4 doğuş noktası, 1 m ölçek küpü, ön/arka 2 referans gövde, 42° perspektif FOV 30° / ortografik size 11.5 geçişi, düşen küp + hedef halkası, HUD `FOCUS_NONE`). | **Timuçin’in oyu:** Perspektif (`42°` eğim, `FOV 30°`) derinlik ve gölge okunurluğu açısından daha uygun bulundu. Diğer iki ekip üyesinin oylaması bekleniyor. |
| **T05** · İlk bağlantı kodu | ✅ Tamamlandı | `game/net/session.gd` (`NetSession` Autoload: çevrimdışı, host, IP ile katıl, ayrıl, `5 sn` kapalı port zaman aşımı ve bağlanırken `peer_id = 0` koruması), `game/lab/net_lab.tscn`, `game/tests/net_test.gd`. | — (Hem `net_test.gd` hem iki ayrı Godot penceresiyle canlı Host/Join doğrulandı.) |
| **T06** · İlk eşya ve tutuş | ⬜ Açık (Sanat) | — | `T03` sonrası `art_src/staff_base.blend` → `game/art/hero/staff_base.glb` (~1,15 m yamuk ahşap sopa, kök `(0,0,0)` kavrama noktasında, uçta `Tip` işareti). |
| **T07** · Oyuncu hareketi ve nişan | ✅ Doğrulandı | `game/actors/player.tscn`, `game/actors/player.gd` (kamera izdüşümlü XZ hareketi, `MoveMath`, fare zemin ışını + `AimReticle`), `game/tests/arena_player_test.gd`. Kontroller ve merkez/köşe nişanı canlı denendi ve onaylandı. | `T04` kamera oylaması farklı çıkarsa son kamera ile kısa teyit. |
| **T08** · Can ve deneme kuklası | ✅ Tamamlandı | `game/combat/health.gd` (`Health`: `health_changed`, tek seferlik `died`), `game/lab/dummy.tscn`, `game/lab/dummy.gd`, `game/tests/health_test.gd`. | — (Tüm otomatik ve oyun içi kontroller geçti.) |
| **T09** · İlk oyun içi görünüm | ✅ Taslak modelle bağlandı | `game/art/hero/hero_view.tscn`, `game/art/hero/hero_view.gd` (`ChibiBase` kökü bozulmadan `hand_r`, `Grip` ve `1,15 m` taslak sopa + `Tip` sözleşme adlarıyla kuruldu). | `T06` nihai `staff_base.glb` gelince `Grip` altındaki taslak sopa mesh'i değiştirilecek. |
| **T10** · İlk parçaları birleştir | ✅ Tamamlandı | `player.tscn` altındaki eski geçici primitifler kaldırılıp `Visual/HeroView` bağlandı; `main.tscn` → `arena_lab.tscn` / `net_lab.tscn` geçişleri, yürüyüş ve iki pencerede bağlantı doğrulandı. | — |

---

## 2. Aşama 2 & 3 (`T11–T21`) — Tamamlanan Çekirdekler

| Görev | Durum | Yapılanlar / Dosyalar | Doğrulama |
|---|---|---|---|
| **T11** · Ağda hareket | Dalda doğrulandı | `network_players.gd` ile kimliğe göre doğuş, yalnız yerel kamera ve nişan, host fizik hesabı, sıra ve girdi kontrolü, bağlantı kapanınca temizlik. | `network_movement_test.gd` iki ENet sürecinde ve iki pencerede geçti. Dört cihaz ve WAN denenmedi. |
| **T14** · Atılma | Dalda doğrulandı | Boşluk ile hareket yönüne, dururken bakış yönüne 0,18 sn atılma. İlk 0,12 sn `take_damage` koruması, başlangıçtan itibaren 0,8 sn bekleme. Deneme hızı 15 m/sn. | `dash_test.gd` ve ağda çift istek kontrolü geçti. T15 hasarı `player.take_damage` üzerinden geçer. |
| **T12** · İlk gerçek vuruş | ✅ Tamamlandı | `game/combat/attack_runner.gd` (`AttackRunner`: ön yay geometrisi, `IDLE → WINDUP → ACTIVE → RECOVERY`, benzersiz `attack_id` + `attack_id:entity_id:hit_step` tekrar koruması, `10` hasar). `player.tscn`/`player.gd` içine sol tık (`_unhandled_input`) + geçici `SwingArcMesh` ve `arena_lab.tscn`/`arena_lab.gd` içine ön/arka kukla (`Dummy` `#1001`, `BackDummy` `#1002`) bağlandı. | `game/tests/attack_test.gd` — **geçti** (ön kukla tek savuruşta `10` hasar, arka kukla `0` hasar, meşgulken tekrar saldırı reddi, ikinci saldırıda yeni benzersiz kimlik). |
| **T13 + T16** · İskelet ve klipler | Dalda doğrulandı | `art_src/hero/hero.blend` ve `game/art/hero/hero.glb`. El kemiğine bağlı ayrı taslak asa, idle, run ve staff_hit. | 0,60 sn koşu döngüsü, diz, Grip ve 0,10 sn temas pozu sınandı. Nihai sopa T06. |
| **T15** · Piyade | Dalda doğrulandı | Yakındaki canlı hedef, 30 can, 0,65 sn uyarı, 1,55 m menzil, 10 hasar, 0,95 sn toparlanma. Can dışındaki değerler ilk deneme ayarı. | Üç düşmanda ayrılma ve menzilden çıkma geçti. |
| **T17** · Vuruş hissi | Uygulandı | `fx/hit_view.tscn` ile ışık, kıymık, kamera tepkisi ve üç ayrı ses. | Kırmızı alan saldırı öncesinde görünür. Oyun süresi durmaz. |
| **T18** · Ortak dövüş | Dalda doğrulandı | Host hedef, saldırı, hasar ve ölümü yönetir. Katılan oyuncuya mevcut can iletilir. | Tekrarlı istek, eşzamanlı öldürücü vuruş, tek ölüm ve iki süreçte can zinciri geçti. |
| **T19** · Windows x64 | Yerel paket geçti | 4.7.2 standart şablon, `game/export_presets.cfg`. | Godot kurulu olmayan ikinci bilgisayarda açılış bekliyor. |
| **T20** · Ortak dövüş | Yerel 3/3 | Aynı makinede Windows paketinin iki ayrı grafik sürecinde üç kez bağlanma, hareket, ortak saldırı ve ayrılma. | Her iki tarafta 30 → 20 → 10 → 0 can ve tek ölüm. İki farklı bilgisayarda üç tur bekliyor. |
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

### Aşama 3 ile eklenenler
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

## 5. Aşama 3 · Rün Arenası

| Görev | Uygulama ve kontrol |
|---|---|
| T22 | İki ve dört piyade. Host, son ölümden sonra ödüle veya sonuca geçer. İki dalga için oyuncu sayısından bağımsız sabit test grubu kullanılır. |
| T23, T27 | Ortak Tip yuvası, iki ayrı GLB, element rengi, üç kılıç pozu ve büyü atışı. Blender'da önce `art_src/hero/build_hero.py`, sonra `build_encounter.py` çalıştırılır. |
| T24 | Kılıç kombosu, mermi, mana, ücretsiz sopa ve Çember seçenekleri. Element tepkileri T41'e ait. |
| T25, T26 | İki bağımsız asa, kişisel kopyalar, seçip takma, çıkarma, sınıfa göre açıklama. Çember her oyuncuya dalga arasında E ile teslim edilir. |
| T28 | Özel çanta revizyonu, host doğrulaması, ortak silah ve saldırı görünümü, atölye açıkken girdi kontrolü. |
| T29 | Ortak iskeletli piyade ve dört animasyon. Mevcut çarpışma şekli korunur. |
| T30 | [Deneme kartı](T30.md). Yerel otomasyon geçti. İki ayrı cihaz ve oyuncu gözlemi bekliyor. |

Yeni testler `rune_combat_test.gd` ve `wave_test.gd`. T19–T20'nin ikinci cihaz doğrulaması da açık. T31 geçişi oyuncu gözleminden sonra değerlendirilecek.

### Paralel Sanat / Blender Hattı
- **T03 → T06 → T09:** Çırak blockout (`hero_blockout.blend`) → ahşap sopa (`staff_base.blend`) → `game/art/hero/hero_view.tscn`.

### Hızlı Ekip İçi Kapanışlar
- **T04 Kamera Oylaması:** Timuçin Perspektif (`42°`, `FOV 30°`) yönünde oy verdi; diğer iki ekip üyesinin oyuyla kamera sabitlenecek.
