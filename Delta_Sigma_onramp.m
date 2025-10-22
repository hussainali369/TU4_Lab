% Parameters
fs = 1e5;          % Sampling frequency
f_in = 1e4;        % Input signal frequency
N = 1500;          % Number of samples
t = (0:N-1)/fs;
x = 0.5 * sin(2*pi*f_in*t); % Input signal (amplitude < 1)

% Initialization
y = zeros(1, N);
integrator = 0;
feedback = 0;

% Delta-Sigma Modulator Loop
for n = 1:N
    integrator = integrator + (x(n) - feedback);
    y(n) = (integrator >= 0);  % 1-bit quantizer
    feedback = y(n)*2 - 1;     % Convert 0/1 → -1/+1
end

% Convert 0/1 → -1/+1 for actual bitstream
bitstream = y*2 - 1;

% -------------------------------
% Low-pass filter (reconstruction)
% -------------------------------
fc = 15000;   % Cutoff frequency (Hz)
[b, a] = butter(4, fc/(fs/2));   % 4th-order Butterworth LPF
y_filtered = filter(b, a, bitstream);

% -------------------------------
% Plot results
% -------------------------------
figure;

% Define time window to zoom in (e.g., first 2 ms)
t_zoom = t(t <= 0.002);
idx = 1:length(t_zoom);

subplot(3,1,1);
plot(t_zoom, x(idx), 'LineWidth', 1.2);
title('Input Signal');
xlabel('Time (s)'); ylabel('Amplitude');
grid on;

subplot(3,1,2);
stairs(t_zoom, bitstream(idx), 'LineWidth', 1);
title('1-bit Delta-Sigma Output Bitstream');
xlabel('Time (s)'); ylabel('±1 Levels');
grid on;

subplot(3,1,3);
plot(t_zoom, y_filtered(idx), 'r', 'LineWidth', 1.3);
title('Reconstructed Analog Output After LPF');
xlabel('Time (s)'); ylabel('Amplitude');
grid on;
