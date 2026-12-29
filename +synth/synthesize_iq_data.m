function BeamData = synthesize_iq_data(cfg)
%SYNTHESIZE_IQ_DATA Compose a Gaussian weather spectrum and clutter, then make IQ.
% Clutter is deliberately applied as independent, composable spectrum stages.
arguments (Input)
	cfg.vr (1,:) double
	cfg.Header RadarData
	cfg.spec_w (1,:) double
	cfg.SNR (1,:) double = []
	cfg.add_iq_noise (1,1) logical = true
	cfg.dc_rel_power (1,1) double = 0
	cfg.gc_rel_power (1,1) double = 0.005
	cfg.sigma_dc (1,:) double = []
	cfg.sigma_gc (1,:) double = []
	cfg.bright_bands (:,:) double = zeros(0,3) % Nx2 [bin, boost dB] or Nx3 [first,last,boost dB]
	cfg.stray_peaks struct = struct([])
	cfg.noise_power (1,1) double {mustBePositive} = 1000
	cfg.stream (1,1) RandStream = RandStream.getGlobalStream
end
arguments (Output)
	BeamData (:, :, :) double
end
n = cfg.Header.nRangeBins;
if isempty(cfg.SNR)
	cfg.SNR = 10.^(linspace(40,-40,n)/10);
end
if isempty(cfg.sigma_dc), cfg.sigma_dc = ones(1,n)/20; end
if isempty(cfg.sigma_gc), cfg.sigma_gc = 1./((1:n)/10)/5; end

[S, frequency] = synth.create_gaussian_spectrum( ...
	cfg.vr, ...
	cfg.Header, ...
	cfg.spec_w, ...
	cfg.SNR, ...
	cfg.noise_power ...
);
S = synth.clutter.add_dc(S,frequency,cfg.dc_rel_power,cfg.sigma_dc);
S = synth.clutter.add_ground(S,frequency,cfg.gc_rel_power,cfg.sigma_gc);
S = synth.clutter.add_bright_band(S,cfg.bright_bands);
S = synth.clutter.add_stray_peaks(S,cfg.stray_peaks,cfg.noise_power);

if cfg.add_iq_noise
	Z = sqrt(S/2).*(randn(cfg.stream,n,cfg.Header.nFFT) + ...
		1i*randn(cfg.stream,n,cfg.Header.nFFT));
else
	Z = sqrt(S/2);
end
BeamData = round(ifft(ifftshift(Z,2),[],2)*sqrt(cfg.Header.nFFT));
end
