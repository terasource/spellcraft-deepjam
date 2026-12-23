# SpellCraft v0.5 | Geliştirme sırası

**Team Aşure · Deepjam’26 · 3 kişilik ortak iş planı**  
[Ortak teknik sözleşme](contracts.md) · [İş paylaşımı](#ortak) · [Yeni sohbet metni](#sohbet)

Bir süpürge sapıyla başla. Aynı rünü kılıca ve büyü asasına takıp farkı gör. Arkadaşının ıslattığı düşmanı havayla dondur. Taş Muhafız’ı yenip ilk asa parçasını al.

**İlk ortak hedef** iki bilgisayarda aynı düşmanı yenmek, çıkan rünü takmak ve değişen saldırıyı ikinci dalgada kullanmak. Önce bu küçük bölümü bitirin. Oyuncunun değişikliği fark ettiğini ve yeni saldırıyı kullanmaktan keyif aldığını T30’da sınayın. Ardından içerik ekleyin.

## Hemen başlayın

1. **Üçünüz birlikte T00 görevini tamamlayın.** Başlamış bir proje varsa çalışan parçaları kontrol edin. Geçen kontrolleri ortak panoda belirtin ve kaldığınız yerden devam edin.
2. **Ardından T01, T02 ve T03’ü aynı anda alın.** Herkes bir iş seçer. İlk seçim sonraki işlerinizi belirlemez.
3. **Panodan bir iş seçin.** Önkoşulları tamamlanmış açık işler arasında küçük numaralara öncelik verin. Birbirine bağlı küçük işleri tek kartta toplayabilirsiniz. Aynı sahneyi, modeli ya da proje ayarını eşzamanlı düzenlemeyin.

| İlk tur | Ne çıkacak? | Sonraki kullanım |
|---|---|---|
| T01 · Proje | Açılan Godot projesi ve tanımlı kontroller | Deneme alanı, oyuncu, ağ |
| T02 · İlk kod | Hız sınırını koruyan hareket hesabı ve dört test | Yerel oyuncu ve sunucuda aynı hareket |
| T03 · İlk model | Oyun kamerasından okunabilen çırak gövdesi | Sopa boyu, iskelet, animasyon ve düşman oranları |

[Aşamalar](#asamalar) · [Ortak çalışma](#ortak) · [İlk görev](#asama01) · [Kod ve model sırası](#uretim) · [Oyun kuralları](#kurallar) · [Test ve kapsam](#test) · [Yeni sohbet metni](#sohbet)

<a id="asamalar"></a>
## 1. Geliştirme aşamaları

Her aşama oynanabilir veya doğrulanabilir bir sonuçla biter. **İş seçerken görevin “Önce” satırını izleyin.** Sonraki aşamadaki bir görevin önkoşulları hazırsa o işe geçebilirsiniz. Örneğin T10’dan sonra biriniz çevre setini (T53) hazırlarken diğer ikiniz ağda hareketi (T11) ve ilk vuruşu (T12) geliştirebilirsiniz.

| Aşama | Görevler | Beklenen sonuç |
|---|---|---|
| [1. Proje, ilk kod ve çırak modeli](#asama01) | T00–T10 | Çırak deneme alanında hareket eder. İki oyun penceresi aynı oturuma bağlanır. |
| [2. İki oyunculu ilk dövüş](#asama02) | T11–T20 | İki oyuncu aynı piyadeyi birlikte yener. Her iki ekranda da düşmanın canı aynı görünür. |
| [3. İlk rün ve iki asa](#asama03) | T21–T30 | Oyuncu ilk dalgada kazandığı rünü takar ve ikinci dalgada saldırısının değiştiğini görür. |
| [4. Rünler, elementler ve düşmanlar](#asama04) | T31–T50 | Dokuz güç rünü iki silahla çalışır. Takım üç düşman türüne karşı altı element tepkisini kullanabilir. |
| [5. Köyden finale ilk tam tur](#asama05) | T51–T60 | Oyuncu sekiz alandan geçer, iki bossu yener, sonuç ekranını görür ve tekrar başlayabilir. |
| [6. Görsel ve ses üretimi, denge ve performans](#asama06) | T61–T80 | Karakterler, çevre, sesler ve arayüz tamamlanır. Normal ayarlarda oynanış ve performans ölçülür. |
| [7. Oyuncu testleri ve teslim adayı](#asama07) | T81–T94 | Yeni bir oyuncu yardım almadan asa kurar. Aynı Windows paketi tek başına ve birlikte bitirilebilir. |
| [8. Gönderim, doğrulama ve arşiv](#asama08) | T95–T99 | Ekip gönderimi doğrular ve çalışan sürümle kaynaklarını erişilebilir bir arşivde saklar. |

<a id="ortak"></a>
## 2. Üç sohbet için ortak çalışma düzeni

| Bilgi | Nerede tutulur? | Kim günceller? |
|---|---|---|
| İş sırası, önkoşullar, kabul kontrolleri | `docs/SpellCraft-v0.5.md` | Aşama sonunda bir kişi ilgili kutuları topluca işaretler. |
| Kim neyi yapıyor, hangi dosya açık, hangi kontrol geçti? | Tek ortak pano veya sabitlenmiş Discord başlığı | İşi alan kişi kendi kartını günceller. |
| Autoload, sinyal, RPC, sahne ve iskelet adları | [`docs/contracts.md`](contracts.md) | Ortak adı değiştiren kişi kodla birlikte günceller. |

### İlişkili işleri tek kartta toplayın

Discord, Trello veya GitHub Projects içinden ekibin zaten kullandığı **bir yeri** seçin. Tüm listeyi kopyalamayın. Yalnızca ele aldığınız işler için kart açın. Yeni sohbete güncel planı, sözleşmeyi, ilgili kartı ve dosyaları verin. Kart üzerindeki son kontrol sonucu, aşama kapanana kadar plandaki boş kutudan daha günceldir.

**Kart örneği** · `T02 + T07 | Deniz | Hareket | move_math.gd, player.tscn | T02 geçti · T07 için T04 bekleniyor`  
İsim ve durum örnektir. Durum için **Açık → Üzerinde çalışılıyor → Kontrol → Bitti** yeterli. Bekleyen işte eksik görev numarasını yazın. İki kişinin aynı dosyayı seçtiğini fark ederseniz ikinci kişi bağımsız bir parçaya geçsin.

| Tek kartta izlenebilecek işler | Kart içindeki sıra |
|---|---|
| T02 + T07 · Oyuncu hareketi | Hesabı ve dört testi bitir. T04 tamamlanınca oyuncuya bağla. T04 beklenirken T02’nin sonucu görünür kalsın. |
| T81–T86 · Test ve düzeltme | T80’den sonra T81 → T84, T82 → T85 ve T83 → T86 ayrı ayrı ilerler. Üç sonucun ardından T87’ye geç. |
| T94–T99 · Teslim | T92 ve T93 bittikten sonra T94’ü kapat. T95 ve T96 birlikte ilerleyebilir. İkisi de geçince T97 → T98 → T99 sırasını uygula. |

Bir kart birden çok görev içerebilir. Her görevin kendi önkoşulu ve kontrolü geçerlidir. Her küçük iş için ayrı dal açmanız, inceleme istemeniz veya devir mesajı yazmanız gerekmez. İlişkili değişiklikler aynı dalda birleşebilir. Kod veya varlık ana sürüme girdiğinde ve kontroller geçtiğinde kartı **Bitti** olarak işaretleyin. Test ve teslim işlerinde sonucu gösteren tek kayıt yeterlidir.

### İki ortak alan için son kontrol

Üçünüz de kod, model, animasyon ve arayüz işlerini alabilirsiniz. T00’da aşağıdaki iki alanın her biri için birer kişi belirleyin. Bu kişiler ilgili ortak yapıda değişiklik olduğunda uyumu kontrol eder ve çelişkiyi çözer. İşi kimin üreteceği serbesttir. Devir gerektiğinde panodaki ismi değiştirin.

| Alan | İlgili işler | Son kontrol |
|---|---|---|
| 3B model, ortak iskelet ve animasyon | T03, T06, T09, T13, T16, T23, T27, T29, T43, T61–T62 | Aynı iskelete yeniden aktarınca el, sopa, kemik eksenleri ve eski klipler korunuyor mu? |
| Ağ çekirdeği | T05, T11, T18, T28, T49, T66 | İki cihaz aynı RPC adını, düğüm yolunu ve olay kimliğini kullanıyor mu? Hasar veya ödül iki kez uygulanıyor mu? |

Bir `.blend` veya `.glb` dosyasını aynı anda tek kişi düzenlesin. Paralel sahne işlerinde ayrı alt sahneler kullanın. Örneğin T44 ve T45 ayrı dosyalarda gelişir, T49’da birleşir. Ortak sözleşme değişirse bu adları kullanan dosyaları da birlikte düzeltin. Yalnızca etkilenen alanın son kontrolünü isteyin.

**Panoya sabitlenecek ilk kayıt**  
`Depo / ana dal / son çalışan sürüm / Godot ve Blender sürümleri / iskelet kontrolü / ağ kontrolü / teslim koşulları`

**Aşama kapanışı** · Bir kişi panodaki doğrulanmış görevleri plana topluca işler, geçen sürümü panoya yazar ve açık kalan işleri orada bırakır. Yeni bir çalışma kopyası açan ekip üyesi güncel panoyu ve son sözleşmeyi birlikte alır.

## 3. Üretim listesi

- **Önce** satırındaki görevlerin tümü bitince iş alınabilir. Örneğin T07 için hem T02 hem T04 tamamlanmalı.
- **Kontrol** satırındaki sonucu doğrulayınca kartı güncelleyin. Kutular aşama sonunda topluca işaretlenir. Test başarısızsa ilgili işi açık bırakın. Bağımsız görevler devam edebilir.
- **Paralel çalışma** notları örnek iş paylaşımı sunar. Herkes bir sonraki seçiminde farklı bir alana geçebilir.

<a id="asama01"></a>
### Aşama 1 · Proje, ilk kod ve çırak modeli

**Paralel çalışma** · T00’dan sonra T01, T02 ve T03’ü paylaşın. T03 biter bitmez sopa modeline (T06) geçilebilir. T02 ve T04 tamamlanınca hareketi oyuncuya bağlayın (T07).

- [ ] **T00 · Ortak başlangıç**  ·  Birlikte başlayın  
  Mevcut projeyi, jam duyurusunu ve varlık kullanım koşullarını kontrol edin. Ortak depoda bu planı ve `contracts.md` dosyasını `docs/` altına koyun. Mevcut adları teknik sözleşmeyle karşılaştırın. Tek panoyu seçin, iki son kontrol sorumlusunu ve sürümleri kaydedin.  
  *Kontrol* · Üç kişi aynı depo sürümünü, panoyu ve sözleşmeyi görüyor. İki kontrol sorumlusu belli. T01, T02 ve T03 birbirini beklemeden alınabiliyor.

- [ ] **T01 · Godot projesini aç**  ·  Önce T00  
  Godot 4 ve GDScript ile `game/project.godot`, `main/main.tscn`, Git dışlamaları ve aşağıdaki giriş eylemlerini kur. Boş ana sahnede geçici başlık göster.  
  *Kontrol* · İkinci bir kopyada proje hatasız açılıyor. F5 başlığı gösteriyor.

- [ ] **T02 · İlk kodu yaz**  ·  Önce T00  
  İlk dosya `game/actors/move_math.gd`. `planar_velocity(input: Vector2, speed: float) -> Vector3` işlevi girdinin boyunu 1 ile sınırlar ve XZ düzlemine taşır. Kameradan ve ağdan bağımsız tut. `tests/move_test.gd` içine dört örnek yaz.  
  *Kontrol* · Hız 5 iken boş girdi 0, sağ 5, sağ + ileri toplam 5, yarım sağ 2,5 m/sn verir. Y hızı sıfır.

- [ ] **T03 · İlk modeli yap**  ·  Önce T00  
  Blender’da `art_src/hero/hero_blockout.blend` aç. 1 m referans küpü yanında 1,40 m boyunda, büyük başlı, kısa bacaklı, sevimli ve sakar bir çırak tasarla. Düşük poligonlu chibi siluetini önce düz renklerle dene. Baş, gövde, eller ve botları ayır. Ayak ortası kök, sağ el kavrama noktası olsun. `hero_blockout.glb` çıkar.  
  *Kontrol* · Ön, yan ve yaklaşık 40° üstten bakışta eller gövdeden ayrılıyor. Model 1,40 m, kök zeminde.

- [ ] **T04 · Gri deneme alanı**  ·  Önce T01  
  `lab/arena_lab.tscn` içine 16 × 12 m zemin, dört sınır, dört doğuş noktası, ışık ve 1 m ölçek işareti koy. Aynı eğim ve benzer kadrajla ortografik kamera ile 25°–35° görüş açılı perspektifi karşılaştır. İki basit gövde ve yukarıdan hedef halkasına düşen bir küp kullan. Henüz Yağmur rününü yazman gerekmez.  
  *Kontrol* · Dört doğuş noktası açık. İki görüntüde de ön ve arka hedefi ayırmayı, düşüş yüksekliğini ve kenarlarda hedef seçmeyi dene. Tercih edilen görüntüyü, kamera değerlerini ve seçim nedenini T04 kartına ekle. T07’de gerçek nişanla doğrula.

- [ ] **T05 · İlk bağlantı kodu**  ·  Önce T01  
  `net/session.gd` betiğini `NetSession` adıyla Autoload’a ekle. Çevrimdışı başlat, ENet oturumu aç, IP ile katıl ve ayrıl akışlarını kur. Ayrı `lab/net_lab.tscn` içinde bağlantı durumunu ve oyuncu kimliklerini göster.  
  *Kontrol* · İki yerel süreç farklı kimlik görüyor. Başarısız bağlantıdan sonra tekrar denenebiliyor.

- [ ] **T06 · İlk eşya ve tutuş**  ·  Önce T03  
  `staff_base.blend` içinde yaklaşık 1,15 m yamuk ahşap sopa yap. Kavrama noktası başlangıç olsun. Uca `Tip` işareti ekle. Çırağın elinde dene ve ayrı GLB çıkar.  
  *Kontrol* · Sopa avuçtan geçiyor, yüzü kapatmıyor ve uç parçası bağımsız değişebiliyor.

- [ ] **T07 · Oyuncu hareketi ve nişan**  ·  Önce T02 + T04  
  `actors/player.tscn` içinde CharacterBody3D, kapsül ve `Visual` düğümü oluştur. Kamera eksenlerini zemine izdüşür. T02’yi kullan, fare ışınını zeminle kesiştir ve gövdeyi oraya çevir.  
  *Kontrol* · W ekranda yukarı gider. Çapraz hız artmaz. Oyuncu duvardan geçmez. T04’te seçilen kamerayla hem merkezde hem köşelerde nişan işareti imlecin altındaki zemine oturur.

- [ ] **T08 · Can ve deneme kuklası**  ·  Önce T01  
  `combat/health.gd` ile hasarı, can sınırını ve tek seferlik ölüm olayını kur. `lab/dummy.tscn` içinde 100 canlı kukla ve sıfırlama düğmesi yap.  
  *Kontrol* · Dört kez 25 hasar tek ölüm verir. Fazla hasar canı negatife indirmez. Sıfırlama 100’e getirir.

- [ ] **T09 · İlk oyun içi görünüm**  ·  Önce T01 + T06  
  `art/hero/hero_view.tscn` içine çırak ile sopayı bağla. GLB kökünü bozmadan el yuvasını ve ileri yönü ayarla. Ana karakter sahnesine dokunmadan ayrı sahnede bak. `Grip` ve `Tip` adlarını sözleşmeyle karşılaştır.  
  *Kontrol* · Godot ölçüsü referansla eşleşiyor. Sopa dönüşte elden kopmuyor. Model ters bakmıyor.

- [ ] **T10 · İlk parçaları birleştir**  ·  Önce T05 + T07 + T08 + T09  
  Oyuncu, çırak görünümü ve kuklayı arenaya yerleştir. Ana sahneden arena ve bağlantı denemesine yol aç. Temiz kopyada çalıştır.  
  *Kontrol* · Bir pencerede çırak yürüyor. İki pencerede bağlantı kuruluyor. Ağ üzerinden hareketi T11’de sınayın.

[Aşamalara dön](#asamalar) · [Sonraki aşama](#asama02) · [Üretim notları](#uretim) · [Test ve kapsam](#test)

<a id="asama02"></a>
### Aşama 2 · İki oyunculu ilk dövüş

**Paralel çalışma** · T10’dan sonra ağda hareketi (T11) ve ilk vuruşu (T12) ayrı ayrı geliştirin. İskelet (T13) için T09, ilk Windows paketi (T19) için T01 yeterli. T20’de parçaları birlikte sınayın.

- [ ] **T11 · Ağda hareketi göster**  ·  Önce T10  
  `net/match_sync.gd` betiğini `/root/Main/MatchSync` düğümüne bağla. Oyuncuları kimliklerine göre doğur. Her istemci kendi girdisini yollar. Host hareketi uygular ve konumu dağıtır. Yalnız yerel oyuncunun kamerasını aç.  
  *Kontrol* · İki pencerede aynı iki oyuncu var. Kimse diğerinin karakterini yönetemiyor.

- [ ] **T12 · İlk gerçek vuruş**  ·  Önce T10  
  `combat/attack_runner.gd` içinde sopanın ön yayını, hazırlığını, isabet anını ve toparlanmasını yaz. Her saldırıya benzersiz kimlik ver. Önce kukla üzerinde dene.  
  *Kontrol* · Bir savuruş aynı kukladan yalnızca 10 can götürüyor. Arkadaki kukla hasar almıyor.

- [ ] **T13 · Ortak iskelet**  ·  Önce T09  
  Çırağın onaylı oranlarını koru. `hero.blend` içinde kalça, omurga, baş, kollar, bacaklar ve sağ el kemiğini kur. Ağırlıkları boya. Sopa ayrı kalsın. Sağ el kemiği ve bağlantı adlarını sözleşmeyle karşılaştır.  
  *Kontrol* · Diz ve dirsek bükülüyor. Baş ezilmiyor. Sağ el dönerken kavrama korunuyor.

- [ ] **T14 · Atılma ve hareket sınırları**  ·  Önce T11  
  Kısa atılma, bekleme süresi ve hasar almama aralığını host üzerinde uygula. Hareket yoksa bakış yönünü kullan. Menüde girdiyi kes.  
  *Kontrol* · Arka arkaya tuş basmak bekleme süresini aşmıyor. Atılma duvarı geçmiyor.

- [ ] **T15 · İlk düşman**  ·  Önce T12  
  `enemies/infantry.tscn` içinde geçici gövdeyle en yakın canlıyı seç, yaklaş, hazırlık göster, vur ve toparlan. Kararı host versin. Komşu düşmanlara hafif ayrılma uygula.  
  *Kontrol* · Üç piyade tek noktaya yığılmıyor. Hazırlık sırasında menzilden çıkınca hasar gelmiyor.

- [ ] **T16 · İlk animasyonlar**  ·  Önce T12 + T13  
  `idle`, `run`, `staff_hit` kliplerini yerinde üret. Sağ eli sopaya bağla. Animasyonları `hero_view.tscn` üzerinden çalıştır.  
  *Kontrol* · Koşu döngüsü sıçramıyor. Sopa temas pozu belirlenen isabet anına denk geliyor.

- [ ] **T17 · Vuruş hissi**  ·  Önce T12  
  `fx/hit_view.tscn` ile kısa parlama, kıymık, temas sesi ve yerel kamera tepkisi ekle. Hazırlık uyarısını ayrı ses ve şekille göster.  
  *Kontrol* · İsabet ve ıskalama gözle ve sesle ayrılıyor. Efekt oyun saatini durdurmuyor.

- [ ] **T18 · Dövüşü eşitle**  ·  Önce T11 + T15  
  Host saldırı isteğini doğrulasın. Düşman doğuşunu, ölümünü, canını ve saldırı sonucunu tüm oyunculara dağıt. Aynı saldırıyı ikinci kez işleme.  
  *Kontrol* · İki oyuncu son darbeyi aynı anda vurduğunda tek ölüm olayı var. Ortak can değeri her iki ekranda aynı.

- [ ] **T19 · İlk Windows paketi**  ·  Önce T01  
  Uygun dışa aktarma şablonunu yükle. Windows ayarını ve paketleme yolunu kur. Deneme sürümünü proje dışına çıkar.  
  *Kontrol* · Godot kurulu olmayan ikinci bilgisayarda paket açılıyor. Eksik dosya uyarısı yok.

- [ ] **T20 · İlk ortak dövüş testi**  ·  Önce T14 + T16 + T17 + T18 + T19  
  Animasyon, isabet ve düşman sahnelerini bağla. Yeni paket al. İki bilgisayarda üç kez aynı arenayı başlat, birlikte piyade yen ve ayrıl.  
  *Kontrol* · Üç denemede de hareket, vuruş ve ölüm eşleşiyor. Başarısız sonuçta T11 ve T18’i yeniden kontrol et.

[Aşamalara dön](#asamalar) · [Sonraki aşama](#asama03) · [Üretim notları](#uretim) · [Test ve kapsam](#test)

<a id="asama03"></a>
### Aşama 3 · İlk rün ve iki asa

**Paralel çalışma** · T12’den sonra rün verisini (T21), T18’den sonra dalgaları (T22), T16’dan sonra silah uçlarını (T23) hazırlayın. Bu işler birbirini beklemez. T30’da bütün döngüyü oynayın.

- [ ] **T21 · Rün verisini kur**  ·  Önce T12  
  `runes/rune_data.gd` ve `runes/staff.gd` içinde kimlik, yuva, element, silah ve iki açıklamayı tanımla. Dört elementin adını, Kılıç, Büyü asası ve Çember kayıtlarını oluştur. Element etkileri T41’de bağlanacak. İki asa için ayrı yuva dizisi kullan.  
  *Kontrol* · Yanlış kademe reddediliyor. Zorunlu yuvalardan biri boşken sadece sopa çalışıyor.

- [ ] **T22 · İki dalga ve ödül arası**  ·  Önce T18  
  `world/encounter.gd` ile giriş, kapat, düşman doğur, son ölümü bekle, ödül ver, hazır ol ve tekrar başlat akışını kur. Şimdilik iki ve dört piyade kullan.  
  *Kontrol* · Ölü düşmanın kaydı temizleniyor. İkinci dalga bir kez başlıyor. Ödül arasında düşman saldırısı yok.

- [ ] **T23 · İki silah silueti**  ·  Önce T16  
  Ortak sap için kısa ve geniş bir kılıç başlığı ile halkalı büyü başlığı üret. `sword_head.glb` ve `mage_head.glb` olarak ayrı çıkar. Element rengini değişebilir tut.  
  *Kontrol* · İki uç aynı yuvaya oturuyor. Uzak kamerada renksizken bile ayrılıyor.

- [ ] **T24 · Kılıç ve büyü saldırıları**  ·  Önce T12 + T21  
  Önce üç vuruşluk yakın kombo, ardından menzilli tek mermi yap. Mana harcama, yenilenme ve yetersiz mana geri bildirimini ekle. Çember için kılıçta 360° kesik, büyüde delici top uygula.  
  *Kontrol* · Aynı Çember rünü silah değişince farklı çalışıyor. Delici top her düşmana bir kez vuruyor.

- [ ] **T25 · Kişisel rün ve iki asa**  ·  Önce T21 + T22  
  `loot/inventory.gd` içinde her fiziksel rüne ayrı kimlik ver. E ile alma, çıkarma, takma, 1–2 ile değiştirme ve ortak ödülün kişisel kopyalarını uygula. İlk testte rünleri garantili dağıt.  
  *Kontrol* · Bir rün iki yerde görünmüyor. Başkasının ödülü alınamıyor. Boş ikinci asaya geçince sopa var.

- [ ] **T26 · İlk kurulum ekranı**  ·  Önce T21  
  `ui/craft.tscn` içinde etkin asa, beş dallı yuva, diğer asa, kişisel çanta ve sınıfa özel açıklama düğmesi yap. Örnek veri kullan. Seç ve tak işlemi yeterli.  
  *Kontrol* · Kilitli yuva ve eksik zorunlu yuva farklı görünüyor. Yeni oyuncu Çember’i yardım almadan takıyor.

- [ ] **T27 · Silahı görsel olarak değiştir**  ·  Önce T23 + T24  
  Kılıç için üç temas pozu, büyücü için atış ve geri tepme üret. Uçları ve klipleri etkin silaha bağla. Yuva boşsa temel sopayı göster.  
  *Kontrol* · Silah tipini değiştirince doğru uç ve klip seçiliyor. Art arda değişim çift uç bırakmıyor.

- [ ] **T28 · Rünleri ağ ve ekrana bağla**  ·  Önce T20 + T24 + T25 + T26  
  Host toplama, takma, asa değiştirme ve mana işlemlerini doğrulasın. Çanta yalnız sahibine, görünen silah herkese gitsin. Arayüz açıksa saldırı girdisini tüket.  
  *Kontrol* · Çember takıp silah değiştirince iki ekran aynı saldırıyı gösteriyor. Uzak oyuncu başkasının çantasını göremiyor.

- [ ] **T29 · İlk düşman modeli**  ·  Önce T13 + T15  
  Ortak iskelete farklı miğfer, gövde ve kısa silah tak. `infantry.glb` ile yürüme, hazırlanma, vurma ve düşme pozlarını üret. Çarpışmayı düşman sahnesinde koru.  
  *Kontrol* · Çırakla piyade tepeden ayırt ediliyor. Hazırlık pozu hasardan önce okunuyor.

- [ ] **T30 · İlk oynanabilir bölümü kilitle**  ·  Önce T22 + T27 + T28 + T29  
  Sopa → silah ve element seçimi → ilk dalga → Çember’i al ve tak → ikinci dalga → yeniden başlat akışını tek başına ve iki bilgisayarda oyna. Ardından aynı düşman grubunu Çember takılı ve çıkarılmış hâlde birer kez denet. Farkı önceden söyleme.  
  *Kontrol* · Her iki modda da ödül, saldırı ve yeniden başlatma çalışıyor. Aşağıdaki oynanış denemesinde oyuncu farkı kendi sözleriyle anlatıyor ve yeni saldırıyı isteyerek kullanıyor. Sonucu ve sürümü T30 kartına yaz.

#### T30 · Oyuncunun kararını gözle

1. Mümkünse dövüşü geliştirmeyen biri oynasın. İlk vuruşta isabeti anlayıp anlamadığını ve ikinci denemede nerede durduğunu gözle.
2. “Rünü takınca ne değişti?”, “Bir dalga daha oynasan hangi saldırıyı seçerdin, neden?” ve “Hangi vuruş iyi ya da zayıf hissettirdi?” diye sor. Oyuncunun kendi cümlesini kaydet.
3. **Geçiş kararı** · Oyuncu değişikliği fark edip kendi taktiğini kuruyorsa ve vuruşu tatmin edici buluyorsa T31’e geç. Fark okunmuyorsa T24 veya T27’ye, temas zayıfsa T12 veya T17’ye dön. Tek değişkeni düzelt, aynı karşılaşmayı tekrarla. Sonuç belirsizse T30’u açık tut. T30’a bağlı olmayan görevler sürebilir.

**Tek satırlık kayıt** · `Sürüm / seçilen silah / gözlenen hareket / oyuncunun sözü / devam veya düzeltme / yeniden deneme sonucu`

[Aşamalara dön](#asamalar) · [Sonraki aşama](#asama04) · [Üretim notları](#uretim) · [Test ve kapsam](#test)

<a id="asama04"></a>
### Aşama 4 · Rünler, elementler ve düşmanlar

**Paralel çalışma** · T30’dan sonra saldırı biçimlerini (T31), kaldırmayı (T32) ve göstergeleri (T33) paylaşın. T38 bitince temel elementler (T41) açılır. T41’den sonra iki tepki grubunu (T44 ve T45) ayrı dosyalarda geliştirin ve T49’da birleştirin.

#### Silah davranışları, eşyalar ve ekip desteği

- [ ] **T31 · Üç saldırı biçimini bitir**  ·  Önce T30  
  `combat/behaviors/` altında Fırlatma, Çember ve Yağmur’u iki sınıfa bağla. Seçilen noktayı oynanan alan içinde sınırla. Aşağıdaki tablodaki altı sonucu karşılaştır.  
  *Kontrol* · Tek kukla, sıra ve dağınık grup üzerinde her saldırı beklenen hedeflere gidiyor.

- [ ] **T32 · Düşme, kaldırma ve tekrar**  ·  Önce T30  
  Host üzerinde düşmüş oyuncu, yakında E ile 3 saniye kaldırma, uzaklaşınca iptal ve herkes düşünce karşılaşma başına dönüş yap. Karşılaşma başlangıcında envanter görüntüsü al.  
  *Kontrol* · Solo ölümde bekleme yok. İki kişi düşünce dalga sıfırlanıyor. Aynı ödül iki kez alınmıyor.

- [ ] **T33 · Oyun içi göstergeler**  ·  Önce T30  
  `ui/hud.tscn` içine can, mana, iki asa simgesi ve etkin asa vurgusu, iki eşya alanı, takım durumu, kaldırma süresi ve kısa hedef metni koy. Yerel karakterin altına şekilli halka ekle.  
  *Kontrol* · 1280 × 720 ve 1920 × 1080’de hedef ve düşman uyarısı kapanmıyor. Dört oyuncu karışmıyor.

- [ ] **T34 · İsabet etkilerini ekle**  ·  Önce T31  
  `combat/impacts/` içinde Patlama, Kilitlenme ve Çoğalma’yı iki silah için uygula. Ana saldırı, hedef ve nesil bilgisini taşı. İsabet sayacını deneme alanında göster.  
  *Kontrol* · Üç nesil sınırı aşılmıyor. Artçı hasar yeni bir ana saldırı başlatmıyor.

- [ ] **T35 · Devam etkilerini ekle**  ·  Önce T31  
  `combat/followups/` içinde İz, Yankı ve Emme’yi üret. Mini boss yenildiğinde üçüncü güç yuvasını açan koşulu ekle. Test alanında geçici açma düğmesi kullan.  
  *Kontrol* · Yankı yalnızca bir kez oluşuyor. Emme sınırı geçmiyor. İz süresi dolunca siliniyor.

- [ ] **T36 · Rün ikonları ve kart metinleri**  ·  Önce T23 + T26  
  Dört element, iki tip ve dokuz güç için 15 ayırt edilir simge üret. Genel cümleyi ve ilgili silah cümlesini kartta göster. Asa üzerinde hangi yuvanın değişeceğini aydınlat.  
  *Kontrol* · Her kart doğru iki açıklamayı gösteriyor. Simge tek renkte de anlaşılabiliyor.

- [ ] **T37 · Savunma, eşya ve geri bildirim**  ·  Önce T32 + T33  
  E ile kaldırmayı toplamaya göre önceliklendir. Q ve F için can ve mana iksirlerini, ardından tek vuruşluk kalkan ile pasif tılsımı bağla. Düşme ve kalkma pozlarını ekle.  
  *Kontrol* · Yerdeki arkadaşın yanında rün toplamak kaldırmayı kesmiyor. İksir bir kez tüketiliyor.

- [ ] **T38 · Saldırı zincirini birleştir**  ·  Önce T31 + T34 + T35  
  Davranış → isabet → etki → devam akışını tek saldırı kimliğiyle koştur. İki sınıf × dokuz rün için seçilebilir deneme düzeni yap. Kopya, Yankı, İz ve Emme sayaçlarını kaydet.  
  *Kontrol* · 18 tekil davranış ve en az üç birleşik saldırı beklendiği gibi. Mermi ve alan sayısı savaş bitince önceki seviyeye dönüyor.

- [ ] **T39 · Envanteri tamamla**  ·  Önce T28 + T36  
  Karakter görünümünü, iki asa arasında fiziksel taşıma ve yanlış yuva uyarılarını bağla. Solo açıkken zamanı yavaşlat, ortak oyunda akışı koru. Kapanış, ölüm ve çıkışta zamanı geri yükle.  
  *Kontrol* · Tab açıkken istemeden vuruş yok. Solo kapatınca hız normal. Ağdaki diğer kişi yavaşlamıyor.

- [ ] **T40 · Üç ve dört oyuncuyu dene**  ·  Önce T37 + T38 + T39  
  Önce üçünüz bağlanın. Dördüncü süreçle kapasiteyi sınayın. Ardından mümkünse dışarıdan dördüncü oyuncuyla farklı cihazlarda tekrar edin. Çoğalma ve Yankı kullanırken kaldırma ile sıfırlamayı dene.  
  *Kontrol* · Test edilen süreç ve fiziksel cihaz sayısı ayrı yazıldı. 2 kişilik temel akış tekrarlanıyor. 4 kişilik sonuç ve gerekiyorsa kapsam kararı kayıtlı.

#### Element tepkileri ve düşman çeşitleri

- [ ] **T41 · Temel elementleri yaz**  ·  Önce T38  
  `combat/status_effects.gd` içinde Ateş, Su, Toprak ve Hava için uygulama, yenileme, süre sonu ve arındırma işlemlerini kur. Aynı hedefte etkin elementi görünür yap.  
  *Kontrol* · Etki sonlandığında hız ve kontrol eski hâline dönüyor. Ölü hedefte çalışan zamanlayıcı kalmıyor.

- [ ] **T42 · Sapancı davranışı**  ·  Önce T29 + T30  
  Piyadeden ayrı `enemies/slinger.tscn` oluştur. Mesafe koru, taşı hazırla, hedef yönünü sabitle ve taşı fırlat. İlk denemede geçici model kullan.  
  *Kontrol* · Yaklaşınca geri gider. Atıştan önce yön okunur. Oyuncu yana kaçabilir.

- [ ] **T43 · İki düşman çeşidi modelle**  ·  Önce T29  
  Önce sapan ve başlık, sonra kalkan ve ağır omuzluk üret. Aynı iskelette atış ve blok pozlarını hazırla. Kalkanın ön yüzünü belirgin yap.  
  *Kontrol* · Üç düşman da siluetinden tanınıyor. Kalkanın yönü saldırı anında açık.

- [ ] **T44 · Ateşin üç tepkisi**  ·  Önce T41  
  Ayrı bir `fire_pairs.gd` dosyasında Ateş + Su, Ateş + Toprak ve Ateş + Hava çiftlerini uygula. İki geliş sırasını tek tabloya bağla. Yanma söndürme, lav ve yayılmayı ayrı olaylar yap.  
  *Kontrol* · Üç çift iki sırada da aynı sonucu veriyor. Yayılan ateş kendiliğinden sonsuz tepki üretmiyor.

- [ ] **T45 · Kalan üç tepki**  ·  Önce T41  
  Ayrı bir `other_pairs.gd` dosyasında Su + Toprak, Su + Hava ve Toprak + Hava çiftlerini ekle. Çamur, buz ve kısa toz bulutunu kur. Dost hasarını kapalı tut.  
  *Kontrol* · Üç çift ters sırada da çalışıyor. Toz bitince görüş geri geliyor. Arkadaşın canı azalmıyor.

- [ ] **T46 · Kalkanlı davranışı**  ·  Önce T42  
  `enemies/shield_guard.tscn` içinde ön yönden blok, yavaş dönüş, atak öncesi açıklık ve arkadan normal hasar uygula. Sapancı ve Piyade ile aynı odada dene.  
  *Kontrol* · Önden normal vuruş engelleniyor. Arkadan ve uygun alan saldırısıyla hasar verilebiliyor.

- [ ] **T47 · Düşmanları dalgalara bağla**  ·  Önce T43 + T46  
  Üç modeli, saldırı pozlarını ve doğuş işaretlerini birleştir. Dalga sayılarını oyuncu sayısına göre hesapla. Dar kapılarda birikmeyi sınırla.  
  *Kontrol* · Her düşman tipi en az bir kez geliyor. Düşman doğrudan oyuncunun üzerinde doğmuyor. Son ölünce kapı açılıyor.

- [ ] **T48 · Element efektlerini hazırla**  ·  Önce T36 + T41  
  Önce dört temel isabeti, sonra buhar, lav, alev yayılması, çamur, buz ve toz efektlerini oluştur. Renklere ek olarak şekil ve ses kullan. Ekip arkadaşlarının efektlerine düşük yoğunluk seçeneği ekle.  
  *Kontrol* · Altı tepki sessiz oyunda ayrılıyor. Düşman hazırlık işareti oyuncu efektlerinin altında kaybolmuyor.

- [ ] **T49 · Tepkileri ağa ve görsellere bağla**  ·  Önce T40 + T44 + T45 + T48  
  İki tepki dosyasını T41’e bağla. Host tepkiyi bir kez seçsin. Hedef, konum, süre ve olay kimliğini yayınla. Solo iki asadan ve iki farklı oyuncudan gelen isabetleri aynı kurala bağla.  
  *Kontrol* · Altı çift × iki sıra hem solo hem iki oyuncuda deneniyor. Her olay her ekranda bir kez görülüyor.

- [ ] **T50 · Kalabalık karşılaşmayı doğrula**  ·  Önce T47 + T49  
  Piyade, Sapancı ve Kalkanlı karışık iki dalga kur. Bir oyuncu Çember + Çoğalma, diğeri Yağmur + İz kullansın. Altı tepkiyi ve dört kişilik hedefin durumunu kaydet.  
  *Kontrol* · Savaş sonunda artık hasar veya takılı düşman yok. İstemciler aynı bölüme geçiyor. Ağ kapasitesi için karar yazıldı.

[Aşamalara dön](#asamalar) · [Sonraki aşama](#asama05) · [Üretim notları](#uretim) · [Test ve kapsam](#test)

<a id="asama05"></a>
### Aşama 5 · Köyden finale ilk tam tur

**Paralel çalışma** · Çevre seti (T53) için T10 yeterli. T47’den sonra bölüm akışı (T51) ve Koçbaşı (T52) paralel ilerleyebilir. T60’ta geçici görsellerle bile olsa tüm oyunu baştan sona sınayın.

- [ ] **T51 · Bölüm sırasını kur**  ·  Önce T30 + T47  
  `world/run_flow.gd` içinde sekiz bölümün sırasını, başlangıç konumlarını, kapılarını, kontrol noktalarını ve ödül koşullarını veri olarak tanımla. Bir odayı yeniden kullanarak tüm geçişleri dene.  
  *Kontrol* · İlk yedi çıkış doğru bölüme götürüyor. Son çıkış sonuç ekranına gidiyor. Geri başlatma yanlış ödül açmıyor.

- [ ] **T52 · Koçbaşı prototipi**  ·  Önce T47  
  Kalkanlı gövdesini büyüt. `bosses/ram.tscn` içinde hedefe dön, çizgiyle uyar, düz hücum et, duvarda sendele ve yere vur. Canı bitince ortak ödül olayı üret.  
  *Kontrol* · Yana kaçınca hücum ıskalıyor. Duvarda kısa saldırı fırsatı var. Ödül olayı bir kez çıkıyor.

- [ ] **T53 · İlk çevre seti**  ·  Önce T10  
  Önce 2 × 2 m zemin, ardından 2 m duvar, köşe, kapı, kaya ve kırık sütun modelle. Birleşim köklerini ızgaraya oturt. `art/environment/kit.tscn` içinde diz.  
  *Kontrol* · İki zemin arasında boşluk yok. Kapıdan iki oyuncu geçiyor. Ön duvar oyuncuyu örtmüyor.

- [ ] **T54 · Öğretici alanlarını diz**  ·  Önce T51  
  Köy girişi, pazar ve kale meydanını basit bloklarla kur. Sopa için bir düşman, ilk seçim, iki dalga, Çember ve ikinci asa için garantili malzeme yerleştir.  
  *Kontrol* · Yeni kişi ilk 5 dakikada saldırı biçimini değiştiriyor. 8. dakika civarında ikinci asa kurulabiliyor.

- [ ] **T55 · Taş Muhafız prototipi**  ·  Önce T50 + T52  
  `bosses/stone_guardian.tscn` içinde alan darbesi, sınırlı asker çağırma, zırh kırılması ve ölümü kur. Önce geçici iri gövde kullan. Çamur avantaj sağlasın.  
  *Kontrol* · Hem yalnızca kılıç kullanan hem de yalnızca büyü kullanan oyuncu bossu yenebiliyor. Ölümde kalan çağrılar, saldırılar ve uyarılar temizleniyor.

- [ ] **T56 · Toprak bölgesini yerleştir**  ·  Önce T53  
  Sınır yolu, taş ocağı, karakol, kamp ve kapı avlusunu modüler parçalarla kur. Doğuş noktalarını, çıkışları ve boss için kaçış alanlarını işaretle.  
  *Kontrol* · Kamera sınırları aşmıyor. Tüm yollar yürünebilir. Boss arenasında kaçılabilecek boşluk var.

- [ ] **T57 · Karşılaşmaları ve ödülleri dağıt**  ·  Önce T51 + T54 + T56  
  Her alana aşağıdaki akıştan bir karşılaşma bağla. İkinci asaya uyumlu tip ve element ver. Mini boss ödülü üçüncü güç yuvasını açıp kullanılabilir devam rünü versin.  
  *Kontrol* · Rastgele ödüller elverişsiz gelse bile iki asa ve üç güç kademesi kullanılabiliyor. Kamp hazır olunca geçiliyor.

- [ ] **T58 · İki bossu ve sonuç akışını bağla**  ·  Önce T51 + T52 + T55  
  Koçbaşı’nı karakola, Taş Muhafız’ı son avluya bağla. Yenilgi, savaş başına dönme, ortak asa parçası, zafer ve tekrar oynama olaylarını host yönetsin.  
  *Kontrol* · Boss yarıda bırakılıp tekrar başlandığında eski zırh ve yardımcılar kalmıyor. Her kişi bir parça alıyor.

- [ ] **T59 · Menüleri bağla**  ·  Önce T20 + T33  
  Başlat, tek oyuncu, oda kur, IP ile katıl, lobi, hazır, ayarlar, ayrıl ve sonuç ekranlarını yap. Hatalı adres, dolu oda ve kopuş mesajlarını ekle.  
  *Kontrol* · Klavye ve fareyle menüden oyuna girilip geri dönülüyor. Host ayrılırsa diğerleri açıklamayla menüye dönüyor.

- [ ] **T60 · İlk tam turu oyna**  ·  Önce T57 + T58 + T59  
  Sekiz alanı, iki bossu ve menüleri birleştir. Önce kısa dalga ayarıyla solo, sonra iki oyuncuyla açılıştan zafere kadar koş. Her alana giriş ve çıkış zamanını yaz.  
  *Kontrol* · Geliştirici tuşu olmadan ana menüye dönülüyor. İkinci tur açılabiliyor. Geçen sürüm kaydedildi.

[Aşamalara dön](#asamalar) · [Sonraki aşama](#asama06) · [Üretim notları](#uretim) · [Test ve kapsam](#test)

<a id="asama06"></a>
### Aşama 6 · Görsel ve ses üretimi, denge ve performans

**Paralel çalışma** · T60’tan sonra iki bossun görünümünü (T61 ve T62) ve köyü (T63) paylaşın. T70’teki tam turun sonuçlarına göre hasarı (T71), dalgaları (T72) ve ekran okunabilirliğini (T73) ayrı ayrı düzenleyin.

#### Modeller, sahneler, ses ve bağlantı

- [ ] **T61 · Koçbaşı görünümü**  ·  Önce T52 + T60  
  Kalkanlı iskeletini koruyarak boynuzlu başlık ve geniş ön zırh tak. Hazırlık, hücum, çarpma ve sersemleme pozlarını üret. Uyarı çizgisiyle hizala.  
  *Kontrol* · Hücum yönü hareketten önce okunuyor. Duvara çarptığında savunmasız olduğu anlaşılıyor.

- [ ] **T62 · Taş Muhafız modeli**  ·  Önce T55 + T60  
  Önce ayak ve gövde, sonra iki ağır kol, çekirdek ve çıkarılabilir zırh parçalarını modelle. Yumruk, çağırma, kırılma ve çöküş pozlarını hazırla.  
  *Kontrol* · Zırh kalkınca çekirdek görünüyor. Yumruğun temas alanı uyarıyla örtüşüyor.

- [ ] **T63 · Köyü giydir**  ·  Önce T60  
  Modüler zemine renkli çatı, pazar tezgâhı, bayrak ve kırık saray kapısı ekle. Giriş ile çıkışa ayrı görsel işaret koy. Görünmeyen dekor çarpışmalarını temizle.  
  *Kontrol* · Eğitimde ilerleme yönü metin olmadan bulunuyor. Tezgâh arkasında karakter kaybolmuyor.

- [ ] **T64 · Boss aşamalarını son hâline getir**  ·  Önce T61 + T62  
  Koçbaşı’nın toparlanmasını ve Taş Muhafız’ın üç evresini animasyonlara bağla. Zırh çatlarken ses, şekil ve can çubuğunda değişim göster.  
  *Kontrol* · Can eşiği aynı karede aşılsa da evre olayı tekrarlamıyor. İstemciler aynı evreyi görüyor.

- [ ] **T65 · Toprak bölgesini giydir**  ·  Önce T56 + T60  
  Sınır yolundan avluya kadar taş, oyuk, kırık heykel ve sarı sancakla yön ver. Kampı aydınlık bırak. Zemin işaretlerini saldırı uyarılarından ayır.  
  *Kontrol* · Yeni bir oyuncu sonraki kapıyı buluyor. Önemli çatışma alanı yüksek dekor altında kalmıyor.

- [ ] **T66 · Ağdaki zor durumlar**  ·  Önce T40 + T60  
  Yükleme onayı gelmeden dalgayı başlatma. Geç katılımı oyun sürerken kapat. Ayrılan oyuncuyu hazır listesinden ve takip hedeflerinden çıkar. İstemci kopuşu ve host kapanmasını ayrı ele al.  
  *Kontrol* · Biri ayrılınca odada kalanlar kapıda kilitlenmiyor. Eski oturumun oyuncuları yeni oyuna taşınmıyor.

- [ ] **T67 · Kısa hikâye ve yönlendirme**  ·  Önce T63 + T65  
  Kırık büyük asa, çırakların ellerindeki sopalar ve alınan ilk parçayı üç kısa görüntüyle anlat. Hareket, saldırı, Tab, asa değişimi ve kaldırmayı ilk gerektiği yerde göster.  
  *Kontrol* · Metni geçen kişi oynayabiliyor. Aynı ipucu tekrar tekrar çıkmıyor. Ortak oyunda herkes aynı anda kontrolü geri alıyor.

- [ ] **T68 · Ses setini yerleştir**  ·  Önce T37 + T64  
  Önce sopa, kesik, büyü, isabet, uyarı ve atılma seslerini, sonra rün, kaldırma, boss, zafer ve menü seslerini bağla. Sakin ve savaş müziğine geçiş ekle. Kaynak ile lisansları kaydet.  
  *Kontrol* · Dört eşzamanlı saldırıda kritik uyarı duyuluyor. Müzik üst üste binmiyor. Ses kapatma çalışıyor.

- [ ] **T69 · Gerçek bağlantıyı dene**  ·  Önce T50 + T66  
  Aynı ağdaki iki makineyi, ardından ekibin kullanacağı uzak bağlantı yöntemini test et. Oyuncu sınırını kanıtlanan kapasiteye göre kaydet. IP girişini ve başarısızlık çözümünü paket yardımına yaz.  
  *Kontrol* · Bağlantı türü ve denenen cihaz sayısı kayıtlı. Bağlanamayan oyuncu tek kişilik oyuna dönebiliyor.

- [ ] **T70 · Normal ayarlarla tam tur**  ·  Önce T64 + T67 + T68 + T69  
  Kısa test dalgalarını kapat. Süreyi köy, sınır, mini boss, kamp ve final olarak kaydet. İlk seçim, ikinci asa, üçüncü güç ve bitiş zamanlarını ölç.  
  *Kontrol* · Baştan sona en az bir normal tur var. 40 dakika hedefine uzaklık, gereksiz beklemeler ve en zor üç nokta kayıtlı.

#### Denge, okunabilirlik ve performans

- [ ] **T71 · Mana ve hasarı ayarla**  ·  Önce T70  
  Kılıç, büyü ve karma oynayan üç kısa koşunun düşman öldürme sürelerini, mana bekleyişini ve alınan hasarı karşılaştır. Bir seferde tek değer değiştir.  
  *Kontrol* · Sadece tek saldırıya mecbur kalınmıyor. Mana bittiğinde oyuncu temel sopayla kendini koruyabiliyor.

- [ ] **T72 · Karşılaşma temposunu ayarla**  ·  Önce T70  
  Kale ve karakol yığılmalarını ayır. Kalkanlı önüne piyade, uzağa Sapancı koy. Kampı herkes hazır olunca bitir. Mini boss sonrası yeni gücü kullanacak normal bir grup bırak.  
  *Kontrol* · İkinci asa ve son rün en az bir normal savaşta denenebiliyor. Süre bekleme kapılarıyla uzatılmıyor.

- [ ] **T73 · Görsel karışıklığı gider**  ·  Önce T70  
  Menzil alanlarını, oyuncu halkalarını ve etkileşim simgelerini dört oyunculu görüntüde kontrol et. Dost parçacıklarını azalt, düşman uyarısını önde tut.  
  *Kontrol* · Alınan ekran görüntüsünde dört kişi, yakın tehdit ve güvenli yön bulunabiliyor.

- [ ] **T74 · Rün birleşimlerini tara**  ·  Önce T71  
  Dört element × iki tip × üç davranış × üç etki × üç devam için 216 tam dizilimi veri testiyle kur. Boş yuva, geçersiz kademe ve tek kopyalı rünü iki asaya takma durumlarını ayrıca dene.  
  *Kontrol* · 216 geçerli dizilim kuruluyor. Geçersizler reddediliyor. Özel etkileşimler ayrıca elle deneniyor.

- [ ] **T75 · Boss ve oyuncu sayısını dengele**  ·  Önce T72  
  Her desteklenen oyuncu sayısında dalgayı, boss canını, çağrılan asker sayısını ve kaldırma fırsatını kontrol et. Aynı anda kaçışsız iki saldırı oluşmasını önle.  
  *Kontrol* · Solo oyuncu takılmadan ilerliyor. Kalabalık oyunda boss anında erimiyor. Can değerleri kayıtlı.

- [ ] **T76 · Erişilebilirlik ve ayarlar**  ·  Önce T73  
  Ses ve müzik seviyesi, ekran modu, sarsıntı azaltma, efekt yoğunluğu ile Türkçe yazı tipi kontrolünü yap. Ayarları yerelde sakla.  
  *Kontrol* · Yeniden açınca ayarlar korunuyor. İ, ı, Ş, ş, Ğ, ğ ve küçük ekran metinleri düzgün.

- [ ] **T77 · En yoğun anı ölç**  ·  Önce T74 + T75  
  Karakolda en yüksek desteklenen oyuncu sayısıyla 60 saniye Çoğalma, Yankı ve alan etkilerini birlikte kullan. Kare süresini, etkin mermiyi, kalıcı alanı ve ağdaki olay sayısını kaydet.  
  *Kontrol* · Aynı makinede önce ve sonra ölçüm var. Tur sonunda sayılar başlangıca dönüyor. Darboğazın kaynağı belli.

- [ ] **T78 · İçerik denetimi**  ·  Önce T76  
  Oyuncu, tüm silahlar, düşmanlar, iki boss, rün kartları, çevre, ses ve menüleri sırayla dolaş. Eksik dosya, geçici düğme, varsayılan malzeme ve okunmayan etiketleri düzelt.  
  *Kontrol* · Normal akışta deneme aracı görünmüyor. Kayıp model, simge veya ses yok.

- [ ] **T79 · Teslim metninin ilk sürümü**  ·  Önce T69 + T76  
  Windows çalıştırma, kontroller, oda kurma, desteklenen oyuncu sayısı, bağlantı sınırları ve bilinen sorunları yaz. Ekip katkılarını, kaynakları, lisansları ve istenen beyanları topla.  
  *Kontrol* · Yeni biri yalnız bu notla oyunu açıp katılabiliyor. Kanıtlanmayan özellik tanıtımda vaat edilmiyor.

- [ ] **T80 · Özellikleri sabitle**  ·  Önce T77 + T78 + T79  
  Son geçen sürümü etiketle. Dört element, altı tepki, dokuz güç, iki silah, iki asa, iki boss ve tam turun durumunu tek tek yaz. Kalan sorunları önem sırasına koy.  
  *Kontrol* · Yapılacak işler yalnız hata düzeltme, test ve teslimden oluşuyor. Her açık sorunun tekrar adımı var.

[Aşamalara dön](#asamalar) · [Sonraki aşama](#asama07) · [Üretim notları](#uretim) · [Test ve kapsam](#test)

<a id="asama07"></a>
### Aşama 7 · Oyuncu testleri ve teslim adayı

**Paralel çalışma** · T80’den sonra oyuncu, ağ ve kurulum testlerini (T81–T83) paylaşın. Düzeltmeleri T87’de birleştirin. T88’de çıkan aynı paketi kullanarak tek kişilik ve ortak oyunu sınayın, tanıtım görüntülerini kaydedin.

#### Oyuncu, ağ ve kurulum testleri

- [ ] **T81 · Sessiz oyuncu testi**  ·  Önce T80  
  Oyunu görmemiş birine paketi ver. İlk beş dakika açıklama yapmadan izle. İlk saldırı, rün takma, ikinci asa, ölüm ve yeniden deneme anlarını kaydet.  
  *Kontrol* · En az bir gerçek deneme ve oyuncunun takıldığı ilk nokta yazılı. Testçi bulunamadıysa bunu açık bırak.

- [ ] **T82 · Ağ ve yeniden başlatma testi**  ·  Önce T80  
  İki cihazda başlayıp ödül sırasında ayrılmayı, herkesi düşürmeyi, boss kapısına birlikte girmeyi ve arka arkaya iki turu dene. Desteklenen en yüksek sayıda tekrarla.  
  *Kontrol* · Kimlik, ödül, mana ve boss evresi tutarlı. Başarısız her durum için adımlar ve sürüm belli.

- [ ] **T83 · Temiz kurulum testi**  ·  Önce T80  
  Yeni klasöre paketi aç. Kayıt dosyası olmayan kullanıcıyla, boşluk ve Türkçe karakter içeren yol üzerinde başlat. Tam ekran, pencere, ses, çıkış ve ikinci açılışı dene.  
  *Kontrol* · Editör ve proje kaynakları olmadan çalışıyor. İkinci açılışta ayarlar okunuyor.

- [ ] **T84 · Anlaşılmayan yerleri düzelt**  ·  Önce T81  
  İlk oyuncunun takıldığı yuvayı, komutu veya kapıyı düzelt. Ekranda aynı anda yalnız gerekli ipucunu göster.  
  *Kontrol* · Aynı adım yeni denemede sözlü yardım olmadan geçiliyor.

- [ ] **T85 · İlerlemeyi durduran ağ hatalarını kapat**  ·  Önce T82  
  Önce çökme ve kopuş, sonra kilitli kapı, çift ödül ve yanlış can değerini düzelt. Hata görülmediyse başarısız bağlantıdan geri dönüşü tekrar dene.  
  *Kontrol* · Her hata ilk görüldüğü koşulda art arda iki kez tekrar denenmiş ve sonuç kaydedilmiş.

- [ ] **T86 · Paket sorunlarını kapat**  ·  Önce T83  
  Eksik içe aktarma, hassas yol adı, hatalı menü ölçeği veya kayıt konumunu düzelt. Çıkış arşivine yalnız gereken dosyaları dahil et.  
  *Kontrol* · Yeni çıkarılmış arşiv temiz ortamda yeniden açılıyor.

- [ ] **T87 · Düzeltmeleri birleştir**  ·  Önce T84 + T85 + T86  
  Değişen sahneleri ana dala al. Kısa kontrol sırasıyla menü, savaş, ödül, ölüm, tekrar ve çıkışı dene.  
  *Kontrol* · Bilinen çökme, veri kaybı veya oyunu bitirmeyi engelleyen açık hata bulunmuyor.

- [ ] **T88 · İlk teslim adayını çıkar**  ·  Önce T87  
  Çalışan değişikliği etiketle, aynı koddan `SpellCraft-Windows-RC1.zip` çıkar. Bilinen küçük kusurları ve ertelenen işleri yaz.  
  *Kontrol* · Ekip aynı arşivden oynuyor. Son çalışan eski sürüm de erişilebilir.

#### Son paketin ve tanıtımın doğrulanması

- [ ] **T89 · Solo tam tur**  ·  Önce T88  
  Arşivden kur. Geliştirici kısayolu olmadan köyden final zaferine kadar oyna. En az bir kez kaybet ve geri dön.  
  *Kontrol* · Her iki boss geçildi. Toplam süre ve ara süreler yazılı. Sonuç ekranından yeni oyun açılıyor.

- [ ] **T90 · Co-op tam tur**  ·  Önce T88  
  Aynı paketi iki ayrı bilgisayarda çalıştır. Farklı element seç, arkadaş kaldır, rün değiştir, bossu yen. İlan edilecek en yüksek sayıyı ayrıca sınayın.  
  *Kontrol* · Ortak ödüller kişisel kopyalar veriyor. Herkes aynı sonuca ulaşıyor. Test edilen bağlantı biçimi kaydedildi.

- [ ] **T91 · Görüntüleri kaydet**  ·  Önce T88  
  Temiz arayüzle sopa dönüşümü, aynı rünün iki silahtaki farkı, iki kişilik element tepkisi ve boss saldırısı görüntülerini al. Teslim koşuluna uygun kısa video ve ekran görüntüleri seç.  
  *Kontrol* · Görüntüler gerçek paketten. Yazılar okunuyor. Kayıtta kişisel bilgi, IP veya test menüsü yok.

- [ ] **T92 · Gerekirse yeni aday çıkar**  ·  Önce T89 + T90  
  Sonuçlarda teslimi engelleyen hata varsa en küçük düzeltmeyi yap ve yeni numaralı aday çıkar. Etkilenen testi ve tam turu tekrarla. Hata yoksa RC1’i koru.  
  *Kontrol* · Teslim edilecek dosyanın sürümü ile son testlerin sürümü aynı.

- [ ] **T93 · Tanıtım ve kaynakları kapat**  ·  Önce T79 + T91 + T92  
  Kapak, kısa açıklama, kontroller, bağlantı notu, desteklenen kişi sayısı, oynanış videosu, ekran görüntüleri ve lisansları T00’daki alanlarla eşleştir.  
  *Kontrol* · Zorunlu alanların hepsi hazır. Görüntüler son oynanışla uyumlu. Gerekirse değişen sahne yeniden kaydedildi.

- [ ] **T94 · Teslim klasörünü dondur**  ·  Önce T92 + T93  
  Son arşivi, sürüm notunu ve tanıtım materyallerini ayrı teslim klasörüne koy. Dosya adını, boyutunu, değişiklik numarasını ve SHA-256 özetini kaydet.  
  *Kontrol* · Teslim için tek bir aday işaretli. Kaynak projeyle karışmıyor. Yedek kopyası var.

[Aşamalara dön](#asamalar) · [Sonraki aşama](#asama08) · [Üretim notları](#uretim) · [Test ve kapsam](#test)

<a id="asama08"></a>
### Aşama 8 · Gönderim, doğrulama ve arşiv

**Paralel çalışma** · T94’ten sonra paketi (T95) ve teslim ekranını (T96) ayrı ayrı kontrol edin. İki kontrol de geçince tek kişi gönderimi yapar. T98’de sunulan kopyayı doğrulayın, T99’da arşivleyin.

- [ ] **T95 · Son paketi yeniden aç**  ·  Önce T94  
  Teslim klasöründen yeni bir dizine çıkar. Başlat, tek oyuncu, oda kur, katıl, ilk rün, tekrar ve çıkış kontrolünü yap.  
  *Kontrol* · Doğru sürüm açılıyor. Çalıştırılabilir dosyayla gereken paket verileri birlikte.

- [ ] **T96 · Teslim ekranını kontrol et**  ·  Önce T94  
  Hesap, ekip adı, teslim adresi, dosya sınırı ve zorunlu beyanları ekip duyurusuyla karşılaştır. Açıklama ile bağlantıları önizle.  
  *Kontrol* · Eksik alan yok. Teslimi yapacak ekip üyesi belli.

- [ ] **T97 · Paketi yükle ve gönder**  ·  Önce T95 + T96  
  Ekibin seçtiği kişi doğrulanmış arşivi ve gereken materyalleri resmi teslim alanına yükler. Gönderimi tamamlar. Teslim alanı kapalıysa engeli kaydeder ve işi açık tutar.  
  *Kontrol* · Platform gönderimi onaylıyor. Gönderim durumu ve varsa onay numarası kayıtlı.

- [ ] **T98 · Sunulan kopyayı doğrula**  ·  Önce T97  
  İzin verilen indirme bağlantısından geri al, özetini karşılaştır, aç ve ilk karşılaşmayı başlat. İndirme sunulmuyorsa platform onayı, dosya adı ve boyutunu kontrol edip bu sınırı yaz.  
  *Kontrol* · Yüklenen sürüm teslim adayıyla uyuşuyor. İndirme ve erişim sorunları giderilmiş.

- [ ] **T99 · Son kontrol ve arşiv**  ·  Önce T98  
  Gönderim durumunu ve T98’deki doğrulama kaydını kontrol et. Kaynak kod, Blender dosyaları, son paket, kayıtlar, lisanslar ve bu planı aynı sürüm adıyla arşivle. Yeni özellik açma.  
  *Kontrol* · Gönderim kanıtı ve çalışan sürüm üç ekip üyesinin erişiminde. Sonraki fikirler ayrı listede.

[Aşamalara dön](#asamalar) · [Üretim notları](#uretim) · [Test ve kapsam](#test)

<a id="uretim"></a>
## 4. Bir işe başlarken bakılacak üretim notları

### Kodun bağlanma sırası

T01 ile T02 paraleldir. T02 bağımsız hesap olarak yazılabilir. Godot içindeki ilk çalıştırma için T01’i alın. Hareket hesabı hız döndürür. Hareketi fizik adımında oyuncu uygular, aynı hız iki kez zamanla çarpılmaz.

| Sıra | Dosya veya klasör | Sınır |
|---|---|---|
| 1 | `game/actors/move_math.gd` → `player.tscn` | Girdi, XZ hareketi, nişan, atılma. Kamera yerel oyuncuyu izler. |
| 2 | `game/net/session.gd` → `match_sync.gd` | Oturum, kimlik, girdi ve doğrulanmış sonuçlar. Solo aynı oyun kurallarını yerelde çalıştırır. |
| 3 | `game/combat/health.gd` → `attack_runner.gd` → `enemies/` | Can, tekil isabet, hasar, düşman kararı ve ölüm. |
| 4 | `game/runes/` → `loot/` → `ui/craft.tscn` | Rün tanımı, fiziksel kopya, yuva, çanta ve kurulum ekranı. |
| 5 | `game/combat/behaviors/` → `impacts/` → `followups/` → `status_effects.gd` | Saldırı biçimi, isabet, devam ve element tepkisi. |
| 6 | `game/world/` → `bosses/` → `main/` | Dalga, güvenli ara, bölüm, boss, zafer ve tekrar. |

**Dosya anlaşması.** `game/` Godot proje köküdür. Görevlerdeki kısa oyun yolları buradan başlar. Özgün Blender kaynakları `art_src/` altında, oyuna giren modeller `game/art/` altında durur. Aynı model için ayrı kopyalar üretmeyin. `.godot/` önbelleğini ve Windows paketlerini kaynak deposuna eklemeyin. Sahne, betik, rün kaynağı ve gerekli içe aktarma ayarlarını birlikte sürümleyin. [Godot sürüm kontrolü kılavuzu](https://docs.godotengine.org/en/stable/tutorials/best_practices/version_control_systems.html)

**Ağ anlaşması.** İstemci hareket, hedef, tuş ve sıra numarası yollar. Host can, mana, konum, düşman, düşen eşya, ödül ve dalgaya karar verir. Aynı saldırıda `saldırı kimliği + hedef kimliği + vuruş sırası` tekrarı ayıklanır. Hareket için sık güncelleme, doğuş, ölüm, rün ve oda geçişi için güvenilir ileti kullanın. Her cihazda aynı ağ düğümü yolunu koruyun. Önce yerel bağlantı, sonra iki ayrı cihaz, ardından uzak ağ deneyin. ENet için UDP erişimi gerekir. [Godot çok oyunculu oyun kılavuzu](https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html)

### Model ve animasyon sırası

| Üretim sırası | Teslim | Sonraki işe geçme ölçütü |
|---|---|---|
| T03 → T06 | Çırak oranları → sade sopa | El ve sap oyun kamerasında ayrılıyor. |
| T09 → T13 → T16 | Godot görünümü → ortak iskelet → duruş, koşu, vuruş | Bir metre ölçüsü, el tutuşu ve yön doğru. |
| T23 → T27 | Kılıç ve büyü başlıkları → kombo ve atış | Ortak sapı sökmeden iki tip arasında geçiliyor. |
| T29 → T43 | Piyade → Sapancı → Kalkanlı | Üç düşman aynı iskeletle farklı okunuyor. |
| T36 → T48 | Rün simgeleri → dört element → altı tepki | Renk kapatıldığında şekiller hâlâ ayrılıyor. |
| T53 → T54 / T56 | Zemin → duvar → köşe → kapı → kaya ve sütun → bölüm yerleşimleri | Geçişler ve görüş açık. |
| T61 / T62 | Koçbaşı ve Taş Muhafız | Hazırlık, temas ve toparlanma animasyonları hasarla uyumlu. |
| T63 / T65 → T67 | Köy ve Toprak dekoru → kırık asa ve zafer parçası | Kalabalıkta bile çıkış ve tehlike görülüyor. |

**Her model için aynı kısa sıra.** Ölçüyü koy → silueti kur → düşük poligonlu parçaları ve renkleri ayır → kök ile tutuşu kontrol et → gerekiyorsa ortak iskelete bağla → GLB çıkar → düzenlenebilir Godot sahnesine yerleştir → son kamerada dönerek dene. Blender’da 1 birim 1 metre. Oyun kökü ayak ortasında, silah kökü avuçta. Oyunda yukarı +Y, karakterin mantıksal ileri yönü −Z. Gerekli yön düzeltmesini görsel alt düğümde bir kez yapın. Modeli ikinci kez içe aktarınca animasyon ve tutuşun korunmasına bakın. [Godot 3B içe aktarma kılavuzu](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html)

<a id="kurallar"></a>
## 5. İşleri aynı şekilde uygulamak için kısa oyun kuralları

**v0.3’ten korunan hedefler** 1–4 oyuncu, iki asa, dört element, altı tepki, iki silah, dokuz güç rünü, iki boss ve yaklaşık 40 dakikalık demo. **v0.4’ten korunan planlama tercihleri** ikinci asayı ve üçüncü güç yuvasını erkene almak, ilk tam turu geçici içerikle oynamak ve kopya sayılarını önce küçük ölçekte denemek. Süreler ve denge sayıları ilk test ayarlarıdır.

### Kontroller ve dövüş

| Girdi | Godot eylemi | Davranış |
|---|---|---|
| WASD / fare | `move_left`, `move_right`, `move_up`, `move_down` / fare konumu | Kamera yönüne göre hareket ve zeminde nişan |
| Sol tık / Boşluk | `attack` / `dash` | Saldırı, ardışık basışla kombo / kısa atılma |
| 1 / 2 | `staff_1` / `staff_2` | İlgili asaya geç |
| Q / F | `item_1` / `item_2` | Eşyayı kullan |
| Tab / E / Esc | `inventory` / `interact` / `pause` | Kurulum / önce kaldır, sonra topla / menü |

- Can 100, mana 100, yenilenme 8/sn. İlk denemede sopa 10 hasar, kılıç 12 / 12 / 20 hasar ve vuruş başına 3 mana, büyü 25 hasar ve 15 mana. Yetersiz manada ücretsiz sopa vuruşu. Atılma 0,18 sn, ilk 0,12 sn korunma, 0,8 sn bekleme. Host süresi esastır.
- Piyade 30, Sapancı 45, Kalkanlı 150, Koçbaşı 500, Taş Muhafız 1500 canla başlar. Düşman sayısını `taban × (0,6 + 0,4 × oyuncu)` sonucunu en yakın tam sayıya yuvarlayarak bul. Boss canını ilk denemede `taban × (1 + 0,6 × (oyuncu − 1))` ile ölçekle. Karşılaşma başında sabitle.
- Muhafız %100–70 arası alan darbesi, %70–35 arası zırh ve asker, %35 altında kırık zırh ve hızlanan saldırılar kullanır. Çamur zırhı kırmayı kolaylaştırır. Bütün elementlerle bitirilebilir.
- Düşen kişi 3 saniye kesintisiz E ile kalkar. Herkes düşerse o karşılaşmanın başlangıcına dönülür. Doğrudan dost hasarı kapalıdır. Can ve mana iksirleri sırasıyla 40 ve 50 verir. Kalkan bir isabeti keser, tılsım azami canı veya manayı artırır.

### Rün uygulama tablosu

**Yuva sırası** element → silah tipi → davranış → etki → devam. İlk ikisi zorunlu. Eksik asayla sopa vurulur. Güçler yalnız kendi kademesine takılır. Aynı fiziksel kopya bir asada bulunur. Son yuva Koçbaşı’ndan sonra açılır. Kart önce kısa cümleyi, istek üzerine silah sonucunu gösterir. Oyuncu kartında hasar sayısı gerekmez.

| Yuva ve rün | Kısa açıklama | Kılıç | Büyü asası |
|---|---|---|---|
| 3 · Fırlatma | Gücün ileri atılır. | Dar, güçlü ön vuruş | Hızlı, uzun menzilli, tek hedefli mermi |
| 3 · Çember | Gücün çember olur. | 360° kesik | Yavaş, büyük, delici top |
| 3 · Yağmur | Gücün gökten iner. | İşaretli alana kılıçlar iner | İşaretli alana element yağar |
| 4 · Patlama | İsabetin gücü taşar. | Art arda kesikler | İlk isabette alan hasarı |
| 4 · Kilitlenme | Gücün rakibe yapışır. | Kanama | Düzenli büyü hasarı |
| 4 · Çoğalma | Gücün isabette çoğalır. | Yakındaki hedeflere mini kılıçlar | Küçük mermilere bölünme |
| 5 · İz | Gücün geride kalır. | Hasar veren savuruş izi | Yerde element alanı |
| 5 · Yankı | Saldırın bir daha duyulur. | Gecikmeli ikinci kesik | Gecikmeli kopya büyü |
| 5 · Emme | Vurdukça tazelenirsin. | Can kazan | Mana kazan |

**Y10 için çalışma kararı.** Fırlatma tek hedefe hızlı ulaşır. Çember sıralı grubu deler. Yağmur uzaktaki alanı gecikmeli vurur. **Çoğalma deneyi.** İlk ayar her isabette 2 kopya, her kopyada üst neslin hasarının %40’ı, en fazla 3 nesil. 100 hasarlı saldırı için tek kopyanın hasarı nesillere göre 40 → 16 → 6,4 olur. Bu, nesil başına %60 azalma demektir. Bir kök saldırı için toplam 14 küçük kopyayı aşma. Yankı ilk saldırıyı bir kez yineler, yeni Yankı veya Çoğalma başlatmaz. İz ve devam eden hasarlar yeni zincir açmaz. Emme bir ana saldırı için bir kez çalışır.

### Element uygulama tablosu

Ateş yakar, Su yavaşlatır, Toprak kısa sersemletir, Hava iter. İlk prototipte hedef üzerinde 3 saniyelik etkileşim penceresi açın. Aynı element süreyi yeniler. Farklı element çifti bir kez sonuç üretir ve işareti tüketir. Her iki sıra da geçerli. Tepkiden doğan görsel veya ek hasar yeni bir tepki başlatmaz.

| İlk veya ikinci | Diğeri | Beklenen sonuç |
|---|---|---|
| Ateş | Su | Yanma söner, kısa buhar çıkar. |
| Ateş | Toprak | Lav alanı oluşur. |
| Ateş | Hava | Alev yakındaki düşmanlara yayılır. |
| Su | Toprak | Çamur güçlü yavaşlatır. |
| Su | Hava | Hedef kısa süre donar. |
| Toprak | Hava | Toz iki tarafın da görüşünü kısa süre azaltır. |

### Demo içindeki oynanış sırası

| Oyun içi dakika | Yer | Öğretilen seçim veya ödül |
|---|---|---|
| 0–2 | Köy girişi | Sopa vuruşu, ilk element ve silah seçimi |
| 2–5 | Pazar | İlk davranış rünü, kurulum ve değişen saldırı |
| 5–8 | Kale meydanı | İlk kalabalık, ikinci tip ve farklı element garantisi |
| 8–12 | Sınır yolu | İkinci asa, element çifti ve etki rünü |
| 12–17 | Taş ocağı | Kalkanlı, arka saldırı, kişisel rün |
| 17–22 | Karakol | Koçbaşı, son yuvanın açılması ve devam rünü |
| 22–30 | Karakol çıkışı | Aynı çevrede tam dizilimle değişen düşman grupları |
| 30–32 | Dinlenme kampı | İksir, kurulum, herkes hazırsa erken çıkış |
| 32–40 | Kapı avlusu | Taş Muhafız, ortak asa parçası ve sonuç |

Karakol çıkışı aynı alanın ikinci karşılaşmasıdır. Sekiz ayrı alan yeterli. Testte süreyi uzatmak için oyuncuyu boşta bekletmeyin.


<a id="test"></a>
## 6. Hangi durumda neyi düzeltmeli?

| Kontrol | Sorun çıkarsa önce yapılacak iş | Sonra |
|---|---|---|
| T20 · İki cihazda dövüş | Aynı sürüm, kimlik, aynı ağ düğümü yolu ve tekil vuruşu denetle. | Ödül senkronuna geçmeden iki cihazda tekrar dene. |
| T30 · İlk oynanabilir bölüm | Tek tip, tek element ve Çember ile ödül → takma → hasar zincirini dene. | Akış çalışırken saldırı hâlâ zayıf hissediliyorsa temas anını veya rünün görünür etkisini değiştirip aynı grupta tekrar dene. |
| T40 / T50 · Oyuncu sayısı | Gecikmeyi, olay tekrarını ve cihaz sayısını ayrı kaydet. | Dört kişi doğrulanmazsa iki kişilik sürümü ayrıca güvenceye al. İlan edilen sınırı ekip kararıyla güncelle. |
| T60 · Tam tur | Son geçen kontrol noktasından başla. Kilit, son düşman, hazır listesi ve ödülü sırayla incele. | Ana menüden yeni turu tekrar oyna. |
| T70 · Oyun süresi | İlk beş dakikada rün kullanılamıyorsa ödülü erkene al. Tekrarlı dalgayı ve zorunlu beklemeyi çıkar. | Solo ve ortak süreleri ayrı yaz. |
| T77 · Performans | Önce tekrarlanan olayları düzelt. Dost efektlerini azalt, sonra kopya bütçesini ölç. | Aynı sahne ve cihazda önceki sonucu karşılaştır. |
| T88 / T94 · Paket | Son çalışan sürüme dönüp yalnız engelleyici hatayı düzelt. | Yeni paketle temiz kurulum ve oynanış testini yeniden yap. |

**Kapsamı küçültmek gerekirse** önce tılsım ve tek vuruşluk kalkanı, sonra Koçbaşı’nın özel modelini, ardından fazladan dekoru ve ara görüntüleri erteleyin. Koçbaşı büyütülmüş Kalkanlı ile oynanabilir. Kapsamı değiştirdiğinizde ilgili işte hangi kısmın ertelendiğini yazın. İki silahın farkını, iki asayı, dört elementi, altı tepkiyi, ödül döngüsünü ve finali koruyun. Tam oyun için yedi krallık, başkent savunması, elektrik, takas ve sonradan katılımı bu teslimden sonra ele alın.

**Kısa hata kaydı** · Sürüm ___ / oyuncu sayısı ___ / sahne ___ / adımlar ___ / beklenen ___ / görülen ___ / tekrar sonucu ___.

<a id="sohbet"></a>
## 7. Her yeni AI sohbetine verilecek metin

Güncel planı, [ortak sözleşmeyi](contracts.md), kartın son durumunu ve ilgili proje dosyalarını birlikte verin. Boşlukları kendi kartınıza göre doldurun.

```text
SpellCraft v0.5 üzerinde üç kişi çalışıyoruz. Herkes her alanda iş alabilir.
Kartım ____ . Görevler ____ . Son çalışan sürüm ____ .
Panoda tamamlanan önkoşullar ____ . Ayrılmış dosyalar ____ .
Önce docs/contracts.md, ilgili görevler ve mevcut dosyaları karşılaştır.
Plana göre açık görünen görevlerin güncel durumu için kartı kullan.
Pakette yalnız önkoşulları sağlanan işleri uygula. Eksik olanı belirt.
Başka birinin üzerinde çalıştığı dosyayı değiştirme.
Ortak adlara ikinci bir ad ekleme. Kod ve sözleşme farklıysa farkı,
etkilenen dosyaları ve en küçük uyum değişikliğini bildir.
Sözleşme değişirse aynı değişiklikte belgeyi ve kullanan yerleri güncelle.
Ortak iskeleti veya ağ çekirdeğini etkiliyorsa son kontrolü belirt.
Erişemediğin dosyalar ya da çalıştırmadığın testler hakkında varsayım yapma.
Bitince panoya yapıştırılacak tek kısa sonuç ver. Plandaki kutuları değiştirme.
Görevler / değişen dosyalar / geçen ve denenmeyen kontroller / engel veya sonraki iş.
```

**Örnek devir** · `T02 + T07 | move_math.gd, tests/move_test.gd | T02 dört test geçti | T07 denenmedi, T04 kamera seçimi bekleniyor`. Bu örnek gerçek test sonucu içermez.
