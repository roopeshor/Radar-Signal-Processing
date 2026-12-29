function BeamData = synthesize_iq_data(beamCfg, spectrumCfg, clutterCfg, stream)
%SYNTHESIZE_IQ_DATA Compose configured spectrum and clutter, then create IQ.
arguments (Input)
	beamCfg (1,1) struct
	spectrumCfg (1,1) SpectrumConfig
	clutterCfg (1,1) ClutterConfig
	stream (1,1) RandStream
end
arguments (Output)
	BeamData (:,:,:) double
end
H = beamCfg.header;
[S,frequency] = synth.create_gaussian_spectrum( ...
	beamCfg.vr,H,beamCfg.specW,beamCfg.snr,spectrumCfg.noisePower);
S = synth.clutter.add_dc(S,frequency, ...
	clutterCfg.system.relativePower,beamCfg.sigmaDC);
S = synth.clutter.add_ground(S,frequency, ...
	clutterCfg.gc_relativePower,beamCfg.sigmaGC);
S = synth.clutter.add_bright_band(S,beamCfg.brightBands);
S = synth.clutter.add_stray_peaks(S,beamCfg.strayPeaks,spectrumCfg.noisePower);

if spectrumCfg.addIQNoise
	Z = sqrt(S/2).*(randn(stream,H.nRangeBins,H.nFFT) + ...
		1i*randn(stream,H.nRangeBins,H.nFFT));
else
	Z = sqrt(S/2);
end
BeamData = round(ifft(ifftshift(Z,2),[],2)*sqrt(H.nFFT));
end
