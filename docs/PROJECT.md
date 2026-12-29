# UUM523E — Ders ve Proje Planı

[← README](../README.md)

## 1. Ders içeriği

**UUM523E Advanced Flight Dynamics** · Dr. Şükrü Akif Ertürk · 3 kredi / 7.5 AKTS · MATLAB/Simulink zorunlu

| Hafta | Konu |
|---|---|
| 1 | Koordinat sistemleri ve eksen dönüşümleri |
| 2 | Hareket denklemleri ve statik kararlılık |
| 3 | 6 serbestlik dereceli uçak dinamiği modelleme ve benzetimi |
| 4 | Uçak trim problemi |
| 5 | Hareket denklemlerinin doğrusallaştırılması |
| 6 | Boylamsal ve yanal-yönsel dinamikler |
| 7 | Uçuş ve kullanım nitelikleri |
| 8 | **Ara dönem proje sunumları** |
| 9 | İleri konu: Pilotlu uçaklarda uçuş niteliği standartları ve regülasyonlar |
| 10 | İleri konu: Yüksek hücum açısında uçuş |
| 11 | İleri konu: Modelleme belirsizlikleri |
| 12 | İleri konu: Artık eyleyicili uçakların modellenmesi ve benzetimi |
| 13 | İleri konu: Kütle eyleyicili uçakların modellenmesi ve benzetimi |

**Not dağılımı** (tamamı grup notu):

| HW-1 | HW-2 | Ara dönem projesi | Final projesi |
|:---:|:---:|:---:|:---:|
| 10 | 10 | 30 | 50 |

## 2. Yol planı

```mermaid
gantt
    title Güz 2026 takvimi
    dateFormat YYYY-MM-DD
    axisFormat %d %b
    section Ödevler
    HW-1           :2026-10-12, 2026-10-30
    HW-2           :2026-10-30, 2026-11-13
    section Projeler
    Ara dönem      :2026-11-09, 2026-11-23
    Final konuları :2026-11-30, 2026-12-28
    Final projesi  :2026-12-04, 2027-01-04
```

| Aşama | Tarih | Yapılacaklar | Durum |
|---|---|---|---|
| **0 · Hazırlık** | Ekim başı | • Başlangıç modelini anlamak<br/>• MATLAB'da çalıştırıp temel çıktıları görmek<br/>• Aerodinamik verinin bütünlüğünü kontrol etmek | ✅ |
| **HW-1** | 12 Eki → 30 Eki | • Aerospace Blockset kullanmadan kendi Simulink tesis modelimiz (6 alt sistem)<br/>• Aerodinamik doğrulama (Tablo 1, 10 durum) ve itki doğrulaması (Tablo 2, 5 durum)<br/>• $C_L$, $C_D$ ve $C_{m,t}$, $C_{m_\alpha}$ grafikleri<br/>• Eksen, birim ve işaret kontrolleri | ✅ Teslim edildi |
| **HW-2** | 30 Eki → 13 Kas | • Kendi trim formülasyonumuz<br/>• Trimin residual, fiziksel sınır ve benzetimle doğrulanması<br/>• Doğrusallaştırma ve çapraz kontrol<br/>• Doğrusal ve doğrusal olmayan yanıtların karşılaştırılması | ✅ Teslim edildi |
| **Ara dönem** | → 23 Kas | • Statik kararlılık ile doğrusal model karşılaştırması<br/>• Beş dinamik mod: kısa periyot, fugoid, Hollanda yuvarlanması, yuvarlanma, spiral<br/>• Sunum ve rapor | ✅ Teslim edildi, sunuldu |
| **Final** | → 4 Oca 2027, 11:59 (sunum aynı gün 14:40) | • Kod ve sonuçlar ✅<br/>• Rapor: metin hazır, PDF yeniden derlenecek<br/>• Sunum: slaytlar hazır (EN + TR), prova yapılacak<br/>• Teslim paketi yeniden kurulacak | 🟡 Devam ediyor |

## 3. Final projesi

**Konu:** Standards & Regulations for Flying Qualities of Piloted Aircraft. F-16'nın uçuş nitelikleri altı uçuş koşulunda MIL-F-8785C'ye (doğrudan) ve CS-25'e (yalnızca karşılaştırma) göre değerlendirildi.

Ayrıntılar: [README_Final_TR.md](README_Final_TR.md). Konu dokümanı: `docs/homework/Project4_F16_Flying_Qualities_Assessment.pdf`.

## 4. Teslim beklentileri

Ders belgelerinden (katalog formu, *Course Mindset*, final proje yönergeleri) çıkanlar:

**Genel**
- Gruplar 4 kişilik; **3. haftada (12 Ekim)** kesinleşiyor ve dönem sonuna kadar aynı kalıyor.
- Her aşama grubun bir önceki çalışmasının üzerine kuruluyor; HW-1'deki model sonraki tüm aşamalarda kullanılıyor.

**Ödevler (HW-1, HW-2)**
- Her biri 10 puan, 4 kişilik grup ödevi.
- HW-1 (30 Ekim): Aerodinamik, itki, kütle ve atalet, atmosfer, eyleyiciler ve hareket denklemleri alt sistemlerinden oluşan F-16 tesis modeli. **Aerospace Blockset içeren model kabul edilmez.** Teslim: ≤ 8 sayfa rapor, kod, readme, R2023a modelleri ve `HW1_Group<No>.mat` (`AeroResults` 10×12, `ThrustResults` 5×1).
- HW-2 (13 Kasım): HW-1 modelinin trim edilmesi (6 durum, `fmincon`) ve gövde/rüzgâr ekseninde sayısal doğrusallaştırılması. Teslim: ≤ 8 sayfa rapor, m-dosyaları, R2023a modelleri, readme ve `HW2_Group<No>.mat` (`TrimResults` 6×15, `A_Body`/`A_Wind` 8×8×3, `B_Body`/`B_Wind` 8×4×3).
- Geç teslim: günlük −10 puan, en fazla 3 gün.

**Ara dönem projesi** (proje 10 + sunum 10 + rapor 10)
- HW-1 ve HW-2 üzerine kurulur.
- Statik kararlılık sonuçları doğrusallaştırılmış modelle karşılaştırılır.
- Belirlenen trim koşullarında dinamik modlar incelenir.

**Final projesi** (50 puan: rapor %50, sunum %50; rapor en fazla 15 sayfa, sunum 15 dk + 5 dk soru)
- Beş ileri konudan biri seçilir; **bir konuyu en fazla 2 grup** alabilir.
- Teslimler:
  - **Teknik rapor:** formülasyon, varsayımlar, sayısal yöntem, doğrulama, sonuçlar, sınırlamalar, fiziksel yorum
  - **MATLAB/Simulink dosyaları:** tüm sonuçları üreten, belgelenmiş **tek bir üst seviye çalıştırma betiği**
  - **Sunum:** problem, yöntem, ana sonuçlar, sınırlamalar, mühendislik çıkarımları
  - **Yeniden üretilebilirlik:** rapordaki her figür ve tablo teslim edilen dosyalardan yeniden üretilebilmeli

**Tüm aşamalar için temel ilke**
> *“A solver convergence flag is not a validation.”* — Çözücünün “başarılı” demesi doğrulama sayılmaz. Sonuçlar fizik, kısıtlar, residual'lar, limit durumlar veya bağımsız bir model yanıtı ile kontrol edilmelidir.
