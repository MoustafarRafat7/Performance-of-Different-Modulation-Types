% Simulation Parameters
Bit_Num = 1000000;

SNR = 0:2:30; 

OOK_BER = zeros(1,16);

PRK_BER = zeros(1,16);

FSK_BER = zeros(1,16);

% Generate binary Signal
Signal = randi([0 1],1,Bit_Num);

% ASK Modulation : OOK
OOK = Signal;

% PSK Modulation : PRK
PRK = (2.*Signal) - 1;

%FSK Modulation :Orthogonal FSK
FSK = (Signal == 0) * 1 + (Signal == 1) * 1i;

% Channel Effects & Detection 
for index = 1 : length(SNR)
    
    SNR_=SNR(index);
    
    % Adding Noise 
    OOK_Noisy = awgn(OOK,SNR_,'measured');
    PRK_Noisy = awgn(PRK,SNR_,'measured');
    FSK_Noisy = awgn(FSK,SNR_,'measured');
    
    % Detection
    Rx_sequence_OOK = ( OOK_Noisy > 0.5 );
    Rx_sequence_PRK = ( PRK_Noisy > 0 );
    Real_FSK = real(FSK_Noisy);
    Img_FSK  = abs(imag(FSK_Noisy));
    Rx_sequence_FSK =  Img_FSK > Real_FSK ;
    
    % Calculate errors
    Errors_OOK = bitxor(Rx_sequence_OOK,Signal);
    Errors_PRK = bitxor(Rx_sequence_PRK,Signal);
    Errors_FSK = bitxor(Rx_sequence_FSK,Signal);
    
    % Calculate BER
    OOK_BER(index) = sum(Errors_OOK) / Bit_Num;
    PRK_BER(index) = sum(Errors_PRK) / Bit_Num;
    FSK_BER(index) = sum(Errors_FSK) / Bit_Num;
    
end

% Plot BER
figure;
semilogy(SNR, OOK_BER, '-o', 'LineWidth', 1.5);
hold on;
semilogy(SNR, PRK_BER, '-s', 'LineWidth', 1.5);
semilogy(SNR, FSK_BER, '-^', 'LineWidth', 1.5);
grid on;
xlabel('SNR (dB)');
ylabel('Bit Error Rate (BER)');
title('BER vs. SNR for OOK, PRK, and FSK');
legend('OOK', 'PRK', 'FSK');
hold off;
