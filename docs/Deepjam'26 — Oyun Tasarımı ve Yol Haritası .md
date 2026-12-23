# SpellCraft — Oyun Tasarımı ve Yol Haritası

Team Aşure

Açık kalan soru: **Y10** (bölüm 4.3). (Ö) işaretli maddeler ve tüm sayılar öneridir.

## 1. Özet

Dünyanın ortasındaki imparatorluk düşmüştür. Sakar ama sevimli kahramanlar ellerindeki sopalarla kendi topraklarını geri alır ve 7 krallığı fethetmeye başlar. Asaya takılan element, silah tipi ve güç rünleri sopayı istedikleri silaha çevirir.

| Başlık | Karar |
| --- | --- |
| Tür | Co-op aksiyon, asa üzerinde rün ile build |
| Oyuncu | 1–4, online co-op |
| Motor | Godot 4, GDScript (Ö) |
| Kamera ve dövüş | Hades kamerası, Castle Crashers dövüş mantığı |
| Görsel | Low-poly, chibi, salak ama tatlı karakterler |
| Demo | Kendi bölgemizi geri alma (tutorial) + bir krallığın bir kısmını fethetme; mini boss ve boss |
| Teslim | 3 Ocak 2027; iç hedef 2 Ocak |

## 2. Tasarım sütunları

1. **Asanı sen kurarsın.** Aynı güç rünü her silah tipinde başka davranır.
2. **Dene ve keşfet.** Rün tek cümle söyler, sonucu oyuncu dövüşte görür.
3. **Takım elementleri konuşur.** Elementler birbirine yardım da eder, zarar da verir.
4. **Yığılma ve nefes.** Kalabalık dövüşler arasında bulduklarını inceleyecek zaman olur.

## 3. Çekirdek döngü

1. Dalga öncesi iki asanı hazırla.
2. Bölgede ilerle, dalgaları kır.
3. Belirli noktalarda üstüne yığılan düşmana dayan.
4. Boş alanda rün ve eşya topla, asanı yeniden kur.
5. Mini boss ve boss’u yenip bölgeyi al.

## 4. Asa ve rün sistemi

### 4.1 Yuvalar

| Yuva | İçerik | Zorunlu mu |
| --- | --- | --- |
| 1 | Element | Evet |
| 2 | Silah tipi (class) | Evet |
| 3 | 1. güç: Davranış | Hayır |
| 4 | 2. güç: Etki | Hayır |
| 5 | 3. güç: Devam | Hayır |

- Element ve silah tipi olmadan yetenek kullanılamaz.
- Her güç yuvası yalnızca kendi kademesinin rününü alır.
- Güç rününün sonucu takılı silah tipine göre değişir.
- Üçüncü güç yuvası mini boss yenilince açılır (Ö).
- Oyuncu 2 asa taşır ve aralarında geçiş yapar.

Element ve tip takılı değilken asa zayıf bir sopa vuruşu yapar.

### 4.2 Silah tipleri

| Tip | Rün açıklaması | Oynanış (Ö) | Mana (Ö) |
| --- | --- | --- | --- |
| Kılıç | “Asan kılıç şeklini alır.” | Yakın dövüş kombosu | Az |
| Asa (mage) | “Asan büyü fırlatır gibi ışır.” | Menzilli büyü | Çok |

### 4.3 Güç rünleri

Her rünün iki açıklaması vardır. Oyuncu önce genel cümleyi okur, beğenirse düğmeyle “Sınıfımda ne yapar?” cümlesine geçer. Aşağıdaki sınıf hücreleri bu ikinci açıklamadır (Ö). Her kademede 3, toplam 9 rün vardır; 2 sınıfla 18 farklı davranış eder.

**1. güç: Davranış (saldırı nasıl gider)**

| Rün ve genel açıklama | Kılıç | Asa |
| --- | --- | --- |
| Fırlatma: “Gücün ileri atılır.” | Dümdüz önüne vurur; kılıcın en yüksek hasarı | Uzaktaki hedefi vurur |
| Çember: “Gücün çember olur.” | 360 derece etrafına vurur | Dümdüz ilerleyen büyük bir top atar |
| Yağmur: “Gücün gökten iner.” | Seçilen bölgeye kılıçlar iner | Seçilen bölgeye elemente bağlı hasar verir |

Yağmur, Fırlatmadan az vurur ama haritanın tıklanan herhangi bir yerine ulaşır.

**Y10. Asada Çember topu, Fırlatmadan nasıl ayrışsın?**\
Öneri: Fırlatma hızlı, uzun menzilli ve tek hedefli olsun. Çember topu yavaş, büyük ve düşmanların içinden geçen olsun.

**2. güç: Etki (isabette ne olur)**

| Rün ve genel açıklama | Kılıç | Asa |
| --- | --- | --- |
| Patlama: “İsabetin gücü taşar.” | Vurulan düşmanı deşer; her düşmanda tık tık tık diye art arda keskin vuruş | İlk hasarda çevreye de hasar verir |
| Kilitlenme: “Gücün rakibe yapışır.” | Kanama hasarı bırakır | Düzenli hasar bırakır |
| Çoğalma: “Gücün isabette çoğalır.” | Vurulan düşmanın çevresine mini kılıçlar vurur | Vurulan düşmanın çevresine aynı atışın minikleri vurur |

Çoğalmanın küçük kopyaları da çoğalabilir. Zincir en fazla 3 kez ilerler ve her adımda hasar azalır. Başlangıç değeri (Ö): isabet başına 3 kopya, her adımda önceki hasarın %50’si.

**3. güç: Devam (saldırıdan sonra ne olur)**

| Rün ve genel açıklama | Kılıç | Asa |
| --- | --- | --- |
| İz: “Gücün geride kalır.” | Savuruş izi | Yerde element alanı |
| Yankı: “Saldırın bir daha duyulur.” | Gecikmeli kesik | Kopya büyü |
| Emme: “Vurdukça tazelenirsin.” | Can kazanır | Mana kazanır |

Üçüncü güç, büyünün olduğu yerde sonra ne olacağını belirler. Kılıçta İz, savuruş izinde hasar vermeye devam eden bir efekt bırakır; Yankı, kesikten sonra bir kesik daha atar; Emme, can kazandırır. Asada İz, yerde hasar veren element alanı bırakır; Yankı, ardından kopya büyü yapar; Emme, vurdukça mana kazandırır.

**Sonraya düşünülen rünler (Ö):** 1. kademe Şarj, Tuzak; 2. kademe Sıkıştır, Sekme; 3. kademe Toplama, Çekme, İtme, Uzaklaştırma, Yavaşlatma alanı, Kalkan.

### 4.4 Elementler

| Element | Rün açıklaması | Etki (Ö) | Durum |
| --- | --- | --- | --- |
| Ateş | “Gücün yakar.” | Zamanla hasar | Demo |
| Su | “Gücün ıslatır.” | Yavaşlatma | Demo |
| Toprak | “Gücün ağırlaşır.” | Sersemletme | Demo |
| Hava | “Gücün savurur.” | İtme ve hız | Demo |
| Elektrik | “Gücün çarpar.” | Yakındakilere atlar | Tam oyun |

Dört elementin altı etkileşiminin tamamı demoda vardır.

| Etkileşim (Ö) | Tür | Sonuç |
| --- | --- | --- |
| Ateş + Su | Uyumsuz | Yanma söner, kısa buhar çıkar |
| Ateş + Toprak | Uyum | Lav birikintisi |
| Ateş + Hava | Uyum | Alev büyür ve yayılır |
| Su + Toprak | Uyum | Çamur, güçlü yavaşlatma |
| Su + Hava | Uyum | Buz, kısa süre dondurur |
| Toprak + Hava | Uyumsuz | Toz bulutu, dost da düşman da göremez |

### 4.5 Rün edinme

- Herkes başlangıçta 1 element ve 1 silah tipi seçer.
- Rün, asa çubuğunun üstüne takılan fiziksel bir eşyadır. Aynı anda iki asada kullanılamaz; çıkarılıp ötekine takılabilir.
- İkinci asa için ayrıca bir element ve bir tip rünü bulunmalıdır.
- Rünler kişiseldir: şansla düşer veya haritadan alınır.
- Mini boss ve boss ödülü ortaktır; herkes kendi kopyasını alır.

### 4.6 Craft ve envanter ekranı

- Karakter, elindeki asanın 5 yuvası, bulunan rünler ve eşyalar aynı ekrandadır. Yuvalar asadan çizgilerle dallanır.
- Rün kartında genel açıklama görünür; düğmeyle sınıfa özel açıklamaya geçilir. Sayısal önizleme yoktur.
- Dövüşte de açılır. Solo oyunda oyun durmaz ama aşırı yavaşlar; co-op’ta yavaşlama yoktur.

### 4.7 Ekstralar

| Eşya (Ö) | Tür | Etki |
| --- | --- | --- |
| Can potu | Tek kullanımlık | 40 can |
| Mana potu | Tek kullanımlık | 50 mana |
| Kalkan | Tek kullanımlık | Bir darbeyi engeller |
| Tılsım | Pasif | Azami can veya mana artışı |

## 5. Dövüş

| Girdi (Ö) | Eylem |
| --- | --- |
| WASD ve fare | Hareket ve nişan |
| Sol tık | Saldırı; art arda basınca kombo |
| Boşluk | Atılma |
| 1–2 | Asa değiştir |
| Q, F | Eşya kullan |
| Tab | Envanter |
| E | Topla, arkadaşını kaldır |

Can 100, mana 100, saniyede 8 mana dolar. Düşen oyuncu 3 saniyede kaldırılır; herkes düşerse karşılaşma yeniden başlar. Dost ateşi yoktur; yalnızca element etkileşimi birbirini etkiler.

## 6. Dünya ve hikâye

Ortada düşmüş imparatorluk, çevresinde 7 krallık. Demoda savunma yoktur; demo krallığı Toprak’tır.

| Krallık (Ö) | Dövüş tipi | Askerler | Boss | Zayıflığı |
| --- | --- | --- | --- | --- |
| Toprak (demo) | Tank | Piyade, Sapancı, Kalkanlı | Taş Muhafız | Çamur ve alan saldırıları |
| Ateş | Yüksek hasar, düşük can | Kundakçı, Alev Dansçısı | Kor Kral | Su |
| Su | İyileştirme ve yavaşlatma | Mızrakçı, Şifacı | Gelgit Ana | Elektrik |
| Hava | Hız ve savurma | Koşucu, Okçu | Fırtına Binicisi | Toprak |
| Elektrik | Zincir saldırı | Kıvılcımcı, İletken | Gök Demircisi | Toprak |
| Doğa | Zehir ve sarmaşık | Tuzakçı, Kök Askeri | Ulu Ağaç | Ateş |
| Gölge | Görünmezlik, kopyalar | Sinsi, İkiz | Yüzsüz Prens | Alan saldırıları |

**Hikâye:** İmparatorluk dünyanın düzenini tek bir büyük asayla tutuyordu. 7 krallık onu parçaladı ve her biri bir parça aldı. Saraydan geriye yalnızca birkaç sakar çırak ve süpürge sapı gibi sopalar kaldı. Fethedilen her krallık bir parça verir. Sonda birleşen Son Asa’yı yere vururlar ve dünyaya düzen gelir.

## 7. Demo akışı

Hedef yaklaşık 40 dakika: 10 dakika tutorial, 30 dakika Toprak krallığı.

| Bölüm ve süre (Ö) | Alan | Olan | Ödül (Ö) |
| --- | --- | --- | --- |
| Tutorial, 2 dk | Köy girişi | Sopayla ilk dövüş | 1 element, 1 tip seçimi |
| Tutorial, 3 dk | Pazar yeri | Dalgalar, ilk craft | Güç rünü |
| Tutorial, 5 dk | Kale meydanı | Yığılma, bölge geri alınır | Güç rünü ve eşya |
| Fetih, 6 dk | Sınır yolu | Piyade ve Sapancı | Kişisel rün |
| Fetih, 6 dk | Taş ocağı | Kalkanlılar, keşif | İkinci element ve tip |
| Fetih, 7 dk | Karakol | Yığılma ve mini boss Koçbaşı | Ortak rün |
| Fetih, 4 dk | Dinlenme kampı | İnceleme ve hazırlık | Potlar |
| Fetih, 7 dk | Kapı avlusu | Boss Taş Muhafız | Asa parçası, fetih |

## 8. Düşmanlar

| Demo düşmanı (Ö) | Davranış | Can |
| --- | --- | --- |
| Piyade | Sürüyle yaklaşır | 30 |
| Sapancı | Mesafe korur, taş atar | 45 |
| Kalkanlı | Önden korunur, yavaş | 150 |
| Mini boss: Koçbaşı | Düz hücum ve yere vurma | 500 |
| Boss: Taş Muhafız | Alan vuruşu, asker çağırma, zırh kırılma aşaması | 1500 |

Düşman sayısı: taban × (0,6 + 0,4 × oyuncu). Boss canı da oyuncuya göre ölçeklenir. Her saldırıdan önce görünür hazırlık olur.

## 9. Co-op ve ağ

- Host yetkilidir: can, mana, dalga, düşen rün ve hasar host’ta hesaplanır.
- Godot çoklu oyuncu API’si ve ENet; IP ile bağlantı. İnternet için port yönlendirme veya sanal LAN gerekir.
- Kişisel rünleri yalnızca sahibi görür ve toplar.

## 10. Arayüz, sanat ve ses

- HUD: can, mana, 2 asa, 2 eşya, takım durumu.
- Menüler: ana menü, host/katıl, lobi, duraklatma, sonuç.
- Karakter referansı: büyük kafalı, sade yüzlü, köşeli low-poly chibi. Referans görsel yalnızca stil içindir; modeller özgün çizilir.
- Tek rig, oyuncular renk ve saçla ayrılır. Asa ucu tip ve elemente göre değişir.
- Ses: vuruş, büyü, düşman hazırlığı, rün bulma, boss; bir sakin ve bir savaş müziği.

## 11. Teknik mimari

| Modül | Sorumluluk |
| --- | --- |
| RuneData | Açıklama ve değerler (Resource) |
| Staff | 5 yuva, kademe ve zorunlu rün kontrolü |
| AttackRunner | Silah tipi × güç rünü davranışı |
| StatusEffects | Element etkileri ve etkileşimleri |
| Loot | Kişisel ve ortak ödül |
| Inventory | Rün, pot, kalkan, tılsım |
| Encounter | Alan, dalga, mini boss, boss |
| Net | Lobi, spawn, senkron |

## 12. Yol haritası

Aşamalar yapılış sırasındadır. Bir aşamanın kabulü geçmeden sonrakine geçilmez. Sanat ve ses işleri 2. aşamadan itibaren paralel yürür.

### Aşama 1: Proje temeli

1. Godot sürümünü sabitle, Git deposunu ve klasör yapısını kur.
2. Hades tipi kamerayı ve gri kutu deneme alanını kur.
3. Karakter ölçeğini, renk paletini ve chibi konseptini belirle.
4. Teslim biçimini, son saati ve zorunlu koşulları doğrula.

**Kabul:** Proje temiz bir bilgisayarda hatasız açılıyor.

### Aşama 2: Ağ ve hareket

1. Host, katıl ve lobi ekranı.
2. Oyuncu spawn, hareket ve nişan senkronu.
3. Atılma, can, düşme ve kaldırma.

**Kabul:** 4 oyuncu ayrı bilgisayarlardan birlikte hareket ediyor.

### Aşama 3: Asa çekirdeği

1. RuneData ve 5 yuvalı Staff.
2. Sopa vuruşu, Kılıç kombosu, Asa temel atışı.
3. Mana ve 2 asa arasında geçiş.
4. Saldırıların host’ta hesaplanması ve senkronu.

**Kabul:** 4 oyuncu deneme kuklasında aynı sonucu görüyor. Geçmiyorsa demo 2 kişiye indirilir (Ö).

### Aşama 4: Güç rünleri

1. Davranış: Fırlatma, Çember, Yağmur.
2. Etki: Patlama, Kilitlenme, Çoğalma ve 3 adım sınırı.
3. Devam: İz, Yankı, Emme.
4. Her rünü iki sınıfta ve birlikte dene.

**Kabul:** 18 davranış çalışıyor ve gözle ayırt ediliyor.

### Aşama 5: Elementler

1. Ateş, Su, Toprak, Hava etkileri.
2. Altı etkileşim.
3. Element renkleri ve geçici efektler.

**Kabul:** Her etkileşim iki ayrı oyuncuyla tetiklenebiliyor.

### Aşama 6: Düşman, dalga ve ödül

1. Piyade, Sapancı, Kalkanlı.
2. Alan kilidi, dalga ve yığılma.
3. Kişisel rün düşmesi, ortak ödül ve eşyalar.

**Kabul:** Bir alan dövüşten ödüle kadar tamamlanıyor.

### Aşama 7: Envanter ve arayüz

1. 5 yuvalı craft ekranı ve iki katmanlı rün kartı.
2. HUD, menüler ve sonuç ekranı.

**Kabul:** Yeni bir oyuncu yardım almadan asa kurabiliyor.

### Aşama 8: Haritalar ve boss

1. Tutorial bölgesi.
2. Toprak krallığı bölümü.
3. Mini boss Koçbaşı ve boss Taş Muhafız.
4. Açılış hikâyesi ve bölüm sonu.

**Kabul:** Demo baştan sona bitiyor.

### Aşama 9: Görsel ve ses

1. Karakter ve düşman modelleri, animasyonlar.
2. Çevre parçaları ve rün efektleri.
3. Ses ve müzik.

**Kabul:** Yer tutucu görsel kalmıyor.

### Aşama 10: Test ve denge

1. Ekip dışından oyuncularla test.
2. Can, hasar, mana ve dalga dengesi.
3. Performans, özellikle Çoğalma zincirinde.

**Kabul:** Demo yaklaşık 40 dakikada, engelleyici hata olmadan bitiyor.

### Aşama 11: Teslim

1. Temiz bilgisayarda Windows build testi.
2. Tanıtım videosu ve oynanış kaydı.
3. Sayfa metni, bağlantı talimatı, asset lisansları ve yükleme.

**Kabul:** İndirilen build çalışıyor.

## 13. Kapsam ve riskler

Demo süresi 40 dakikada kalır; süre yeni mekanikle değil, düşman dizilimleri ve keşif anlarıyla dolar. 4 element ve tüm etkileşimler kesilmez. Takvim kayarsa sırayla kesilir (Ö): tılsım ve kalkan, ayrı mini boss modeli.

| Risk | Önlem |
| --- | --- |
| 4 kişilik ağ senkronu | İlk iş ağ, karar kapısı |
| Tip × güç kombinasyonlarında hata | Her çifti deneme kuklasında test et |
| Sanat yükü: karakter, 2 harita, 2 boss | Tek rig, modüler çevre, büyütülmüş düşman modelleri |
| Şans yüzünden zayıf build | Garanti başlangıç rünleri, ortak boss ödülü |

## 14. Tam oyun vizyonu

Tam oyun, parçalanan büyük asanın 7 parçasını toplama seferidir. Aşağıdakilerin tamamı öneridir (Ö).

### Sefer yapısı

- Harita ortadaki imparatorluktan dışa açılır. Oyuncular hangi komşu krallığa saldıracağını seçer.
- Her krallık 3–4 bölge, bir mini boss’lar zinciri ve bir kraldan oluşur.
- Fethedilen krallık bir asa parçası, yeni rünler ve o krallığın yardımını verir.
- İlerledikçe kalan krallıklar güçlenir ve birbirleriyle ittifak kurar.

### Savunma ve başkent

- Fethedilen topraklar ara ara saldırıya uğrar; savunulmazsa gelir ve yardım kesilir.
- Başkent yeniden inşa edilen ana üstür: demirci, rün ustası, deneme alanı ve harita masası.
- Kurtarılan halk yeni binaları ve eşyaları açar.

### Derinleşen build

- Elektrik elementi ve yeni etkileşimler.
- Her kademede yeni güç rünleri; krallıklara özgü nadir rünler.
- Ekip kararıyla yeni silah tipleri.
- Rün seviyeleri, tılsımlar ve kaydedilebilir asa dizilimleri.

### Co-op

- 1–4 oyuncu, oyuna sonradan katılma.
- Element etkileşimi isteyen boss aşamaları.
- Kişisel rünlerin takas edilebilmesi.

### Final ve sonrası

- Yedi parça birleşince Son Asa dövüşü açılır.
- Kahramanlar asayı yere vurur ve dünyaya düzen gelir.
- Sonrasında daha zor krallıklar, değişen dalga kuralları ve boss tekrarları ile yeni sefer.
