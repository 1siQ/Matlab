clear; clc; close all;

%Bir fırının istenilen dereceye kadar ısınması için pid kontrolcü.


% --- Simülasyon parametreleri ---
dt = 0.01; %adım süresi
T  = 30;   %sim süresi
N  = T/dt;  %toplam adım sayısı
zaman = (0:N-1)*dt; 

% --- Plant parametreleri (fırın) ---
K_plant = 1;
tau     = 5;

% --- PID kazançları ---
Kp = 6;
Ki = 10;
Kd = 1.2;

% --- Başlangıç koşulları ---
y = zeros(1, N);          % ölçülen sıcaklık (çıkış)
u = zeros(1, N);          % kontrol sinyali
e = zeros(1, N);          % hata
hedef = 50;
integral = 0;
turev = 0;
e_onceki = 0;
toplam = 0;
for i = 2:N
    if i*dt < 20
        hedef = 50;
    else
        hedef = 80;   % 15. saniyede hedefi değiştir(test için)
    end
    if i*dt >= 10 && i*dt < 10.1
        y(i-1) = y(i-1) - 0;  % t=10'de "kapı açıldı" - x°C ısı kaçtı (test için)
    end
    %önceki hata hesabı
    e(i) = hedef - y(i-1);
    %integral ve türev değerlerini hesaplıyoruz
    integral = integral + e(i)*dt;
    turev = (e(i) - e_onceki)/dt;
    %hesapladığımız değerler ile giriş sinyalimizi oluşturuyoruz.
    u_ham = (Kp * e(i)) + (Ki * integral) + (Kd * turev);
    
    
    % Gerçek dünyadaki aktüatör limitleri (Örn: Max 150 birim ısıtma gücü)
    if u_ham > 150
        u(i) = 150;
        integral = integral - e(i)*dt; %integral windrup olmaması için eklediğimiz hatayı geri alıyoruz.
    elseif u_ham < 0
        u(i) = 0; % Fırın pasif soğuma yapar, eksi güç (aktif soğutma) üretemez
        integral = integral - e(i)*dt; 
    else
        u(i) = u_ham;
    end

    %fırının 1. dereceden sistem denklemi ile verilen güç sonrası
    %sıcaklığını hesaplıyoruz.
    y(i) = y(i-1) + dt * ((K_plant * u(i-1)) - y(i-1)) / tau;
    %hata değerini kaydediyoruz.
    e_onceki = e(i);

end



figure;
subplot(2,1,1);
plot(zaman, y, 'b', 'LineWidth', 1.5); hold on;
ylim([-10 150]);
yline(hedef, 'r--', 'Hedef');
xlabel('Zaman (s)'); ylabel('Sıcaklık (°C)');
title(sprintf('PID Cevabı (Kp=%.2f, Ki=%.2f, Kd=%.2f)', Kp, Ki, Kd));
grid on;

subplot(2,1,2);
plot(zaman, u, 'y'); 
xlabel('Zaman (s)'); ylabel('Kontrol sinyali u');
title('Kontrolör Çıkışı'); grid on;
ylim([-10 170]);

%% Hata Hesaplamaları 
%overshoot
overshoot = (max(y)-hedef)/hedef*100;
%steady state 
son_aralik = N-2 : N;
sse = hedef - mean(y(son_aralik));
%settling time
band = 0.02 * hedef;
settled_idx = find(abs(y - hedef) > band, 1, 'last');
if isempty(settled_idx)
    settling_time = 0;
else
    settling_time = zaman(settled_idx);
end
fprintf('Overshoot:     %%%.2f\n', overshoot);
fprintf('Settling time: %.2f s\n', settling_time);
fprintf('SS error:      %.3f °C\n', sse);