# SpellCraft | Ortak teknik sözleşme

**v0.5 · T00 için öneri** · [Görev planı](SpellCraft-v0.5.md)  
Önce mevcut projeyle karşılaştırın. Çalışan isimler farklıysa ekip tek adı seçip bu dosyayı düzeltir. İkinci bir ad açmayın. `res://` proje içindeki `game/` klasörüne karşılık gelir.

## Sahne ve ortak iskelet

| Ad veya yol | Kaynak ve kullanım |
|---|---|
| `/root/NetSession` | Autoload `NetSession` → `res://net/session.gd`. Bağlanma, ayrılma ve oyuncu kimlikleri. |
| `/root/Main` | `res://main/main.tscn`. Bölüm değişirken kökü koru, `World` içeriğini değiştir. |
| `/root/Main/MatchSync` | `res://net/match_sync.gd`. Bütün cihazlarda aynı yoldaki RPC düğümü. |
| `/root/Main/World/Players/<peer_id>` | `res://actors/player.tscn`. Kimlik sayısal metindir. Yerel kamera yalnız sahibinde açık. |
| `Visual` → `HeroView` | `res://art/hero/hero_view.tscn`. Sağ el kemiği `hand_r`, bağlantı `Grip`, sopa ucu `Tip`. |

Bir birim bir metre. Yukarı +Y, oyuncunun mantıksal ilerisi −Z. Model kökü ayak ortası, sopa kökü avuç. İlk klipler `idle`, `run`, `staff_hit`. İskelet değişince aynı sopayı üç kliple tekrar dene.

## Yerel sinyaller

| Yayımlayan | İmza |
|---|---|
| `NetSession` | `peer_joined(peer_id: int)`, `peer_left(peer_id: int)` |
| `Health` | `health_changed(current: int, maximum: int)`, `died(entity_id: int)` |
| `Encounter` | `enemy_died(enemy_id: int)`, `wave_cleared(wave_id: int)` |
| `Inventory` | `staff_changed(peer_id: int, slot: int)` · yuva 1 veya 2 |

`Health.died` her can döngüsünde bir kez çıkar. Host üzerindeki `Encounter` yalnız düşman ölümlerini `enemy_died` olarak iletir. Dalga sayacı sadece bu olayı dinler.

## MatchSync üzerinden RPC

| Yön ve teslim | İmza ve içerik |
|---|---|
| Oyuncu → host · sıralı, kayıp kabul edilir | `submit_input(seq: int, move: Vector2, aim: Vector3)` · hareket ve dünyadaki hedef |
| Oyuncu → host · güvenilir | `request_action(seq: int, kind: String, data: Dictionary)` · saldırı, atılma, toplama, rün takma veya asa seçimi |
| Host → oyuncular · sıralı, kayıp kabul edilir | `sync_state(tick: int, state: Dictionary)` · konum, yön, can ve mana |
| Host → oyuncular · güvenilir | `apply_event(event_id: int, kind: String, data: Dictionary)` · doğuş, ölüm, dalga, aktif silah ve element tepkisi |
| Host → sahibi · güvenilir | `sync_inventory(revision: int, data: Dictionary)` · kişisel çanta ve ödüller |

Host göndereni bağlantıdan belirler, girdiyi doğrular ve hasarı hesaplar. Hareket ve eylem sıra numaralarını ayrı takip edin. Aynı `event_id` ikinci kez uygulanmaz. Host oyuncusu ve solo oyun aynı doğrulamayı yerelde bir kez çalıştırır.

**Birleştirme kontrolü** · T20 iki ekranda aynı can değeri ve tek ölüm · T28 yalnız sahibinde çanta, iki ekranda aynı silah · T49 bir tepki için her ekranda tek olay. Ortak imza değişirse kod, çağıranlar ve bu dosya birlikte güncellenir.

## T15–T20 uygulaması

`World/Players` girişleri doğrular. `ArenaLab/Combat` piyadeyi ve etkileri yönetir. `request_action` ile `attack` ve `dash` için yalnız hareket ve hedef gönderilir. `sync_state` içindeki `players` ve `enemy` hareket ve pozları taşır. Güvenilir `apply_event` türleri `roster`, `encounter`, `warning`, `swing`, `impact`, `hurt`, `death`. Saldırı numarası oyuncu bazındadır. Can yalnız host üzerinde hesaplanır.

`HeroView/ChibiBase/HeroRig/Skeleton3D` altındaki `hand_r` kemiğinin pozu `HeroView/hand_r/Grip` düğümüne aktarılır. `Tip` ayrı asa üzerindedir. `staff_hit` 30 fps'de 3. karede temas eder.

## T22–T30 · Rün Arenası

`World/Players` oyuncu girdisini ve eylem numaralarını doğrular. `ArenaLab/Combat` bu modda `world/encounter.gd` kullanır. Host karar verir. Rün başına bir kopya kimliği bulunur. Rün türü, kademe ve sahiplik oyuncunun kendi `Inventory` kaydından çözülür.

- `request_action` türleri `menu`, `select`, `equip`, `remove`, `claim`, `ready`, `restart`, `attack` ve `dash`. İstemci hasar, mana veya hedef oyuncu kimliği belirlemez.
- `sync_inventory` yalnız sahip için revizyon, kopyalar, iki asanın yuva eşlemesi, etkin asa ve alınabilir ödül kimliğini taşır. Ortak `gear` görünümü silah, element, Çember ve etkin asa numarası ile sınırlıdır.
- `encounter` ve `phase` başlangıç ve geçiş durumunu bildirir. `strike`, `contact`, `stop_orb`, `fallen`, `hurt`, `warning`, `claimed` ve `hint` güvenilir olaylardır. Anlık durum hareket, düşman pozu, can ve mana içerir. `enemy_died` bir düşman kimliği için bir kez, `wave_cleared` host'ta son ölümde çıkar.
- `HeroView` başlığı `Tip` altında değiştirir. Yeni klipler `slash_1`, `slash_2`, `slash_3` ve `cast`. Piyade aynı iskelet adlarıyla `walk`, `prepare`, `hit` ve `fall` kullanır.
