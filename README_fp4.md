# Final Project 4 (FP4) — F-16 Trim, Doğrusallaştırma, Modal ve Uçuş/İdare Nitelikleri Analizi

Bu doküman, **F-16** uçağı için (NASA TP-1538 aerodinamik verileri, nominal ağırlık merkezi $x_{cg} = 0.25\bar{c}$, kanat yatay düz uçuş) gerçekleştirilen MATLAB/Simulink analiz akışını, trim ve doğrusallaştırma sonuçlarını, modal karakteristikleri, Uçuş ve İdare Nitelikleri (F&HQ) değerlendirmelerini ve 6-DOF doğrusal olmayan doğrulama sonuçlarını özetler.

## 1. Uçuş Izgarası ve Çalıştırma Sırası

Tüm FP4 betikleri `final` dalının kök dizininde yer alır ve temel 6-DOF model dosyalarını (`F16_6DOF.slx`, `init_F16.m`, `trim_F16.m`, `linearize_F16.m`, `sim_F16.m`) kullanır.

MATLAB komut penceresinde şu sırayla çalıştırılır:

1. **`fp4_config.m`** — 6 uçuş noktasından oluşan uçuş ızgarasını ve F&HQ eşik değerlerini (`cfg`) tanımlar.
2. **`fp4_trim_lin.m`** — Trim durumlarını ve doğrusallaştırılmış durum-uzay matrislerini (`A_LEF`, `B_LEF` otomatik LEF tarifeli; `A_Fixed`, `B_Fixed` sabit LEF'li) hesaplar ve **`FP4_TrimLin.mat`** dosyasına kaydeder.
3. **`fp4_modes_fq.m`** — 5 temel özmodu çıkarır; kararlılık türevlerini, CAP, Weissman kalkış/savrulma metriklerini ve MIL-F-8785C / MIL-STD-1797A / CS-25 değerlendirmelerini hesaplar; **`FP4_ModesFQ.mat`** dosyasını ve `figures/` altındaki grafikleri oluşturur.
4. **`fp4_validation.m`** — `FC2` ve `FC4` noktalarında doğrusal modeli 6-DOF doğrusal olmayan Simulink modeli (`F16_6DOF`) ile zaman düzleminde doğrular; **`FP4_Validation.mat`** dosyasını ve doğrulama grafiklerini oluşturur.

## 2. Uçuş Noktaları ve Trim Sonuçları

Altı düz uçuş noktasında ($x_{cg} = 0.25\bar{c}$) trim çözümü tüm noktalarda başarıyla yakınsamıştır (`Flag = 2`, maliyet $J < 1.5 \times 10^{-11}$):

| ID | $h$ $[\text{ft}]$ | Mach | $V_T$ $[\text{m/s}]$ | $\bar{q}$ $[\text{Pa}]$ | $\alpha$ $[\text{deg}]$ | $\delta_h$ $[\text{deg}]$ | $\delta_{lef}$ $[\text{deg}]$ | $\delta_T$ $[\%]$ | Maliyet $J$ |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **FC1** | $5000$ | $0.35$ | $117.02$ | $7232.8$ | $6.200$ | $-5.008$ | $9.230$ | $15.50$ | $1.98 \times 10^{-12}$ |
| **FC2** | $5000$ | $0.60$ | $200.60$ | $21255.5$ | $1.123$ | $-2.049$ | $0.717$ | $24.65$ | $3.40 \times 10^{-12}$ |
| **FC3** | $5000$ | $0.80$ | $267.47$ | $37787.6$ | $0.010$ | $-1.588$ | $0.000$ | $42.85$ | $9.77 \times 10^{-12}$ |
| **FC4** | $20000$ | $0.35$ | $110.44$ | $3989.8$ | $11.761$ | $-7.601$ | $16.903$ | $32.66$ | $9.07 \times 10^{-14}$ |
| **FC5** | $20000$ | $0.60$ | $189.33$ | $11725.0$ | $3.258$ | $-3.138$ | $3.663$ | $26.36$ | $1.48 \times 10^{-11}$ |
| **FC6** | $20000$ | $0.80$ | $252.43$ | $20844.4$ | $1.125$ | $-1.980$ | $0.000$ | $35.41$ | $2.01 \times 10^{-12}$ |

## 3. Modal Karakteristikler (Otomatik LEF Tarifeli)

8 durumlu doğrusallaştırılmış matrislerden (`A_LEF`) elde edilen özdeğer ve mod parametreleri:

| ID | Kısa Periyot ($\omega_n$ $[\text{rad/s}]$, $\zeta$) | Fügoid ($\omega_n$ $[\text{rad/s}]$, $\zeta$) | Dutch Roll ($\omega_n$ $[\text{rad/s}]$, $\zeta$) | Yuvarlanma $\tau_r$ $[\text{s}]$ | Spiral $\tau_s$ $[\text{s}]$ |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **FC1** | $2.03$, $0.465$ | $0.111$, $0.076$ | $2.47$, $0.150$ | $0.482$ | $62.61$ |
| **FC2** | $3.15$, $0.482$ | $0.070$, $0.125$ | $3.75$, $0.126$ | $0.241$ | $94.90$ |
| **FC3** | $3.73$, $0.556$ | $0.045$, $0.247$ | $4.93$, $0.123$ | $0.175$ | $138.40$ |
| **FC4** | $0.79$, $0.749$ | $0.093$, $0.059$ | $2.19$, $0.140$ | $1.067$ | $106.55$ |
| **FC5** | $2.33$, $0.386$ | $0.074$, $0.086$ | $2.92$, $0.108$ | $0.441$ | $78.68$ |
| **FC6** | $2.66$, $0.455$ | $0.050$, $0.095$ | $3.71$, $0.101$ | $0.309$ | $122.84$ |

## 4. Uçuş ve İdare Nitelikleri (F&HQ) Özeti

Statik türevler ($C_{m_\alpha}$, $C_{l_\beta}$, $C_{n_\beta}$) ve Weissman kalkış/savrulma metrikleri ($C_{n\beta,\text{dyn}}$, $\text{LCDP}$) sabit LEF matrislerinden (`A_Fixed`, `B_Fixed`), dinamik nitelik puanları ise otomatik LEF tarifeli modlardan hesaplanmıştır:

| ID | $C_{m_\alpha}$ | $C_{l_\beta}$ | $C_{n_\beta}$ | $n/\alpha$ $[\text{g/rad}]$ | $\text{CAP}$ $[\text{rad/s}^2/\text{g}]$ | 8785C Kat. B (SP/Ph/DR/R/S) | 8785C Kat. A (SP/Ph/DR/R/S) | CAP S1 (B/A) | Weissman ($C_{n\beta,\text{dyn}}$, $\text{LCDP}$) | CS-25 Ref |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **FC1** | $-0.288$ | $-0.140$ | $0.213$ | $8.54$ | $0.483$ | $1/1/1/1/1$ | $1/1/2/1/1$ | $1 / 1$ | $\text{A}$ ($0.312$, $0.238$) | Sağlar |
| **FC2** | $-0.227$ | $-0.095$ | $0.220$ | $23.14$ | $0.428$ | $1/1/1/1/1$ | $1/1/2/1/1$ | $1 / 1$ | $\text{A}$ ($0.232$, $0.239$) | Sağlar |
| **FC3** | $-0.222$ | $-0.081$ | $0.222$ | $44.48$ | $0.313$ | $1/1/1/1/1$ | $1/1/2/1/1$ | $1 / 1$ | $\text{A}$ ($0.222$, $0.239$) | Sağlar |
| **FC4** | $+0.097$ | $-0.172$ | $0.207$ | $4.73$ | $0.131$ | $1/1/1/1/1$ | $1/1/2/2/1$ | $1 / 0$ | $\text{A}$ ($0.436$, $0.235$) | Sağlamaz |
| **FC5** | $-0.239$ | $-0.120$ | $0.216$ | $12.97$ | $0.418$ | $1/1/1/1/1$ | $1/1/2/1/1$ | $1 / 1$ | $\text{A}$ ($0.261$, $0.238$) | Sağlar |
| **FC6** | $-0.225$ | $-0.095$ | $0.220$ | $24.15$ | $0.292$ | $1/1/1/1/1$ | $1/1/2/1/1$ | $1 / 1$ | $\text{A}$ ($0.232$, $0.239$) | Sağlar |

### Temel Mühendislik Bulguları

- **MIL-F-8785C Kategori B (Seyir):** Tüm uçuş noktaları beş modun tamamında **Seviye 1** koşulunu sağlar.
- **MIL-F-8785C Kategori A (Muharebe):** Yükseltgesiz Dutch Roll sönümü tüm noktalarda **Seviye 2** ($\zeta_d \in [0.101, 0.150] < 0.19$) düzeyindedir; bu durum yalpa sönümleyici (*yaw damper*) gereksinimini ortaya koyar.
- **Kısıtlayıcı Nokta (`FC4` — $20000\text{ ft}$, Mach $0.35$, $\alpha = 11.76^\circ$):**
  - Kategori A altında $\text{CAP}$ ($0.131 < 0.28$), yuvarlanma zaman sabiti ($\tau_r = 1.067\text{ s} > 1.0\text{ s}$) ve $\omega_{n,sp} < 1.0\text{ rad/s}$ nedeniyle Seviye 1 dışına çıkar.
  - Sabit LEF durumunda $C_{m_\alpha} = +0.097\text{ rad}^{-1}$ ile statik boyuna kararsızlık gösterir ve CS-25 statik kararlılık referansını sağlamaz; otomatik LEF tarifesi ise dinamik kısa periyot modunu kararlı tutarak Kategori B Seviye 1'de kalmasını sağlar.
- **Weissman Kalkış/Savrulma Duyarlılığı:** Tüm noktalar **Bölge A** içerisindedir. `FC2` ve `FC6` noktaları, benzer dinamik basınç ($\bar{q} \approx 21\text{ kPa}$) ve trim hücum açısı ($\alpha \approx 1.12^\circ$) nedeniyle grafikte üst üste biner.

## 5. 6-DOF Doğrusal Olmayan Doğrulama (`FC2` ve `FC4`)

Küçük genlikli kontrol girişleri (yatay kuyruk *doublet* $\mp 0.5^\circ$, istikamet dümeni *doublet* $\pm 2.0^\circ$, kanatçık darbesi $-0.5^\circ$) hem 8 durumlu doğrusal modele (`A_LEF`, `B_LEF`) hem de 6-DOF doğrusal olmayan Simulink modeline (`F16_6DOF`) uygulanmıştır:

| ID | Kısa Periyot $q$ RMSE $[\text{deg/s}]$ | Dutch Roll $\omega_n$ Doğrusal / 6-DOF $[\text{rad/s}]$ | Dutch Roll $\zeta$ Doğrusal / 6-DOF | Yuvarlanma $\tau_r$ Doğrusal / 6-DOF $[\text{s}]$ |
| :--- | :---: | :---: | :---: | :---: |
| **FC2** | $0.141$ | $3.75 / 3.72$ | $0.126 / 0.124$ | $0.241 / 0.326$ |
| **FC4** | $0.025$ | $2.19 / 2.19$ | $0.140 / 0.154$ | $1.067 / 0.603^*$ |

*\*`FC4` Yuvarlanma Zaman Sabiti Notu:* Doğrusal ve 6-DOF $p(t)$ zaman yanıtları birbirini yakından takip etse de $\alpha = 11.76^\circ$'deki kuvvetli yanal-yönel bağlaşımı (Roll–Dutch Roll) nedeniyle $p(t)$ sinyali saf birinci mertebe bir platoya oturmaz; bu nedenle basit $\%63.2$ eşik tahmini (`0.603 s`) gerçek modal zaman sabitini (`1.067 s`) tek başına temsil etmez. Doğrusal ve doğrusal olmayan yanıtlar arasındaki küçük faz farkları ise `F16_6DOF` modelinde bulunan eyleyici dinamiğinden ($\tau = 0.0495\text{ s}$) kaynaklanır.

## 6. Üretilen Grafikler

- ![Kutup Haritası](figures/FP4_Poles.png)
- ![CAP ve Weissman](figures/FP4_CAP_Weissman.png)
- ![Boyuna Doğrulama](figures/FP4_Val_Longitudinal.png)
- ![Yanal-Yönel Doğrulama](figures/FP4_Val_Lateral.png)