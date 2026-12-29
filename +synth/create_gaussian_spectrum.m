function [S, frequency] = create_gaussian_spectrum(vr, Header, spec_w, SNR, noisePower)
%CREATE_GAUSSIAN_SPECTRUM Height-wise Gaussian weather echo plus flat noise floor.
arguments
	vr (1,:) double
	Header RadarData
	spec_w (1,:) double
	SNR (1,:) double
	noisePower (1,1) double {mustBePositive} = 1000
end
arguments (Output)
	S (:,:) double
	frequency (1,:) double
end
nfft = Header.nFFT;
lambda = 3e8/205e6;
fd = -vr(:)/(lambda/2);
prfEff = 1/(Header.ipp_us*1e-6*Header.n_coh);
sigmaF = 2*spec_w(:)/lambda;
frequency = (-nfft/2:nfft/2-1)*(prfEff/nfft);
frequencyRow = reshape(frequency,1,nfft);
signal = exp(-(frequencyRow-fd).^2./(2*sigmaF.^2));
rowSum = sum(signal,2);
scale = (noisePower*SNR(:)./max(rowSum,eps)) ./ (sqrt(2*pi)*sigmaF);
signal = signal .* scale;
S = signal + noisePower/nfft;
end
