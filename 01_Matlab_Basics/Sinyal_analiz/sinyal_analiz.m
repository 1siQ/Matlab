g = input("Genlik değeri giriniz:");
f = input("frekans değeri giriniz:");
fs = 1000;
t = 0:1/fs:1;
x_kare = g*sign(sin(2*pi*f*t));
x_sin = g*sin(2*pi*t*f);
figure(1);
subplot(2,1,1); plot(t, x_sin, 'r');   title('Sinüs');   grid on;
ylabel('Amplitude');
xlabel('Time (s)');
ylim([min(x_sin)-0.3 max(x_sin)+0.3]);

subplot(2,1,2); plot(t, x_kare, 'b');  title('Kare');    grid on;
xlabel('Time (s)');
ylabel('Amplitude');
ylim([min(x_kare)-0.3 max(x_kare)+0.3]);

Nk = length(x_kare);
Xk = fft(x_kare);
half = floor(Nk/2) + 1;   
X_magK = abs(Xk(1:half)) / Nk;
X_magK(2:end-1) = 2*X_magK(2:end-1);
freqK = (0:Nk/2) * (fs/Nk);      

Ns = length(x_sin);
Xs = fft(x_sin);
half = floor(Ns/2) + 1;   
X_magS = abs(Xs(1:half)) / Ns;
X_magS(2:end-1) = 2*X_magS(2:end-1);
freqS = (0:Ns/2) * (fs/Ns); 
figure(2);
subplot(2,1,1); plot(freqS, X_magS, 'r', 'LineWidth', 1.5);   title('Sinüs Sinyalin Spektrumu');   grid on;
xlabel('Frekans (Hz)');
ylabel('|X(f)|');
xlim([0 50]);   

subplot(2,1,2); plot(freqK, X_magK, 'b', 'LineWidth', 1.5);  title('Kare Sinyalin Spektrumu');    grid on;
xlabel('Frekans (Hz)');
ylabel('|X(f)|');
xlim([0 50]);