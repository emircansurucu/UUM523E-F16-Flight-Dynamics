# Final Projesi 4 (FP4) — F-16 Modal Karakterizasyon ve Uçuş/İdare Nitelikleri (F&HQ) Değerlendirmesi

Bu doküman, **F-16** uçağı için (NASA TP-1538 aerodinamik veri tabloları, nominal ağırlık merkezi $x_{cg} = 0.25\bar{c}$, düz ve yatay uçuş) gerçekleştirilen MATLAB/Simulink analiz sürecini, trim ve doğrusallaştırma sonuçlarını, modal karakterizasyonu, Uçuş ve İdare Nitelikleri (F&HQ) değerlendirmesini ve 6-DOF doğrusal olmayan doğrulama sonuçlarını özetler.

## 1. Depo Yapısı ve Çalıştırma Sırası

Tüm FP4 kodları `final` dalının ana dizininde yer alır ve temel 6-DOF model dosyalarını (`F16_6DOF.slx`, `init_F16.m`, `trim_F16.m`, `linearize_F16.m`, `sim_F16.m`) yeniden kullanır.

MATLAB komut penceresinde kodları şu sırayla çalıştırın:

1. **`fp4_config.m`** — 6 uçuş noktasından oluşan zarf ızgarasını ve F&HQ ölçüt eşiklerini tanımlar.

2. **`fp4_trim_lin.m`** — Trim durumlarını ve doğrusallaştırılmış durum-uzay matrislerini (`A_LEF`, `B_LEF` tarifeli LEF ile; `A_Fixed`, `B_Fixed` sabit LEF ile) hesaplar ve **`FP4_TrimLin.mat`** dosyasına kaydeder.

3. **`fp4_modes_fq.m`** — 5 temel modu çıkarır; kararlılık türevlerini, CAP değerini, Weissman ayrılma (departure) metriklerini ve MIL-F-8785C / MIL-STD-1797A / CS-25 değerlendirmelerini hesaplar; **`FP4_ModesFQ.mat`** dosyasını kaydeder ve `figures/` klasörüne kutup ile ölçüt grafiklerini çizer.

4. **`fp4_validation.m`** — Seçilen iki temsilci noktada (`FC2` ve `FC4`) doğrusal modelleri tam 6-DOF doğrusal olmayan Simulink modeli (`F16_6DOF`) ile doğrular; **`FP4_Validation.mat`** dosyasını kaydeder ve `figures/` klasörüne zaman yanıtı grafiklerini çizer.

## 2. Uçuş Zarfı ve Trim Sonuçları

Altı düz ve yatay uçuş koşulunda ($x_{cg} = 0.25\bar{c}$) tüm noktalar başarıyla trimlenmiştir (`Flag = 2`, tüm noktalarda maliyet $J < 1.5 \times 10^{-11}$):

| ID | $h$ \[ft\] | Mach | $V_T$ \[m/s\] | $\bar{q}$ \[Pa\] | $\alpha$ \[deg\] | $\delta_h$ \[deg\] | $\delta_{lef}$ \[deg\] | $\delta_T$ \[%\] | Maliyet $J$ | 
| ----- | ----- | ----- | ----- | ----- | ----- | ----- | ----- | ----- | ----- | 
| **FC1** | 5000 | 0.35 | 117.02 | 7232.8 | 6.200 | \-5.008 | 9.230 | 15.50 | $1.98 \times 10^{-12}$ | 
| **FC2** | 5000 | 0.60 | 200.60 | 21255.5 | 1.123 | \-2.049 | 0.717 | 24.65 | $3.40 \times 10^{-12}$ | 
| **FC3** | 5000 | 0.80 | 267.47 | 37787.6 | 0.010 | \-1.588 | 0.000 | 42.85 | $9.77 \times 10^{-12}$ | 
| **FC4** | 20000 | 0.35 | 110.44 | 3989.8 | 11.761 | \-7.601 | 16.903 | 32.66 | $9.07 \times 10^{-14}$ | 
| **FC5** | 20000 | 0.60 | 189.33 | 11725.0 | 3.258 | \-3.138 | 3.663 | 26.36 | $1.48 \times 10^{-11}$ | 
| **FC6** | 20000 | 0.80 | 252.43 | 20844.4 | 1.125 | \-1.980 | 0.000 | 35.41 | $2.01 \times 10^{-12}$ | 

## 3. Modal Karakterizasyon (Tarifeli LEF)

8 durumlu doğrusallaştırılmış matrislerden (`A_LEF`) elde edilen özdeğer ve mod büyüklükleri:

| ID | Kısa Periyot ($\omega_n$ \[rad/s\], $\zeta$) | Fugoid ($\omega_n$ \[rad/s\], $\zeta$) | Dutch Roll ($\omega_n$ \[rad/s\], $\zeta$) | Yuvarlanma $\tau_r$ \[s\] | Spiral $\tau_s$ \[s\] | 
| ----- | ----- | ----- | ----- | ----- | ----- | 
| **FC1** | 2.03, 0.465 | 0.111, 0.076 | 2.47, 0.150 | 0.482 | 62.61 | 
| **FC2** | 3.15, 0.482 | 0.070, 0.125 | 3.75, 0.126 | 0.241 | 94.90 | 
| **FC3** | 3.73, 0.556 | 0.045, 0.247 | 4.93, 0.123 | 0.175 | 138.40 | 
| **FC4** | 0.79, 0.749 | 0.093, 0.059 | 2.19, 0.140 | 1.067 | 106.55 | 
| **FC5** | 2.33, 0.386 | 0.074, 0.086 | 2.92, 0.108 | 0.441 | 78.68 | 
| **FC6** | 2.66, 0.455 | 0.050, 0.095 | 3.71, 0.101 | 0.309 | 122.84 | 

## 4. Uçuş ve İdare Nitelikleri (F&HQ) Değerlendirmesi

Statik kararlılık türevleri ($C_{m_\alpha}$, $C_{l_\beta}$, $C_{n_\beta}$) ve Weissman ayrılma metrikleri ($C_{n\beta,\text{dyn}}$, $\text{LCDP}$) sabit LEF matrislerinden (`A_Fixed`, `B_Fixed`), dinamik F&HQ değerlendirmeleri ise tarifeli LEF modlarından hesaplanmıştır:

| ID | $C_{m_\alpha}$ | $C_{l_\beta}$ | $C_{n_\beta}$ | $n/\alpha$ \[g/rad\] | CAP \[rad/s\$^2$/g\] | MIL-8785C Kat. B (SP/Ph/DR/R/S) | MIL-8785C Kat. A (SP/Ph/DR/R/S) | CAP L1 (B/A) | Weissman ($C_{n\beta,\text{dyn}}$, LCDP) | CS-25 Ref | 
| ----- | ----- | ----- | ----- | ----- | ----- | ----- | ----- | ----- | ----- | ----- | 
| **FC1** | \-0.288 | \-0.140 | 0.213 | 8.54 | 0.483 | 1/1/1/1/1 | 1/1/2/1/1 | 1 / 1 | A (0.312, 0.238) | Sağlar | 
| **FC2** | \-0.227 | \-0.095 | 0.220 | 23.14 | 0.428 | 1/1/1/1/1 | 1/1/2/1/1 | 1 / 1 | A (0.232, 0.239) | Sağlar | 
| **FC3** | \-0.222 | \-0.081 | 0.222 | 44.48 | 0.313 | 1/1/1/1/1 | 1/1/2/1/1 | 1 / 1 | A (0.222, 0.239) | Sağlar | 
| **FC4** | +0.097 | \-0.172 | 0.207 | 4.73 | 0.131 | 1/1/1/1/1 | 1/1/2/2/1 | 1 / 0 | A (0.436, 0.235) | Sağlamaz | 
| **FC5** | \-0.239 | \-0.120 | 0.216 | 12.97 | 0.418 | 1/1/1/1/1 | 1/1/2/1/1 | 1 / 1 | A (0.261, 0.238) | Sağlar | 
| **FC6** | \-0.225 | \-0.095 | 0.220 | 24.15 | 0.292 | 1/1/1/1/1 | 1/1/2/1/1 | 1 / 1 | A (0.232, 0.239) | Sağlar | 

### Öne Çıkan Mühendislik Bulguları

* **MIL-F-8785C Kategori B (Seyir):** 6 uçuş noktasının tamamı 5 modun hepsinde **Seviye 1 (Level 1)** ölçütünü sağlamaktadır.

* **MIL-F-8785C Kategori A (Muharebe):** Kontrolsüz/çıplak gövdede Dutch roll sönümü 6 noktada da $\zeta_d \in [0.101, 0.150] < 0.19$ olduğu için **Seviye 2 (Level 2)** seviyesindedir; bu durum yaw damper ihtiyacını doğrudan ortaya koyar.

* **Kısıtlayıcı Uçuş Noktası (`FC4` — 20.000 ft, Mach 0.35,** $\alpha = 11.76^\circ$**):**

  * **Kategori A CAP** ($0.131 < 0.28$), **Kategori A Yuvarlanma** ($\tau_r = 1.067\text{ s} > 1.0\text{ s}$) ve $\omega_{n,sp} < 1.0\text{ rad/s}$ sınırlarının altında kalır.

  * Sabit LEF ile burun yukarı statik kararsızlık ($C_{m_\alpha} = +0.097\text{ rad}^{-1}$) gösterir ve sivil **CS-25** statik kararlılık referansını sağlamaz; buna karşın otomatik LEF tarifesi kısa periyot modunu dinamik olarak kararlı tutarak MIL-F-8785C Kategori B Seviye 1 geçişini sağlar.

* **Weissman Ayrılma Hassasiyeti:** 6 noktanın tamamı ayrılmaya dirençli **Bölge A** içerisindedir. `FC2` ve `FC6` noktaları yaklaşık aynı dinamik basınç ($\bar{q} \approx 21\text{ kPa}$) ve trim hücum açısına ($\alpha \approx 1.12^\circ$) sahip oldukları için grafikte üst üste binmektedir.

## 5. Doğrusal Olmayan 6-DOF Modal Doğrulama (`FC2` ve `FC4`)

Küçük genlikli kumanda girdileri (yatay kuyruk doublet $\mp 0.5^\circ$, istikamet dümeni doublet $\pm 2.0^\circ$, kanatçık darbesi $-0.5^\circ$) hem 8 durumlu doğrusal modele (`A_LEF`, `B_LEF`) hem de tam 6-DOF doğrusal olmayan Simulink modeline (`F16_6DOF`) uygulanmıştır:

| ID | Kısa Periyot $q$ RMSE \[deg/s\] | Dutch Roll $\omega_n$ (Doğrusal / 6-DOF) \[rad/s\] | Dutch Roll $\zeta$ (Doğrusal / 6-DOF) | Yuvarlanma $\tau_r$ (Doğrusal / 6-DOF) \[s\] | 
| ----- | ----- | ----- | ----- | ----- | 
| **FC2** | 0.141 | 3.75 / 3.72 | 0.126 / 0.124 | 0.241 / 0.326 | 
| **FC4** | 0.025 | 2.19 / 2.19 | 0.140 / 0.154 | 1.067 / 0.603\* | 

*\*`FC4` Yuvarlanma Zaman Sabiti Notu:* Doğrusal ve doğrusal olmayan yuvarlanma hızı $p(t)$ zaman yanıtları birbirini yakından takip etse de $\alpha = 11.76^\circ$ noktasındaki güçlü yanal-yönel (Yuvarlanma–Dutch Roll) bağlaşımı nedeniyle $p(t)$ saf birinci mertebe bir platoya oturmaz; bu nedenle basit %63.2 eşik kestirimi (`0.603 s`) gerçek modal zaman sabitini (`1.067 s`) tam yansıtmaz. Doğrusal ve doğrusal olmayan yanıtlar arasındaki küçük faz farkları ise `F16_6DOF` modelinde bulunan eyleyici dinamiğinden ($\tau = 0.0495\text{ s}$) kaynaklanır.