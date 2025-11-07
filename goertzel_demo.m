% goertzel_demo.m
% Demostración del algoritmo de Goertzel para detectar amplitud y fase
% de una frecuencia específica en una señal discreta

clear all;
close all;
clc;

% Cargar paquetes necesarios
pkg load signal;
pkg load control;

%% ========== PARÁMETROS CONFIGURABLES ==========
% Parámetros de la señal objetivo
target_freq = 100;          % Frecuencia a detectar (Hz)
signal_amplitude = 2.5;     % Amplitud de la señal (configurable)
signal_phase = pi/4;        % Fase de la señal en radianes (configurable)
noise_std = 0.3;            % Desviación estándar del ruido gaussiano

% Parámetros de muestreo
num_periods = 100;          % Número de períodos completos de la señal objetivo
samples_per_period = 10;    % Muestras por período (determina la resolución)

%% ========== CÁLCULO DE PARÁMETROS DERIVADOS ==========
N = num_periods * samples_per_period;  % Número total de muestras
fs = samples_per_period * target_freq; % Frecuencia de muestreo (Hz)
duration = num_periods / target_freq;  % Duración de la señal (segundos)

%% ========== GENERACIÓN DE LA SEÑAL ==========
n = 0:N-1;              % Vector de índices de muestras
t = n / fs;             % Vector de tiempo

% Generar señal senoidal pura
signal_clean = signal_amplitude * sin(2*pi*target_freq*t + signal_phase);

% Agregar ruido gaussiano
noise = noise_std * randn(1, N);
signal_noisy = signal_clean + noise;

fprintf('=== Parámetros de la señal generada ===\n');
fprintf('Amplitud: %.4f\n', signal_amplitude);
fprintf('Fase: %.4f rad (%.2f grados)\n', signal_phase, signal_phase*180/pi);
fprintf('Frecuencia: %.2f Hz\n', target_freq);
fprintf('\n=== Parámetros de muestreo ===\n');
fprintf('Número de períodos: %d\n', num_periods);
fprintf('Muestras por período: %d\n', samples_per_period);
fprintf('Total de muestras (N): %d\n', N);
fprintf('Frecuencia de muestreo (fs): %.2f Hz\n', fs);
fprintf('Duración: %.4f segundos\n', duration);
fprintf('SNR: %.2f dB\n', 10*log10(var(signal_clean)/var(noise)));

%% ========== ALGORITMO DE GOERTZEL ==========
% Calcular el coeficiente del filtro IIR
k = round(target_freq * N / fs);  % Bin de frecuencia
w = 2 * pi * k / N;               % Frecuencia angular normalizada
coeff = 2 * cos(w);               % Coeficiente del filtro

% Inicializar estados del filtro
s = zeros(1, N+2);  % Estados del filtro (s[n], s[n-1], s[n-2])

% Aplicar el filtro IIR de Goertzel
for i = 1:N
    s(i+2) = signal_noisy(i) + coeff * s(i+1) - s(i);
end

% Calcular la DFT en la frecuencia objetivo usando los estados finales
s_prev = s(N+1);   % s[N-1]
s_prev2 = s(N);    % s[N-2]

% Componentes real e imaginaria
real_part = s_prev - s_prev2 * cos(w);
imag_part = s_prev2 * sin(w);

% Amplitud y fase detectadas
detected_amplitude = (2/N) * sqrt(real_part^2 + imag_part^2);
detected_phase = atan2(imag_part, real_part);

fprintf('\n=== Resultados del algoritmo de Goertzel ===\n');
fprintf('Amplitud detectada: %.4f (error: %.2f%%)\n', ...
        detected_amplitude, abs(detected_amplitude-signal_amplitude)/signal_amplitude*100);
fprintf('Fase detectada: %.4f rad (%.2f grados)\n', detected_phase, detected_phase*180/pi);
fprintf('Error de fase: %.4f rad (%.2f grados)\n', ...
        abs(detected_phase-signal_phase), abs(detected_phase-signal_phase)*180/pi);

%% ========== RESPUESTA EN FRECUENCIA DEL FILTRO IIR ==========
% Coeficientes del filtro IIR de Goertzel
% H(z) = 1 / (1 - coeff*z^(-1) + z^(-2))
b = [1];                    % Numerador
a = [1, -coeff, 1];         % Denominador

% Calcular respuesta en frecuencia
[H, freq_vector] = freqz(b, a, 2048, fs);

%% ========== VISUALIZACIÓN ==========

% ===== FIGURA 1: Señales en el dominio del tiempo =====
figure('Position', [100, 100, 1400, 500], 'Name', 'Señales en el tiempo');

% Subplot 1: Señal de entrada (limpia y con ruido)
subplot(2, 1, 1);
plot(t(1:min(500,N)), signal_clean(1:min(500,N)), 'b-', 'LineWidth', 1.5);
hold on;
plot(t(1:min(500,N)), signal_noisy(1:min(500,N)), 'r-', 'LineWidth', 0.8);
grid on;
xlabel('Tiempo (s)');
ylabel('Amplitud');
title('Señal de entrada');
legend('Señal limpia', 'Señal con ruido');
xlim([0, min(0.5, duration)]);

% Subplot 2: Estados intermedios del filtro de Goertzel
subplot(2, 1, 2);
plot(t(1:min(500,N)), s(3:min(502,N+2)), 'g-', 'LineWidth', 1.5);
grid on;
xlabel('Tiempo (s)');
ylabel('s[n]');
title('Estados intermedios del filtro de Goertzel');
xlim([0, min(0.5*N/fs, duration)]);

% ===== FIGURA 2: Análisis en frecuencia (Bode) =====
figure('Position', [100, 150, 1400, 900], 'Name', 'Análisis en frecuencia');

% Subplot 1: Espectro de frecuencia de la señal
subplot(3, 1, 1);
Y = fft(signal_noisy);
f = (0:N-1) * fs / N;
semilogx(f(2:N/2), abs(Y(2:N/2)) * 2/N, 'b-', 'LineWidth', 1.5);
hold on;
semilogx(target_freq, detected_amplitude, 'ro', 'MarkerSize', 10, 'LineWidth', 2);
grid on;
xlabel('Frecuencia (Hz)');
ylabel('Amplitud');
title('Espectro de frecuencia (FFT)');
legend('Espectro', sprintf('Goertzel @ %.0f Hz', target_freq));
xlim([1, fs/2]);

% Subplot 2: Respuesta en magnitud del filtro IIR
subplot(3, 1, 2);
semilogx(freq_vector, 20*log10(abs(H)), 'b-', 'LineWidth', 1.5);
hold on;
semilogx(target_freq, 20*log10(abs(H(find(freq_vector >= target_freq, 1)))), ...
     'ro', 'MarkerSize', 10, 'LineWidth', 2);
grid on;
xlabel('Frecuencia (Hz)');
ylabel('Magnitud (dB)');
title('Respuesta en frecuencia del filtro IIR de Goertzel (Magnitud)');
legend('|H(f)|', sprintf('@ %.0f Hz', target_freq));
xlim([1, fs/2]);

% Subplot 3: Respuesta en fase del filtro IIR
subplot(3, 1, 3);
semilogx(freq_vector, angle(H)*180/pi, 'b-', 'LineWidth', 1.5);
hold on;
semilogx(target_freq, angle(H(find(freq_vector >= target_freq, 1)))*180/pi, ...
     'ro', 'MarkerSize', 10, 'LineWidth', 2);
grid on;
xlabel('Frecuencia (Hz)');
ylabel('Fase (grados)');
title('Respuesta en frecuencia del filtro IIR de Goertzel (Fase)');
legend('\angleH(f)', sprintf('@ %.0f Hz', target_freq));
xlim([1, fs/2]);

% ===== FIGURA 3: Diagrama de polos y ceros =====
figure('Position', [100, 200, 700, 600], 'Name', 'Diagrama de polos y ceros');
zplane(b, a);
title('Diagrama de polos y ceros del filtro IIR de Goertzel');
grid on;

%% ========== COMPARACIÓN CON FFT ==========
fprintf('\n=== Comparación con FFT ===\n');
fft_result = fft(signal_noisy);
fft_bin = k + 1;  % Índice en MATLAB (1-indexed)
fft_amplitude = 2 * abs(fft_result(fft_bin)) / N;
fft_phase = angle(fft_result(fft_bin));
fprintf('FFT - Amplitud: %.4f, Fase: %.4f rad\n', fft_amplitude, fft_phase);
fprintf('Goertzel - Amplitud: %.4f, Fase: %.4f rad\n', detected_amplitude, detected_phase);

fprintf('\n=== Demostración completada ===\n');
