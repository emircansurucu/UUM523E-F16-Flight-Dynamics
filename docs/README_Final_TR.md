# Final Projesi 4: F-16'nın Uçuş ve İdare Niteliklerinin Değerlendirilmesi

UUM523E İleri Uçuş Dinamiği, İTÜ, Güz 2026 — Grup 2
Dilan Gelturan, Emirhan Oskay, Emircan Sürücü, Berat Alku

Bu dosya final projesinin ayrıntılı Türkçe açıklamasıdır: ne yapıldı, neden yapıldı ve hangi sonuçlar çıktı. Teslim edilecek kısa İngilizce README `README_Final.md`, rapor `reports/final/FP_Group2_Report.pdf`. Bütün sayılar `run_FP` çıktısından alındı.

## 1. Konu ve soru

Konumuz "Standards & Regulations for Flying Qualities of Piloted Aircraft" (Grup 1 ve 2). Konu dokümanı: `docs/homework/Project4_F16_Flying_Qualities_Assessment.pdf`.

**Ana soru:** F-16'nın uçuş ve idare nitelikleri küçük bir uçuş koşulu ızgarasında nasıl değişiyor, ve farklı standartlar aynı dinamik davranışı nasıl yorumluyor?

Doküman tam bir standart incelemesi ya da sertifikasyon iddiası istemiyor. En az iki kaynaktan seçilmiş, gerekçelendirilmiş ve sınırlı bir ölçüt seti istiyor. Ölçüt kendi uçak sınıfının dışında kullanılıyorsa bunun "karşılaştırma" olduğu açıkça yazılmalı. Örneğin F-16 için CS-25'e göre "non-compliant" denmez.

**Minimum teknik kriterler** ve karşılandıkları yer:

| Kriter | Nerede |
|---|---|
| En az 2 kaynaktan kriter/uygulanabilirlik matrisi | Bölüm 3.1, `reports/final/tables/criteria_matrix.tex`, rapor Bölüm II |
| Yaklaşık 6 trim ve doğrusallaştırma noktası | Bölüm 3.2, `trim.tex`, rapor Bölüm III |
| 5 modun tanımlanması | Bölüm 3.3, `modes.tex`, rapor Bölüm IV |
| Boyuna ve yanal ölçütlerle karşılaştırmalı değerlendirme | Bölüm 3.4, `static.tex`, `assessment.tex`, rapor Bölüm V |
| Sınırlayıcı ölçütü ve çerçeve farklarını gösteren harita | Bölüm 3.5, `map.tex`, `FP4_FHQ_Map.png`, rapor Bölüm VI.A |
| (Ek) Sorunların hangi Mach'ta başladığı | Bölüm 3.7, `FP4_MachSweep.png`, rapor Bölüm VI.B |
| 2 noktada doğrusal olmayan doğrulama | Bölüm 3.6, `validation.tex`, rapor Bölüm VI.C–D |

## 2. Çalıştırma

MATLAB'da proje klasörünü açıp `run_FP` yazmak yeterli. Toplam süre bilgisayara göre bir ile beş dakika arasında.

`run_FP` önce workspace'i temizler, sonra sırasıyla `fp4_trim_lin`, `fp4_modes_fq`, `fp4_validation` ve `fp4_mach_sweep` betiklerini çalıştırır. Raporun bütün şekil ve tablolarını yeniden üretir. Tek istisna `criteria_matrix.tex`; o elle yazıldı. `F16_6DOF.slx` (R2023a) kaydedilmez.

Rapor `reports/final/main.tex`'ten AIAA sınıfı `new-aiaa.cls` ile derlenir (Overleaf: "Preparation of Papers for AIAA Technical Conferences"). `run_FP` şekilleri `figures/` klasörüne yazar ve rapor için `reports/final/figures/` klasörüne kopyalar; tablolar `reports/final/tables/` altından `\input` ile alınır; yani `run_FP` sonrası rapor klasörü günceldir, elle kopyalama gerekmez.

Raporun birebir Türkçe çevirisi `reports/final_tr/` klasöründe (okumak için, teslim edilmez). Tabloları elle çevrildi; `run_FP` bunları güncellemez.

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

**MIL-F-8785C ölçütleri.** Eşikler standardın asıl metninden (everyspec.com kopyası) doğrulandı: Tablo IV, Tablo VI (CO ve GA satırı ve |φ/β| katsayıları 0,014 / 0,009 / 0,005), Tablo VII, Madde 3.2.1.2 ve Şekil 1–2 (CAP çizgileri ve frekans tabanları). Lecture 8'deki değerler de aynı.

| # | Madde | Level 1 eşiği (Kat. A / Kat. B) | Not |
|---|---|---|---|
| M1 | 3.2.2.1.2, Tablo IV: short period ζ | 0,35–1,30 / 0,30–2,00 | L2: 0,25–2,00 / 0,20–2,00; L3: ≥ 0,15 |
| M2 | 3.2.2.1.1, Şekil 1–2: CAP = ω_sp²/(n/α) | 0,28–3,6 ve ω_sp ≥ 1,0 / 0,085–3,6 | L2 alt sınırı 0,16 / 0,038. **Level 2 ve 3 aynı alt çizgiyi paylaşıyor** |
| M3 | 3.2.1.2: phugoid | ζ ≥ 0,04 | L2: ζ ≥ 0; L3: T₂ ≥ 55 s |
| M4 | 3.2.1.1: hız stabilitesi | Daha hızlı uçmak için nose-down kumanda | Trim δh–hız eğimiyle kontrol |
| M5 | 3.3.1.1, Tablo VI: Dutch roll | Kat. A (CO): ζ ≥ 0,4, ω ≥ 1,0 / Kat. B: ζ ≥ 0,08, ζω ≥ 0,15, ω ≥ 0,4 | ω²\|φ/β\| > 20 ise ζω sınırı artar. Diğer Kat. A görevleri için ζ ≥ 0,19, ζω ≥ 0,35 (Lecture 8'deki satır); iki satırda da sonuç aynı |
| M6 | 3.3.1.2, Tablo VII: roll mode τ_R | ≤ 1,0 s / ≤ 1,4 s | L2: 1,4 / 3,0 s; L3: 10 s |
| M7 | 3.3.1.3, Tablo VIII: spiral T₂ | ≥ 12 s / ≥ 20 s | Kararlı spiral doğrudan L1 |
| M8 | 3.3.6.1, 3.3.6.3: steady sideslip | C_nβ > 0, C_lβ < 0 | İşaret kontrolü |

Eşikler kodda tek yerde duruyor: `fp4_modes_fq.m`'nin sonundaki seviye fonksiyonları (`levSP`, `levCAP`, `levPH`, `levDR`, `levRoll`, `levSpiral`), her biri kendi maddesinin yanında.

**CS-25 ölçütleri (karşılaştırmalı):**

| # | Madde | Gereksinim | Modelde |
|---|---|---|---|
| C1 | 25.161(c)(3) | Düz uçuşta boyuna trim | Trim artıkları, kumanda payları |
| C2 | 25.171, 25.173 | Yavaşlamak için çekme, hızlanmak için itme; eğim ≥ 4 N / 11,2 km/h | Stick force yok; sadece işaret (δh eğimi, C_mα) |
| C3 | 25.177 | Pozitif yönsel kararlılık; yanal kararlılık negatif olmamalı | C_nβ, C_lβ |
| C4 | 25.181(a) + AC 25-7D | Short period "heavily damped": yaklaşık 2 çevrimde 1/10 genlik | ζ_sp ≥ 0,18 |
| C5 | 25.181(b) | Dutch roll "positively damped" | ζ_d > 0 |

C4'teki 0,18: iki çevrimde genlik oranı exp(−4πζ/√(1−ζ²)) = 0,1 koşulundan çıkıyor.

CS-25'te phugoid, roll mode, spiral ve CAP için hiçbir gereksinim yok. Bu, iki çerçeve arasındaki en önemli farklardan biri.

### 3.2 Adım 2–3: Uçuş koşulları, trim ve doğrusallaştırma (`fp4_trim_lin.m`)

**Izgara seçimi.** Konu dokümanı "two altitudes and three airspeeds, remaining inside the validated model envelope" diyor. TP-1538 aero tablolarında Mach bağımlılığı yok (breakpoint'ler sadece α, β, δh), yani sıkıştırılabilirlik etkisi modelde hiç yok. Model HW2 ve Midterm'de en fazla M = 0,6'da trimlendi, doğrusallaştırıldı ve benzetildi. Bu yüzden ızgara M = 0,35 / 0,50 / 0,60 seçildi. (İlk sürümde M = 0,8 de vardı; bkz. Bölüm 4.)

| ID | h [ft] | M | V_T [m/s] | q̄ [kPa] | α [°] | δ_T [%] | δ_h [°] | δ_lef [°] |
|---|---|---|---|---|---|---|---|---|
| FC1 | 5000 | 0,35 | 117,0 | 7,23 | 6,20 | 15,5 | −5,01 | 9,23 |
| FC2 | 5000 | 0,50 | 167,2 | 14,76 | 2,33 | 19,2 | −2,73 | 3,08 |
| FC3 | 5000 | 0,60 | 200,6 | 21,26 | 1,12 | 24,6 | −2,05 | 0,72 |
| FC4 | 20 000 | 0,35 | 110,4 | 3,99 | 11,76 | 32,7 | −7,60 | 16,90 |
| FC5 | 20 000 | 0,50 | 157,8 | 8,14 | 5,34 | 25,3 | −4,38 | 7,24 |
| FC6 | 20 000 | 0,60 | 189,3 | 11,72 | 3,26 | 26,4 | −3,14 | 3,66 |

**Doğrulama.** Konu dokümanı "solver convergence flag doğrulama değildir" diyor. Bu yüzden trim üç bağımsız yoldan kontrol edildi:
1. **Türev artıkları:** Trim noktasında hız ivmesi ≤ 9,3×10⁻⁸ m/s², açısal türevler ≤ 1,7×10⁻⁷.
2. **Sınırlar:**
   - Stabilator sınırına en az 17,4° pay var (FC4).
   - Throttle her noktada %33'ün altında, yani afterburner (%77 üstü) kullanılmıyor.
   - LEF 0,7°–16,9° arasında; hiçbir noktada sınıra dayanmıyor. Bu yüzden schedule'lı ve sabit LEF'li modeller her noktada farklı.
3. **10 saniyelik doğrusal olmayan benzetim:** Kumandalar trimde sabitken α en fazla 2,4×10⁻⁶°, hız en fazla 7×10⁻⁵ m/s değişiyor.

Her noktada iki doğrusal model çıkarılıyor:
- **`A_LEF`:** LEF schedule'ı izliyor. Bütün değerlendirmeler bununla yapıldı, çünkü uçak gerçekte böyle uçuyor. Midterm geri bildirimi de bunu istiyordu.
- **`A_Fixed`:** LEF trimde sabit. Sadece LEF'in statik kararlılığa etkisini göstermek için kullanıldı.

### 3.3 Adım 4: Modlar (`fp4_modes_fq.m`, `fp4_identify_modes.m`)

**Tanımlama yöntemi:** Her özdeğerin eigenvector'ündeki boyuna pay hesaplanıyor; ΔV_T, 1/V_T ile ölçekleniyor.
- Payı en büyük dört kök boyuna modlar. Bunlardan büyüğü short period, küçüğü phugoid.
- Yanal köklerden kompleks çift Dutch roll, hızlı gerçel kök roll mode, yavaş gerçel kök spiral.

Düz uçuşta boyuna ve yanal hareket tamamen ayrık; paylar tam olarak 1 ve 0 çıktı, yani atama tartışmasız. Beklenmeyen bir durumda kod hata veriyor; örneğin short period iki gerçel köke ayrılırsa.

| ID | Short period ω_n / ζ | Phugoid ω_n / ζ / T [s] | Dutch roll ω_n / ζ | Roll τ [s] | Spiral t½ [s] |
|---|---|---|---|---|---|
| FC1 | 2,03 / 0,465 | 0,111 / 0,076 / 56,6 | 2,47 / 0,150 | 0,482 | 43,4 |
| FC2 | 2,67 / 0,479 | 0,081 / 0,103 / 78,4 | 3,20 / 0,131 | 0,301 | 49,1 |
| FC3 | 3,15 / 0,482 | 0,070 / 0,125 / 89,9 | 3,75 / 0,126 | 0,241 | 65,8 |
| FC4 | 0,79 / 0,749 | 0,093 / 0,059 / 67,3 | 2,19 / 0,140 | 1,067 | 73,9 |
| FC5 | 2,07 / 0,374 | 0,086 / 0,081 / 73,3 | 2,58 / 0,117 | 0,561 | 48,9 |
| FC6 | 2,33 / 0,386 | 0,074 / 0,086 / 85,6 | 2,92 / 0,108 | 0,441 | 54,5 |

Bütün modlar kararlı. Özdeğerler ve t½ değerleri `modes.tex`'te.

**Eğilimler:** Hızlı modlar dinamik basınçla ölçekleniyor. Aynı irtifada hız arttıkça short period ve Dutch roll frekansı artıyor, roll τ kısalıyor. 20 000 ft'te q̄, aynı Mach'taki 5000 ft değerinin yaklaşık %55'i; bu yüzden modlar daha yavaş ve short period sönümü daha düşük (FC5–FC6'da 0,37–0,39).

**Fizik kontrolü** (yaklaşık formüllerle):
- **Short period:** α–q iki serbestlik dereceli yaklaşım her noktada %1 içinde.
- **Phugoid:** Lanchester formülü (ω ≈ √2·g/V) beş noktada %7 içinde. FC4'te fark büyük: 0,125 ve 0,093.
- **Roll mode:** τ ≈ −1/L_p beş noktada %10 içinde. FC4'te 0,81 s ve 1,07 s.

FC4'teki sapmalar hata değil. FC4 yüksek α (11,8°) ve düşük dinamik basınç noktası:
- Lanchester küçük drag ve küçük α varsayıyor.
- −1/L_p ise roll'u yaw'dan bağımsız kabul ediyor.

Yüksek α'da iki varsayım da bozuluyor.

### 3.4 Adım 5: Ölçütlerin uygulanması (`fp4_modes_fq.m`)

**Statik türevler** (schedule'lı modelden; sabit LEF karşılaştırma için; tablo `static.tex`):

| ID | C_mα (schedule / sabit) | C_lβ | C_nβ | dδh/dV_T [°/(m/s)] | n/α [g/rad] | CAP | ω²\|φ/β\| |
|---|---|---|---|---|---|---|---|
| FC1 | −0,392 / −0,288 | −0,140 | 0,213 | 0,045 | 8,54 | 0,483 | 15,3 |
| FC2 | −0,325 / −0,236 | −0,109 | 0,217 | 0,035 | 16,23 | 0,438 | 22,5 |
| FC3 | −0,312 / −0,227 | −0,095 | 0,220 | 0,020 | 23,14 | 0,428 | 27,3 |
| FC4 | **−0,062 / +0,097** | −0,172 | 0,207 | 0,068 | 4,73 | **0,131** | 12,1 |
| FC5 | −0,380 / −0,280 | −0,138 | 0,212 | 0,057 | 9,51 | 0,450 | 18,1 |
| FC6 | −0,331 / −0,239 | −0,120 | 0,216 | 0,039 | 12,97 | 0,418 | 21,9 |

- **LEF etkisi:** Schedule'lı LEF C_mα'yı 0,09–0,16 daha negatif yapıyor; flap, α arttıkça burnu aşağı iten bir moment veriyor.
- **Statik marj** (−C_mα/C_Lα, schedule / sabit LEF, % c̄): FC1 10,2 / 7,2; FC2 9,0 / 6,2; FC3 8,8 / 6,0; FC4 **1,6 / −2,5**; FC5 10,0 / 7,0; FC6 9,2 / 6,3.
- **FC4:** C_mα yalnızca LEF sabitken pozitif çıkıyor. Uçak schedule ile uçtuğu için FC4 statik kararlı, ama statik marjı ızgaranın en küçüğü.
- **CAP neden FC4'te düşük:** ω_sp² ≈ a₂₂a₃₃ − a₂₃a₃₂; ilk terim sönümden, ikincisi M_α'dan geliyor. Beş noktada M_α'nın payı %78–87, yani CAP statik marjı izliyor. FC4'te M_α neredeyse yok oluyor ve payı %48'e iniyor; ω_sp² küçülüyor, CAP de.
- **Hız stabilitesi:** dδh/dV_T her noktada pozitif. Daha hızlı uçmak için daha fazla nose-down stabilator gerekiyor, yani stabil (M4, C2).

**Seviyeler:**

| | MIL Kat. A (hava muharebesi) | MIL Kat. B (seyir) | CS-25 (karşılaştırma) |
|---|---|---|---|
| Short period ζ | L1 (FC5, FC6 sınıra yakın: +%7, +%10) | L1 | Heavily damped (ζ 0,37–0,75 ≥ 0,18) |
| CAP | L1; **FC4: Level 3 sağlanmıyor** (0,131 < 0,16) | L1 | Gereksinim yok |
| Phugoid | L1 | L1 | Gereksinim yok |
| Dutch roll | **L2, her noktada** (ζ 0,11–0,15 < 0,4 ve < 0,19) | L1 | Positively damped |
| Roll mode | L1; **FC4: L2** (1,07 s > 1,0 s) | L1 | Gereksinim yok |
| Spiral | L1 (hepsi kararlı) | L1 | Gereksinim yok |
| Statik (M4, M8 / C1–C3) | Sağlanıyor | Sağlanıyor | Sağlanıyor |

|φ/β| düzeltmesi FC2, FC3 ve FC6'da Dutch roll'un ζω sınırını yükseltiyor (ω²|φ/β| = 22–27, sınır en fazla 0,25), ama gerçek ζω değerleri (0,32–0,47) bunu da sağlıyor; seviyeler değişmiyor.

**Ek tarama:** Lecture 8'deki Weissman ölçütüne göre her nokta Region A'da (C_nβ,dyn 0,23–0,44, LCDP ≈ 0,24). Bu bir tasarım taraması, gereksinim değil.

**Seviyeler ne demek:** MIL-F-8785C Madde 3.1.10.1 ve Tablo II, arızasız uçaktan Operational Flight Envelope içinde Level 1, Service Flight Envelope içinde Level 2 istiyor. Kat. A'da Level 2 çıkması, uçağın muharebe için ancak daha geniş zarfta kabul edilebilir olduğu anlamına geliyor. FC4 ise iki zarfta da yetersiz.

### 3.5 Adım 6: Uçuş koşulu haritası

Her noktada en kötü MIL seviyesi ve onu belirleyen ölçüt. Bütün ölçütler Level 1 ise, sınıra en yakın ölçüt yüzde payıyla verildi (`map.tex`, `figures/FP4_FHQ_Map.png`).

| ID | MIL Kat. A | MIL Kat. B | MIL Kat. A ile CS-25'in farklı okuduğu yerler |
|---|---|---|---|
| FC1 | L2, Dutch roll | L1, SP sönümü +%55 | DR: L2, CS-25 sağlanıyor |
| FC2 | L2, Dutch roll | L1, SP sönümü +%60 | DR |
| FC3 | L2, Dutch roll | L1, Dutch roll +%58 | DR |
| FC4 | **Level 3 sağlanmıyor, CAP** | L1, roll mode +%24 | CAP ve roll: MIL'e göre sorunlu, CS-25'te gereksinim yok; DR |
| FC5 | L2, Dutch roll | L1, SP sönümü +%25 | DR |
| FC6 | L2, Dutch roll | L1, SP sönümü +%29 | DR |

**Yorum:**
- **Kategori A'da** sınırlayıcı ölçüt her noktada Dutch roll sönümü. Bu, yaw damper ihtiyacını gösteriyor.
- **FC4'te** ayrıca CAP var: düşük dinamik basınç ve yüksek α'da statik pay küçük, short period yavaş.
- **Kategori B'de** her şey Level 1. Sınıra en yakın ölçütler FC4'teki roll mode (+%24) ve FC5'teki SP sönümü (+%25); ikisi de 20 000 ft'te.
- **Değerlendirme düşük hız / yüksek irtifaya doğru kötüleşiyor**, yani düşük q̄ ve yüksek α'ya doğru.
- **CS-25** bu sorunların hiçbirini yakalamıyor. Ya ilgili gereksinimi yok (CAP, roll mode) ya da gereksinimi çok daha gevşek (Dutch roll için sadece pozitif sönüm). Bu "F-16 CS-25'e göre daha iyi" demek değil; iki çerçeve farklı şeyleri ölçüyor.

### 3.6 Adım 6: Doğrusal olmayan doğrulama (`fp4_validation.m`)

FC2 (5000 ft, M 0,50) iyi davranan nokta, FC4 sınırlayıcı nokta. İkisi de aynı küçük girişlerle uyarıldı:
- 0,2°'lik stabilator doublet'i: short period;
- 2°'lik rudder doublet'i: Dutch roll;
- −0,5°'lik aileron pulse'ı: roll yanıtı (linear–nonlinear uyumu);
- roll modu eigenvector'ü boyunca başlangıç koşulu (p₀ = 2 °/s, kumandalar trimde): roll τ.

Doğrusal benzetime nonlinear modeldeki actuator gecikmesi (τ = 0,0495 s) eklendi. Böylece iki model arasında sadece doğrusallaştırma farkı kalıyor.

**Roll τ neden eigenvector testiyle ölçülüyor:** Aileron girişi roll, Dutch roll ve spiral modlarını birlikte uyarıyor; özellikle FC4'te yanıt saf birinci mertebe değil. Başlangıç koşulu roll modu eigenvector'ü boyunca verilince doğrusal yanıt tam olarak p₀·e^(λt) oluyor. Nonlinear yanıtta p'nin p₀/e'ye düştüğü süre doğrudan özdeğerle karşılaştırılabiliyor.

| ID | q hatası (tepenin %'si) | Dutch roll ω_n (özdeğer / linear / nonlinear) | Dutch roll ζ | p hatası (tepenin %'si) | Roll τ [s] (özdeğer / nonlinear) |
|---|---|---|---|---|---|
| FC2 | %0,4 | 3,20 / 3,20 / 3,20 | 0,131 / 0,126 / 0,126 | %0,2 | 0,301 / 0,301 |
| FC4 | %0,1 | 2,19 / 2,19 / 2,19 | 0,140 / 0,154 / 0,154 | %0,5 | 1,067 / 1,070 |

- **Linear ve nonlinear yanıtlar örtüşüyor:** fark tepe değerin en fazla %0,5'i.
- **Roll τ:** nonlinear model özdeğeri %0,3 içinde veriyor. FC4'teki Level 2 roll modu doğrusallaştırmadan gelen bir şey değil, uçağın kendisinin özelliği.
- **Dutch roll ζ'daki %4 ve %10 fark** yöntemden geliyor (β'da roll ve spiral katkısı da var). Linear ve nonlinear yanıt aynı değeri verdiği için bu bir doğrusallaştırma hatası değil.
- **LEF kontrolü:** Kod her testte LEF'in 0–25° sınırlarına değmediğini kontrol ediyor. FC2'de LEF 2,9–3,2°, FC4'te 16,7–16,9° arasında kaldı.

### 3.7 Adım 6 (ek): Mach taraması (`fp4_mach_sweep.m`)

Altı noktalı ızgara FC4'ün sorunlu olduğunu gösteriyor, ama sorunun nerede başladığını göstermiyor. Bu yüzden iki irtifada M = 0,35–0,60 arası küçük adımlarla (5000 ft'te 0,025, 20 000 ft'te 0,0125) trim ve doğrusallaştırma tekrarlandı (`figures/FP4_MachSweep.png`).

| 20 000 ft | α [°] | Statik marj [% c̄] | CAP | τ_R [s] |
|---|---|---|---|---|
| M 0,3500 (FC4) | 11,76 | 1,6 | 0,131 | 1,067 |
| M 0,3625 | 10,96 | 0,8 | 0,100 | 1,005 |
| M 0,3750 | 10,24 | 0,1 | 0,070 | 0,948 |
| M 0,3875 | 9,56 | 10,7 | 0,483 | 0,892 |

- **Dutch roll:** Bütün aralıkta ζ_d = 0,11–0,15. Yaw damper ihtiyacı uçuş koşuluna bağlı değil.
- **Roll mode:** τ_R yumuşak değişiyor, M 0,364'te 1,0 s sınırını geçiyor.
- **CAP:** Kademeli değil, α = 10°'yi geçince (M 0,379) aniden düşüyor. Sebep TP-1538'in C_m tablosu: 5°–10° arasında eğim kararlı, 10°–15° arasında LEF sabitken kararsız (C_mα −0,30 ve +0,13).
- **En kötü nokta FC4 değil**, α = 10°'nin hemen üstü. M 0,375'te short period iki gerçel köke ayrılıyor (−0,53 ve −0,71) ve CAP, Kat. B Level 1 sınırının (0,085) da altına iniyor. Yani "Kat. B her noktada Level 1" cümlesi altı ızgara noktası için doğru, aralarındaki her hız için değil.
- **Dikkat:** α = 10° üstünde kararlılığın azalması ölçülen veriden geliyor, ama tek bir Mach'ta sıçraması tablonun 5° aralıklı ve lineer interpolasyonlu olmasından. Gerçek uçakta geçiş 10° civarına yayılır.
- 5000 ft'te α en fazla 6,2°, bu yüzden böyle bir düşüş yok.

## 4. Değişiklik geçmişi

### 4.1 Berat'ın ilk sürümüne göre değişenler

Hesaplama altyapısı (trim, doğrusallaştırma, modlar) doğruydu ve korundu. Bağımsız kontrolle sonuçlar 10⁻⁶ düzeyinde aynı çıktı. Değişenler:

1. **Statik türevler** sabit LEF'li modelden alınıyordu; artık schedule'lı modelden. "FC4 statik kararsız" sonucu bu yüzden düzeldi.
2. **"CS-25" kontrolü** gerçek bir maddeye dayanmıyordu (ζ_sp > 0,3 gibi) ve noktaları "sağlamaz" diye etiketliyordu. Konu dokümanı bu ifadeyi yasaklıyor. Yerine gerçek maddeler (C1–C5) geldi.
3. **MIL eşikleri** asıl metne göre tamamlandı:
   - Dutch roll Kat. A (CO) için ζ ≥ 0,4.
   - |φ/β| düzeltmesi.
   - CAP'te Level 2 ve 3'ün ortak alt sınırı; FC4'ün "Level 3 sağlanmıyor" sonucu buradan çıktı.
4. **Doğrulama girişi:** 0,5°'lik stabilator doublet'i α'yı düşürüp LEF'i 0° sınırına dayatıyordu. "Küçük bozuntu" koşulu bozulduğu için hata tepe değerin %5'iydi. 0,2°'lik girişle hata %0,5'in altına indi.
5. **Kod düzeni:**
   - Tek ana betik `run_FP.m`.
   - Bütün uyarıları kapatan satır kaldırıldı; yalnızca zararsız tek bir Simulink uyarısı kapatılıyor (midterm'deki gibi).
   - Sabitler modelden alınıyor.
   - Rapor tabloları koddan yazılıyor.

### 4.2 Son düzeltmeler (rapor öncesi)

1. **Izgara M ≤ 0,6'ya çekildi.** İlk sürümde FC3 ve FC6 M = 0,8'deydi. Aero verisinde Mach etkisi olmadığı ve ders boyunca en fazla M = 0,6 kullanıldığı için bu noktalar "validated model envelope" dışındaydı. Yeni ızgara M = 0,35 / 0,50 / 0,60. Eski M = 0,6 noktaları (eski FC2 ve FC5, yeni FC3 ve FC6) birebir aynı sonuçları veriyor. Bir yan etki olarak hiçbir noktada LEF artık sınırda değil.
2. **Roll τ doğrulaması düzeltildi.** Eski yöntem aileron pulse yanıtında %63,2 süresini ölçüyordu ve FC4'te özdeğer 1,067 s'ye karşı ≈ 0,59 s veriyordu. README farkı kısmen actuator gecikmesine bağlıyordu, ama gecikme ölçülen süreyi uzatır, kısaltamaz; asıl sebep roll, Dutch roll ve spiral bağlaşımıydı. Artık roll τ, eigenvector başlangıç koşuluyla ölçülüyor (Bölüm 3.6) ve fark %0,3. Aileron pulse'ı sadece linear–nonlinear uyumu (RMSE) için kaldı. Yeni şekil: `figures/FP4_Val_RollMode.png`.
3. **`fp4_config.m` temizlendi.** İçinde kullanılmayan ve kodla çelişen eşikler vardı (Kat. A Dutch roll için 0,19, oysa kod 0,4 kullanıyor; CAP eşikleri `MIL1797A` adıyla). Artık sadece ızgara ve x_cg var; eşikler `fp4_modes_fq.m`'deki seviye fonksiyonlarında.
4. **Workspace kırılganlığı giderildi.** Betikler ortak workspace'te çalıştığı için önceden kalan bir değişken (örneğin `c`) `fp4_trim_lin`'i bozuyordu. `run_FP` artık `clearvars` ile başlıyor ve `fp4_trim_lin` koşul yapısını her noktada sıfırdan kuruyor.
5. **Statik türev tablosu** (`static.tex`) artık koddan üretiliyor.
6. **Şekil düzeltmeleri:** Yavaş mod panelinde spiral kökü eksen kenarına yapışıyordu; CAP şeklinde lejant ve etiketler çakışıyordu.
7. **Rapor yazıldı:** `reports/final/main.tex` (AIAA, Midterm raporuyla aynı biçim), 13 sayfa, derleme uyarısız.
8. **MIL-F-8785C eşikleri asıl metinden doğrulandı** (Bölüm 3.1). Kaynakça tarihleri resmî sayfalardan kontrol edildi (CS-25 Amdt 27: Aralık 2021; AC 25-7D: Mayıs 2018; MIL-STD-1797A: Ocak 1990).
9. **R2023a uyumu:** Kodda R2023a'dan yeni bir fonksiyon yok (en yenileri `xline`/`yline`, R2018b). Model R2023a formatında kayıtlı. Testler R2024b'de yapıldı; makinede R2023a yok.
10. **Teslim paketi** hazırlandı (Bölüm 5).

### 4.3 Rapor düzenlemesi (28–29 Aralık)

1. **Mach taraması eklendi** (Bölüm 3.7): yeni betik `fp4_mach_sweep.m`. Mod tanımlama ve atmosfer hesabı ortak kullanılabilsin diye `fp4_identify_modes.m` ve `fp4_condition.m` dosyalarına taşındı; eski sonuçlar değişmedi.
2. **Statik marj** `static.tex`'e, **mühendislik yorumu sütunu** `assessment.tex`'e eklendi.
3. **CAP açıklaması düzeltildi:** "CAP statik marja orantılı" ifadesi FC4 için geçerli değildi (Bölüm 3.4).
4. **Doğrulama şekilleri:** Longitudinal ve Lateral şekilleri tek şekilde birleşti (`FP4_Val_Responses.png`).
5. **Rapor metni:** Giriş birincil kaynaklarla yeniden yazıldı, abstract kısaldı, maddeli listeler paragrafa çevrildi, Operational/Service zarf açıklaması eklendi. **PDF Overleaf'te yeniden derlenmeli.**
6. **Türkçe çeviri:** `reports/final_tr/` eklendi (teslim edilmez).
7. **Klasör düzeni:** m-dosyaları `fp4/` ve `lib/`, model `model/`, sonuçlar `results/`, rapor `reports/final/` altına taşındı; `run_FP.m` kökte kaldı ve bu klasörleri MATLAB yoluna kendisi ekliyor. Taşımadan sonra `run_FP` 132 s'de hatasız bitti, tablolar ve model dosyası değişmedi.

## 5. Teslim paketi (Ninova)

Repo kökündeki `FP_Group2_Submission/` klasörü ve `FP_Group2_Submission.zip`, Ninova'ya yüklenecek dosyaları içerir. İkisi de git dışında (`.gitignore`); repodaki dosyalardan kopyalanarak kurulur. Eski ödevlerin dosyaları, `F16_6DOF_R2024b.slx`, `reference/bhattacharya-f16/` ve bu Türkçe README pakette yok.

İçerik: `README.md` (= `README_Final.md`), `run_FP.m`, `fp4/`, `lib/`, `model/F16_6DOF.slx` (R2023a), `data/` altındaki iki veri dosyası, `figures/FP4_*.png`, `results/FP4_*.mat`, `reports/final/` (rapor PDF'i, `main.tex`, tablolar, şekiller) ve `reference/standards/README.md`.

Paket boş bir klasörde, repo MATLAB yolunda değilken çalıştırıldı: `run_FP` 43 s'de uyarısız bitti, bütün şekil ve tabloları üretti, tablolar repodakilerle birebir aynı çıktı ve model dosyası değişmedi.

**Paket yeniden kurulmalı:** Yukarıdaki sonuç 21 Aralık sürümüne ait; Bölüm 4.3'teki değişikliklerden sonra paket yeni klasör düzeniyle baştan kurulmalı ve boş bir klasörde bir kez daha denenmeli. Sunumun PDF ve pptx dosyalarını (`presentation/FP_Group2_Presentation_EN`) da pakete ekleyin.

## 6. Sınırlamalar

- **Bare airframe:** Gerçek F-16 fly-by-wire kontrol sistemiyle uçuyor. Sonuçlar kontrol sistemi olmayan uçağın niteliklerini gösteriyor; MIL-F-8785C ise kontrol sistemli uçağı kastediyor. Sonuçlar, uçağın hangi artırıma (yaw damper, pitch augmentation) ihtiyaç duyduğunu gösteriyor.
- **Stick ve kuvvet dinamiği yok:** "Kumandalar serbest" durumları ve stick force eğimleri (CS 25.173(c)) değerlendirilemedi.
- **Model zarfı:** Aero verisinde Mach etkisi yok; ızgara bu yüzden M ≤ 0,6. Tek konfigürasyon, kütle ve CG incelendi.
- **CS-25 bir nakliye uçağı standardı:** F-16'ya uygulanması sadece karşılaştırma amaçlı.
- **Kategori C** (yaklaşma, iniş) ızgarada yok.
- **CAP için n/α yaklaşık:** −V_T·a₂₂/g olarak alındı. Bütün noktalarda n/α > 3,6 olduğu için Şekil 1'deki frekans tabanları devreye girmiyor.

## 7. Dosyalar

Dosya listesi `README_Final.md`'de. Standartların nereden indirileceği `reference/standards/README.md`'de.
