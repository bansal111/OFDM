clc; clear; close all;

N = 64;             % Number of subcarriers
CP = 16;            % Cyclic prefix length
numBits = N;        % One OFDM symbol for plotting
SNR_dB = 10;        % For demo plots, fixed SNR

% Generating random bits
bits = randi([0 1], numBits, 1);

% Plot Bitstream
figure;
subplot(311);
stem(bits,'filled');
title("Input Bit Stream");
xlabel("Bit Index"); ylabel("Bit Value");

% BPSK Modulation
symbols = 2*bits - 1;

% IFFT (OFDM Modulation)
x = ifft(symbols, N);

% OFDM Modulated Wave
subplot(312);
plot(real(x));
title("OFDM Modulated Wave (Time Domain - IFFT Output)");
xlabel("Sample Index"); ylabel("Amplitude");

% Add Cyclic Prefix
x_cp = [x(end-CP+1:end); x];
tx = x_cp;

fs = 1000;
t = 0:1/fs:(length(tx)-1)/fs;
carrier = cos(2*pi*50*t);

subplot(313);
plot(t, carrier);
title("Carrier Wave (Example Only)");
xlabel("Time"); ylabel("Amplitude");

rx = awgn(tx, SNR_dB, 'measured');

% Remove CP
rx_noCP = rx(CP+1:end);

% FFT (OFDM Demodulation)
Y = fft(rx_noCP, N);

% BPSK Demodulation
demod_bits = real(Y) > 0;

% Plot Demodulated Wave
figure;
subplot(311);
plot(real(Y));
title("Demodulated OFDM Wave (Frequency Domain - FFT Output)");
xlabel("Subcarrier Index"); ylabel("Amplitude");

% Plot Received Bits
subplot(312);
stem(demod_bits,'filled');
title("Recovered Bit Stream");
xlabel("Bit Index"); ylabel("Bit Value");

BER = sum(bits ~= demod_bits) / numBits;
disp(['BER at SNR = ' num2str(SNR_dB) ' dB is: ' num2str(BER)]);
