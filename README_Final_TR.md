# Final Projesi 4: F-16'nın Uçuş ve İdare Niteliklerinin Değerlendirilmesi

UUM523E İleri Uçuş Dinamiği, İTÜ, Güz 2026 — Grup 2
Dilan Gelturan, Emirhan Oskay, Emircan Sürücü, Berat Alku

Bu dosya final projesinin ayrıntılı Türkçe açıklamasıdır: ne yapıldı, neden yapıldı ve hangi sonuçlar çıktı. Teslim edilecek kısa İngilizce README `README_Final.md`. Bütün sayılar `run_FP` çıktısından alındı.

## 1. Konu ve soru

Konumuz "Standards & Regulations for Flying Qualities of Piloted Aircraft" (Grup 1 ve 2). Konu dokümanı: `homework/Project4_F16_Flying_Qualities_Assessment.pdf`.

**Ana soru:** F-16'nın uçuş ve idare nitelikleri küçük bir uçuş koşulu ızgarasında nasıl değişiyor, ve farklı standartlar aynı dinamik davranışı nasıl yorumluyor?

Doküman tam bir standart incelemesi ya da sertifikasyon iddiası istemiyor. En az iki kaynaktan seçilmiş, gerekçelendirilmiş ve sınırlı bir ölçüt seti istiyor. Ölçüt kendi uçak sınıfının dışında kullanılıyorsa bunun "karşılaştırma" olduğu açıkça yazılmalı. Örneğin F-16 için CS-25'e göre "non-compliant" denmez.

**Minimum teknik kriterler** ve karşılandıkları yer:

| Kriter | Nerede |
|---|---|
| En az 2 kaynaktan kriter/uygulanabilirlik matrisi | Bölüm 3.1, `fp_report/tables/criteria_matrix.tex` |
| Yaklaşık 6 trim ve doğrusallaştırma noktası | Bölüm 3.2, `trim.tex` |
| 5 modun tanımlanması | Bölüm 3.3, `modes.tex` |
| Boyuna ve yanal ölçütlerle karşılaştırmalı değerlendirme | Bölüm 3.4, `assessment.tex` |
| Sınırlayıcı ölçütü ve çerçeve farklarını gösteren harita | Bölüm 3.5, `map.tex`, `FP4_FHQ_Map.png` |
| 2 noktada doğrusal olmayan doğrulama | Bölüm 3.6, `validation.tex` |

## 2. Çalıştırma

MATLAB'da proje klasörünü açıp `run_FP` yazmak yeterli. Toplam süre yaklaşık 1,5 dakika (ölçülen 73 s).

`run_FP` sırasıyla `fp4_trim_lin`, `fp4_modes_fq` ve `fp4_validation` betiklerini çalıştırır. Raporun bütün şekil ve tablolarını yeniden üretir. Tek istisna `criteria_matrix.tex`; o elle yazıldı.

Boş bir klasörde, yalnızca gerekli dosyalarla test edildi: uyarısız çalıştı ve tablolar birebir aynı çıktı. `F16_6DOF.slx` (R2023a) kaydedilmez.

## 3. Adım adım

### 3.1 Adım 1: Kriter matrisi

**Kaynaklar** (PDF'ler `reference/standards/` altında, git'e eklenmiyor):

| Kaynak | Kapsam | Kullanım |
|---|---|---|
| MIL-F-8785C (1980) | Pilotlu askerî uçaklar; Class I–IV, kategori A/B/C, Level 1–3 | **Doğrudan.** F-16, Class IV (fighter) |
| CS-25 Amdt 27, Subpart B (FAR 25 aynı madde numaraları) | Büyük nakliye uçaklarının sertifikasyonu | **Sadece karşılaştırma**, bağlayıcı değil |
| FAA AC 25-7D §7.4.1.1.2 | Part 25 uçuş testi kılavuzu | "Heavily damped" ifadesine sayısal anlam vermek için |

**Varsayımlar:**
- Kategori A, hava muharebesi (CO) olarak alındı.
- Kategori B seyir ve tırmanma.
- Kategori C (iniş, yaklaşma) ızgarada yok.
- Temiz konfigürasyon, CG 0,25 c̄.
- Modelde stick ve kontrol sistemi yok; bütün ölçütler "kumandalar sabit" için değerlendirildi.

**MIL-F-8785C ölçütleri.** Değerler asıl metinden doğrulandı. Tablolar taranmış sayfa görüntülerinden okundu.

| # | Madde | Level 1 eşiği (Kat. A / Kat. B) | Not |
|---|---|---|---|
| M1 | 3.2.2.1.2, Tablo IV: short period ζ | 0,35–1,30 / 0,30–2,00 | L2: 0,25–2,00 / 0,20–2,00; L3: ≥ 0,15 |
| M2 | 3.2.2.1.1, Şekil 1–2: CAP = ω_sp²/(n/α) | 0,28–3,6 ve ω_sp ≥ 1,0 / 0,085–3,6 | L2 alt sınırı 0,16 / 0,038. **Level 2 ve 3 aynı alt çizgiyi paylaşıyor** |
| M3 | 3.2.1.2: phugoid | ζ ≥ 0,04 | L2: ζ ≥ 0; L3: T₂ ≥ 55 s |
| M4 | 3.2.1.1: hız stabilitesi | Daha hızlı uçmak için nose-down kumanda | Trim δh–hız eğimiyle kontrol |
| M5 | 3.3.1.1, Tablo VI: Dutch roll | Kat. A (CO): ζ ≥ 0,4, ω ≥ 1,0 / Kat. B: ζ ≥ 0,08, ζω ≥ 0,15, ω ≥ 0,4 | ω²\|φ/β\| > 20 ise ζω sınırı artar. Diğer Kat. A görevleri için ζ ≥ 0,19 |
| M6 | 3.3.1.2, Tablo VII: roll mode τ_R | ≤ 1,0 s / ≤ 1,4 s | L2: 1,4 / 3,0 s; L3: 10 s |
| M7 | 3.3.1.3, Tablo VIII: spiral T₂ | ≥ 12 s / ≥ 20 s | Kararlı spiral doğrudan L1 |
| M8 | 3.3.6.1, 3.3.6.3: steady sideslip | C_nβ > 0, C_lβ < 0 | İşaret kontrolü |

**CS-25 ölçütleri (karşılaştırmalı):**

| # | Madde | Gereksinim | Modelde |
|---|---|---|---|
| C1 | 25.161(c)(3) | Düz uçuşta boyuna trim | Trim artıkları, kumanda payları |
| C2 | 25.171, 25.173 | Yavaşlamak için çekme, hızlanmak için itme; eğim ≥ 4 N / 11,2 km/h | Stick force yok; sadece işaret (δh eğimi, C_mα) |
| C3 | 25.177 | Pozitif yönsel kararlılık; yanal kararlılık negatif olmamalı | C_nβ, C_lβ |
| C4 | 25.181(a) + AC 25-7D | Short period "heavily damped": yaklaşık 2 çevrimde 1/10 genlik | ζ_sp ≥ 0,18 |
| C5 | 25.181(b) | Dutch roll "positively damped" | ζ_d > 0 |

CS-25'te phugoid, roll mode, spiral ve CAP için hiçbir gereksinim yok. Bu, iki çerçeve arasındaki en önemli farklardan biri.

### 3.2 Adım 2–3: Uçuş koşulları, trim ve doğrusallaştırma (`fp4_trim_lin.m`)

| ID | h [ft] | M | V_T [m/s] | q̄ [kPa] | α [°] | δ_T [%] | δ_h [°] | δ_lef [°] |
|---|---|---|---|---|---|---|---|---|
| FC1 | 5000 | 0,35 | 117,0 | 7,23 | 6,20 | 15,5 | −5,01 | 9,23 |
| FC2 | 5000 | 0,60 | 200,6 | 21,26 | 1,12 | 24,6 | −2,05 | 0,72 |
| FC3 | 5000 | 0,80 | 267,5 | 37,79 | 0,01 | 42,9 | −1,59 | 0,00 (sınırda) |
| FC4 | 20 000 | 0,35 | 110,4 | 3,99 | 11,76 | 32,7 | −7,60 | 16,90 |
| FC5 | 20 000 | 0,60 | 189,3 | 11,72 | 3,26 | 26,4 | −3,14 | 3,66 |
| FC6 | 20 000 | 0,80 | 252,4 | 20,84 | 1,13 | 35,4 | −1,98 | 0,00 (sınırda) |

**Doğrulama.** Konu dokümanı "solver convergence flag doğrulama değildir" diyor. Bu yüzden trim üç bağımsız yoldan kontrol edildi:
1. **Türev artıkları:** Trim noktasında hız ivmesi ≤ 9×10⁻⁸ m/s², açısal türevler ≤ 3×10⁻⁷.
2. **Sınırlar:**
   - Stabilator sınırına en az 17,4° pay var (FC4).
   - Throttle her noktada %77'nin altında, yani afterburner kullanılmıyor.
   - FC3 ve FC6'da LEF 0° sınırında. Schedule'a göre −2,6° ve −1,1° olması gerekirdi. Bu yüzden orada schedule'lı ve sabit LEF'li modeller birebir aynı; kod bunu da kontrol ediyor.
3. **10 saniyelik doğrusal olmayan benzetim:** Kumandalar trimde sabitken α en fazla 3×10⁻⁶°, hız en fazla 10⁻⁴ m/s değişiyor.

Her noktada iki doğrusal model çıkarılıyor:
- **`A_LEF`:** LEF schedule'ı izliyor. Bütün değerlendirmeler bununla yapıldı, çünkü uçak gerçekte böyle uçuyor. Midterm geri bildirimi de bunu istiyordu.
- **`A_Fixed`:** LEF trimde sabit. Sadece karşılaştırma için kullanıldı.

### 3.3 Adım 4: Modlar (`fp4_modes_fq.m`)

**Tanımlama yöntemi:** Her özdeğerin eigenvector'ündeki boyuna pay hesaplanıyor; ΔV_T, 1/V_T ile ölçekleniyor.
- Payı en büyük dört kök boyuna modlar. Bunlardan büyüğü short period, küçüğü phugoid.
- Yanal köklerden kompleks çift Dutch roll, hızlı gerçel kök roll mode, yavaş gerçel kök spiral.

Düz uçuşta boyuna ve yanal hareket tamamen ayrık; paylar tam olarak 1 ve 0 çıktı, yani atama tartışmasız. Beklenmeyen bir durumda kod hata veriyor; örneğin short period iki gerçel köke ayrılırsa.

| ID | Short period ω_n / ζ | Phugoid ω_n / ζ / T [s] | Dutch roll ω_n / ζ | Roll τ [s] | Spiral t½ [s] |
|---|---|---|---|---|---|
| FC1 | 2,03 / 0,465 | 0,111 / 0,076 / 56,6 | 2,47 / 0,150 | 0,482 | 43,4 |
| FC2 | 3,15 / 0,482 | 0,070 / 0,125 / 89,9 | 3,75 / 0,126 | 0,241 | 65,8 |
| FC3 | 3,73 / 0,556 | 0,045 / 0,247 / 143,0 | 4,93 / 0,123 | 0,175 | 95,9 |
| FC4 | 0,79 / 0,749 | 0,093 / 0,059 / 67,3 | 2,19 / 0,140 | 1,067 | 73,9 |
| FC5 | 2,33 / 0,386 | 0,074 / 0,086 / 85,6 | 2,92 / 0,108 | 0,441 | 54,5 |
| FC6 | 2,66 / 0,455 | 0,050 / 0,095 / 125,3 | 3,71 / 0,101 | 0,309 | 85,1 |

Bütün modlar kararlı. Özdeğerler ve t½ değerleri `modes.tex`'te.

**Fizik kontrolü** (yaklaşık formüllerle):
- **Short period:** α–q iki serbestlik dereceli yaklaşım her noktada neredeyse birebir aynı.
- **Phugoid:** Lanchester formülü (ω ≈ √2·g/V) FC1, FC2, FC5 ve FC6'da %10, FC3'te %16 içinde (0,052 ve 0,045). FC4'te fark büyük: 0,125 ve 0,093.
- **Roll mode:** τ ≈ −1/L_p %10 içinde. FC4 hariç: 0,81 s ve 1,07 s.

FC4'teki sapmalar hata değil. FC4 yüksek α (11,8°) ve düşük dinamik basınç noktası:
- Lanchester küçük drag ve küçük α varsayıyor.
- −1/L_p ise roll'u yaw'dan bağımsız kabul ediyor.

Yüksek α'da iki varsayım da bozuluyor.

### 3.4 Adım 5: Ölçütlerin uygulanması (`fp4_modes_fq.m`)

**Statik türevler** (schedule'lı modelden; sabit LEF karşılaştırma için):

| ID | C_mα (schedule / sabit) | C_lβ | C_nβ | dδh/dV_T [°/(m/s)] | n/α [g/rad] | CAP |
|---|---|---|---|---|---|---|
| FC1 | −0,392 / −0,288 | −0,140 | 0,213 | 0,035 | 8,54 | 0,483 |
| FC2 | −0,312 / −0,227 | −0,095 | 0,220 | 0,023 | 23,14 | 0,428 |
| FC3 | −0,222 / −0,222 | −0,081 | 0,222 | 0,007 | 44,48 | 0,313 |
| FC4 | **−0,062 / +0,097** | −0,172 | 0,207 | 0,057 | 4,73 | **0,131** |
| FC5 | −0,331 / −0,239 | −0,120 | 0,216 | 0,040 | 12,97 | 0,418 |
| FC6 | −0,225 / −0,225 | −0,095 | 0,220 | 0,018 | 24,15 | 0,292 |

- **LEF etkisi:** Schedule'lı LEF C_mα'yı daha negatif yapıyor; flap, α arttıkça burnu aşağı iten bir moment veriyor.
- **FC4:** C_mα yalnızca LEF sabitken pozitif çıkıyor. Uçak schedule ile uçtuğu için FC4 statik kararlı.
- **FC3 ve FC6:** LEF sınırda olduğu için iki değer aynı.
- **Hız stabilitesi:** dδh/dV_T her noktada pozitif. Daha hızlı uçmak için daha fazla nose-down stabilator gerekiyor, yani stabil (M4, C2).

**Seviyeler:**

| | MIL Kat. A (hava muharebesi) | MIL Kat. B (seyir) | CS-25 (karşılaştırma) |
|---|---|---|---|
| Short period ζ | L1 | L1 | Heavily damped (ζ 0,39–0,75 ≥ 0,18) |
| CAP | L1; **FC4: Level 3 sağlanmıyor** (0,131 < 0,16) | L1 | Gereksinim yok |
| Phugoid | L1 | L1 | Gereksinim yok |
| Dutch roll | **L2, her noktada** (ζ 0,10–0,15 < 0,4) | L1 | Positively damped |
| Roll mode | L1; **FC4: L2** (1,07 s > 1,0 s) | L1 | Gereksinim yok |
| Spiral | L1 (hepsi kararlı) | L1 | Gereksinim yok |
| Statik (M4, M8 / C1–C3) | Sağlanıyor | Sağlanıyor | Sağlanıyor |

|φ/β| düzeltmesi FC2, FC3, FC5 ve FC6'da Dutch roll'un ζω sınırını yükseltiyor (ω²|φ/β| = 22–41), ama seviyeler değişmiyor.

**Ek tarama:** Lecture 8'deki Weissman ölçütüne göre her nokta Region A'da (C_nβ,dyn 0,22–0,44, LCDP ≈ 0,24). Bu bir tasarım taraması, gereksinim değil.

### 3.5 Adım 6: Uçuş koşulu haritası

Her noktada en kötü MIL seviyesi ve onu belirleyen ölçüt. Bütün ölçütler Level 1 ise, sınıra en yakın ölçüt yüzde payıyla verildi (`map.tex`, `figures/FP4_FHQ_Map.png`).

| ID | MIL Kat. A | MIL Kat. B | MIL Kat. A ile CS-25'in farklı okuduğu yerler |
|---|---|---|---|
| FC1 | L2, Dutch roll | L1, SP sönümü +%55 | DR: L2, CS-25 sağlanıyor |
| FC2 | L2, Dutch roll | L1, Dutch roll +%58 | DR |
| FC3 | L2, Dutch roll | L1, Dutch roll +%38 | DR |
| FC4 | **Level 3 sağlanmıyor, CAP** | L1, roll mode +%24 | CAP ve roll: MIL'e göre sorunlu, CS-25'te gereksinim yok; DR |
| FC5 | L2, Dutch roll | L1, SP sönümü +%29 | DR |
| FC6 | L2, Dutch roll | L1, Dutch roll +%26 | DR |

**Yorum:**
- **Kategori A'da** sınırlayıcı ölçüt her noktada Dutch roll sönümü. Bu, yaw damper ihtiyacını gösteriyor.
- **FC4'te** ayrıca CAP var: düşük dinamik basınçta n/α küçük ve short period yavaş.
- **Kategori B'de** her şey Level 1. Sınıra en yakın ölçüt FC4'teki roll mode.
- **CS-25** bu sorunların hiçbirini yakalamıyor. Ya ilgili gereksinimi yok (CAP, roll mode) ya da gereksinimi çok daha gevşek (Dutch roll için sadece pozitif sönüm).

### 3.6 Adım 6: Doğrusal olmayan doğrulama (`fp4_validation.m`)

FC2 iyi davranan nokta, FC4 sınırlayıcı nokta. İkisi de aynı küçük girişlerle uyarıldı:
- 0,2°'lik stabilator doublet'i: short period;
- 2°'lik rudder doublet'i: Dutch roll;
- −0,5°'lik aileron pulse'ı: roll mode.

Doğrusal benzetime nonlinear modeldeki actuator gecikmesi (τ = 0,0495 s) eklendi. Böylece iki model arasında sadece doğrusallaştırma farkı kalıyor. Dutch roll ve roll değerleri iki yanıta da **aynı yöntemle** uygulandı (β için logaritmik azalma, p için %63,2 süresi).

| ID | q hatası (tepenin %'si) | Dutch roll ω_n (özdeğer / linear / nonlinear) | Dutch roll ζ | Roll τ [s] |
|---|---|---|---|---|
| FC2 | %0,5 | 3,75 / 3,75 / 3,72 | 0,126 / 0,124 / 0,124 | 0,241 / 0,320 / 0,326 |
| FC4 | %0,1 | 2,19 / 2,19 / 2,19 | 0,140 / 0,154 / 0,154 | 1,067 / 0,585 / 0,601 |

- **Linear ve nonlinear yanıtlar örtüşüyor:** fark %1–3.
- **Roll τ'nun özdeğerden farkı** yöntemden kaynaklanıyor:
  - %63,2 tahmini actuator gecikmesini de ölçüyor.
  - FC4'te roll, Dutch roll ve spiral bağlaşıyor; yanıt saf birinci mertebe değil.
- **LEF kontrolü:** Kod her testte LEF'in 0–25° sınırlarına değmediğini kontrol ediyor. FC2'de LEF 0,53–0,83° arasında kaldı.

## 4. Berat'ın ilk sürümüne göre değişenler

Hesaplama altyapısı (trim, doğrusallaştırma, modlar) doğruydu ve korundu. Bağımsız kontrolle sonuçlar 10⁻⁶ düzeyinde aynı çıktı. Değişenler:

1. **Statik türevler** sabit LEF'li modelden alınıyordu; artık schedule'lı modelden. "FC4 statik kararsız" sonucu bu yüzden düzeldi.
2. **"CS-25" kontrolü** gerçek bir maddeye dayanmıyordu (ζ_sp > 0,3 gibi) ve noktaları "sağlamaz" diye etiketliyordu. Konu dokümanı bu ifadeyi yasaklıyor. Yerine gerçek maddeler (C1–C5) geldi.
3. **MIL eşikleri** asıl metne göre tamamlandı:
   - Dutch roll Kat. A (CO) için ζ ≥ 0,4.
   - |φ/β| düzeltmesi.
   - CAP'te Level 2 ve 3'ün ortak alt sınırı; FC4'ün "Level 3 sağlanmıyor" sonucu buradan çıktı.
4. **Doğrulama girişi:** 0,5°'lik stabilator doublet'i FC2'de α'yı 0,52° düşürüp LEF'i 0° sınırına dayatıyordu. "Küçük bozuntu" koşulu bozulduğu için hata tepe değerin %5'iydi. 0,2°'lik girişle hata %0,5'e indi.
5. **Roll τ karşılaştırması:** Özdeğer, nonlinear yanıttan yapılan tahminle karşılaştırılıyordu. Artık iki yanıt da aynı yöntemle ölçülüyor ve linear modelde actuator var.
6. **Kod düzeni:**
   - Tek ana betik `run_FP.m`.
   - `clear` ve bütün uyarıları kapatan satır kaldırıldı; yalnızca zararsız tek bir Simulink uyarısı kapatılıyor (midterm'deki gibi).
   - Sabitler modelden alınıyor.
   - Rapor tabloları koddan yazılıyor.

## 5. Sınırlamalar

- **Bare airframe:** Gerçek F-16 fly-by-wire kontrol sistemiyle uçuyor. Sonuçlar kontrol sistemi olmayan uçağın niteliklerini gösteriyor; MIL-F-8785C ise kontrol sistemli uçağı kastediyor.
- **Stick ve kuvvet dinamiği yok:** "Kumandalar serbest" durumları ve stick force eğimleri (CS 25.173(c)) değerlendirilemedi.
- **CS-25 bir nakliye uçağı standardı:** F-16'ya uygulanması sadece karşılaştırma amaçlı.
- **Kategori C** (yaklaşma, iniş) ızgarada yok.
- **CAP için n/α yaklaşık:** −V_T·a₂₂/g olarak alındı. Bütün noktalarda n/α > 3,6 olduğu için Şekil 1'deki frekans tabanları devreye girmiyor.

## 6. Dosyalar

Dosya listesi `README_Final.md`'de. Standartların nereden indirileceği `reference/standards/README.md`'de.
