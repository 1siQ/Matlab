# PID Simülatörü — Fırın Sıcaklık Kontrolü

## Projenin Amacı

Simulink'teki PID bloklarının "altında ne döndüğünü" anlamak için, klasik bir PID kontrolörü tamamen `for` döngüsü ve matematiksel denklemlerle MATLAB'da yazılmıştır. Birinci dereceden bir fırın sistemi (`G(s) = K/(τs+1)`) sıcaklık referansını takip etmesi için kontrol edilmiştir.

---

### Plant Modeli

Birinci dereceden termal sistem:

```
y[k] = y[k-1] + (dt/τ) · (K·u[k-1] − y[k-1])
```

| Parametre | Değer | Açıklama |
|---|---|---|
| `K_plant` | 1 | Sistem kazancı |
| `τ` (tau) | 5 s | Zaman sabiti |
| `dt` | 0.01 s | Örnekleme periyodu |
| `T` | 30 s | Simülasyon süresi |

### PID Kontrolör

```
e[k]      = r[k] − y[k]
integral += e[k] · dt
türev     = (e[k] − e[k-1]) / dt
u[k]      = Kp·e[k] + Ki·integral + Kd·türev
```

---

### 1. ✅ Aktüatör Saturasyonu
Fırının maksimum gücü `u_max = 150` olarak sınırlandı. Ayrıca negatif güç engellendi (`u_min = 0`), çünkü pasif bir fırın aktif soğutma yapamaz.

### 2. ✅ Anti-Windup (Conditional Integration)
Saturasyon aktifken integral teriminin **anlamsız biriktirme yapmasını** engellemek için, sınırlara dayanan her adımda o turun integrali geri alınır:

```matlab
if u_ham > 150
    u(i) = 150;
    integral = integral - e(i)*dt;   % geri al
elseif u_ham < 0
    u(i) = 0;
    integral = integral - e(i)*dt;
end
```

### 3. ✅ Dinamik Setpoint Değişikliği
t = 20 s'de referans 50°C'den 80°C'ye çıkarılır — PID'in farklı çalışma noktalarına adapte olma kabiliyeti test edilir.

### 4. ✅ Disturbance (Bozucu Etki)
Simülasyon sırasında ani sıcaklık düşüşü ("fırın kapağı açıldı") enjekte edilir ve PID'in toparlama davranışı incelenir.

### 5. ✅ Otomatik Performans Metrikleri
Simülasyon sonunda konsola yazdırılır:
- **Overshoot (%)**
- **Settling Time** (±%2 bandı)
- **Steady-state error**

---

## 📊 Deney Sonuçları

### Deney 1: Yumuşak Tuning — `Kp=4, Ki=1, Kd=1`

![Yumuşak PID](sıcaklık_kontrol_sinyali.png)

**Gözlem:**
- Sistem hedef 50°C'ye **overshoot yapmadan** oturuyor
- Kontrol sinyali başta 150'de satüre, kademeli olarak kararlı değere (~50) iniyor
- Yavaş ama güvenli davranış — ilaç dozajı veya hassas fırın gibi **salınım kabul edilmeyen** uygulamalar için ideal

### Deney 2: Agresif Tuning — `Kp=6, Ki=10, Kd=1.2`

![Agresif PID](1.png)

**Gözlem:**
- Hedefe 3 saniyede ulaşıyor (çok hızlı)
- ~%13 overshoot mevcut
- 2–3 salınım sonrası oturuyor (~7 s)
- Kontrol sinyalinde belirgin çırpıntı: integral terimi saturasyon sırasında hızlı birikmiş, sonra fazlayı boşaltıyor
- **Hızlı cevap gerekli ama küçük aşım tolere edilebilir** durumlar için uygun (örn. motor hız kontrolü)

### Deney 3: Setpoint Değişikliği — 50°C → 80°C

![Setpoint Değişikliği](hedefdegis.png)

**Gözlem:**
- İlk step (0–20 s): Agresif tuning'in normal cevabı, 50°C'ye oturuyor
- 20. s'de referans 80°C'ye atlıyor
- PID tekrar satüre oluyor, yeni hedefe ~4 saniyede ulaşıyor
- İkinci step'teki overshoot birinciden daha küçük — çünkü başlangıç noktası 50°C'den 80°C'ye sadece 30°C'lik fark var (enerji rezervi farklı)
- **Sonuç:** Kontrolör farklı çalışma noktalarına transparan biçimde adapte oluyor

### Deney 4: Disturbance Testi — Ani 50°C'lik Düşüş

![Disturbance](düzgün_pid_ani_dusus.png)

**Gözlem:**
- t=10 s'de sisteme ani bir bozucu giriliyor (örn. fırın kapağı açılması)
- PID hatayı anında tespit ediyor, kontrol sinyali tekrar 150'e fırlıyor
- Sistem ~5 saniye içinde hedefe geri dönüyor
- **Bu gerçek dünyada kritik bir senaryo:** rüzgar gust'ı, yük değişimi, hedef manevrası — hepsi benzer şekilde modellenir

---


## 🚀 Çalıştırma

```matlab
>> pid_heater
```

Kazançları değiştirmek için dosyanın başındaki PID bloğunu düzenle:

```matlab
Kp = 6;
Ki = 10;
Kd = 1.2;
```
