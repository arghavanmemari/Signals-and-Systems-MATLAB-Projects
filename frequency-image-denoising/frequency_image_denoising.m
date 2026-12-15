%% Frequency-Domain Image Denoising
% Signals and Systems course assignment.
% Adds Gaussian noise to a grayscale image, filters it in the frequency
% domain (2D FFT -> mask -> 2D IFFT) with ideal, Gaussian and Butterworth
% low-pass filters (plus their product), and compares results via MSE/PSNR.

clc; clear;

%% Input image
% Put your own photo next to this script and set its name here.
% If the file is not found, MATLAB's built-in 'cameraman.tif' is used.
scriptDir = fileparts(mfilename('fullpath'));   % folder of this script
if isempty(scriptDir), scriptDir = pwd; end      % e.g. when run as a selection
inputImage = fullfile(scriptDir, 'input.jpg');
if isfile(inputImage)
    img = imread(inputImage);
else
    warning('"%s" not found - using built-in cameraman.tif instead.', inputImage);
    img = imread('cameraman.tif');
end

if size(img,3) == 3          % convert RGB to grayscale
    img = rgb2gray(img);
end

%% Add Gaussian noise (mean 0, variance 0.01)
nois = imnoise(img, 'gaussian', 0, 0.01);

%% Centered 2D spectrum of the noisy image
F = fftshift(fft2(double(nois)));

%% Distance from the center of the frequency plane
[M,N] = size(nois);
[u,v] = meshgrid(0:N-1, 0:M-1);
u = u - floor(N/2);
v = v - floor(M/2);
D = sqrt(u.^2 + v.^2);

%% Filter masks
n  = 2;                               % Butterworth order
D0 = 50;                              % cutoff radius
Hlp = double(D <= D0);                % ideal low-pass
Hg  = exp(-(D.^2)/(2*D0^2));          % Gaussian low-pass
Hb  = 1 ./ (1 + (D./D0).^(2*n));      % Butterworth low-pass
Hc  = Hlp .* Hg .* Hb;                % combined (product of all three)

%% Apply filters and return to the spatial domain
olp = real(ifft2(ifftshift(F .* Hlp)));   % ideal low-pass result
og  = real(ifft2(ifftshift(F .* Hg)));    % Gaussian result
ob  = real(ifft2(ifftshift(F .* Hb)));    % Butterworth result
oc  = real(ifft2(ifftshift(F .* Hc)));    % combined result

%% Quality metrics (reference = original image)
msen  = immse(double(nois), double(img));  psnrn = psnr(double(nois), double(img));
mse1  = immse(olp, double(img));           psnr1 = psnr(olp, double(img));
mse2  = immse(og,  double(img));           psnr2 = psnr(og,  double(img));
mse3  = immse(ob,  double(img));           psnr3 = psnr(ob,  double(img));
mse4  = immse(oc,  double(img));           psnr4 = psnr(oc,  double(img));

%% Display
figure
subplot(2,3,1), imshow(img),           title('Original')
subplot(2,3,2), imshow(nois),          title('Noisy')
subplot(2,3,3), imshow(mat2gray(olp)), title('Ideal low-pass')
subplot(2,3,4), imshow(mat2gray(og)),  title('Gaussian')
subplot(2,3,5), imshow(mat2gray(ob)),  title('Butterworth')
subplot(2,3,6), imshow(mat2gray(oc)),  title('Combined (all three)')

fprintf('Noisy:          MSE=%.2f  PSNR=%.2f\n', msen, psnrn);
fprintf('Ideal low-pass: MSE=%.2f  PSNR=%.2f\n', mse1, psnr1);
fprintf('Gaussian:       MSE=%.2f  PSNR=%.2f\n', mse2, psnr2);
fprintf('Butterworth:    MSE=%.2f  PSNR=%.2f\n', mse3, psnr3);
fprintf('Combined:       MSE=%.2f  PSNR=%.2f\n', mse4, psnr4);
