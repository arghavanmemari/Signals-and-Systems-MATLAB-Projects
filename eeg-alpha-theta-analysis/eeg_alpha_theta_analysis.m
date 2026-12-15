%% EEG Alpha/Theta Band Energy-Ratio Analysis
% Signals and Systems course assignment.
% Requires normal.mat and AD.mat (not included in this repository) in the
% same folder as this script. Each file holds a struct array whose
% .epoch field is [channels x trials x samples]; fs = 250 Hz.

if ~isfile('normal.mat') || ~isfile('AD.mat')
    error('Place normal.mat and AD.mat in this folder before running.');
end

%% 1) Threshold from healthy (normal) subjects
load('normal.mat');

fs = 250;                      % sampling rate (Hz)
n = length(normal);            % number of subjects
ealpha = zeros(1, n);          % alpha energy per subject
etheta = zeros(1, n);          % theta energy per subject

for i = 1:n
    data = normal(i).epoch;    % one subject's data
    [channels, trials, time] = size(data);

    ealphach = zeros(1, channels);
    ethetach = zeros(1, channels);

    for ch = 1:channels
        % average over trials for this channel
        signal = squeeze(mean(data(ch, :, :), 2));

        % one-sided power spectrum
        L = length(signal);
        Y = fft(signal);
        P2 = abs(Y / L).^2;
        P1 = P2(1:floor(L/2) + 1);
        f = fs * (0:(L/2)) / L;

        % alpha band energy (8-13 Hz)
        alphaX = (f >= 8 & f <= 13);
        ealphach(ch) = sum(P1(alphaX));

        % theta band energy (4-8 Hz)
        thetax = (f >= 4 & f < 8);
        ethetach(ch) = sum(P1(thetax));
    end

    % average over channels
    ealpha(i) = mean(ealphach);
    etheta(i) = mean(ethetach);
end

% average over all healthy subjects
mean_alpha = mean(ealpha);
mean_theta = mean(etheta);
threshold = mean_alpha / mean_theta;

fprintf('threshold= %f \n', threshold);

%% 2) Alpha/theta ratio for a single subject
load('AD.mat');
load('normal.mat');
fs = 250;                      % sampling rate (Hz)

i = 11;                        % subject index
data = AD(i).epoch;            % use normal(i).epoch to test a healthy subject
[channels, trials, time] = size(data);

ealphach = zeros(1, channels);
ethetach = zeros(1, channels);

for ch = 1:channels
    % average over trials for this channel
    signal = squeeze(mean(data(ch, :, :), 2));

    % one-sided power spectrum
    L = length(signal);
    Y = fft(signal);
    P2 = abs(Y / L).^2;
    P1 = P2(1:floor(L/2) + 1);
    f = fs * (0:(L/2)) / L;

    % alpha band energy (8-13 Hz)
    alphaX = (f >= 8 & f <= 13);
    ealphach(ch) = sum(P1(alphaX));

    % theta band energy (4-8 Hz)
    thetax = (f >= 4 & f < 8);
    ethetach(ch) = sum(P1(thetax));
end
energyalphai = mean(ealphach);
energythetai = mean(ethetach);

z = energyalphai / energythetai;
fprintf('Alpha/theta energy ratio for subject = %f \n', z);

%% 3) Compare with the threshold
if z < threshold
    disp('Possible Alzheimer''s disease (ratio below threshold)');
else
    disp('No indication of Alzheimer''s disease (ratio at/above threshold)');
end
