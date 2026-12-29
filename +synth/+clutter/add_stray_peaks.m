function S = add_stray_peaks(S, peaks, noisePower)
%ADD_STRAY_PEAKS Add localized, off-zero Doppler peaks from saved event records.
arguments (Input)
	S (:,:) double
	peaks struct = struct([])
	noisePower (1,1) double {mustBePositive} = 1000
end
arguments (Output)
	S (:,:) double
end
if isempty(peaks), return; end
binAxis = 1:size(S,2);
for k = 1:numel(peaks)
	e = peaks(k);
	altitude = exp(-0.5*((1:size(S,1))'-e.centerBin).^2/e.heightWidthBins^2);
	doppler = exp(-0.5*((binAxis-e.frequencyBin)/e.dopplerWidthBins).^2);
	profile = noisePower .* 10^(e.powerDB/10) .* altitude .* doppler;
	S = S + profile;
end
end
