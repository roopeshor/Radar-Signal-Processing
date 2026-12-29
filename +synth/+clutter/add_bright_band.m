function spectra = add_bright_band(spectra, bands)
% Raise reflectivity over the full Doppler spectrum at selected heights.
% bands is N-by-2 [rangeBin, boost_dB] or N-by-3 [firstBin,lastBin,boost_dB].
arguments (Input)
	spectra (:,:) double
	bands (:,:) double = zeros(0,3)
end
arguments (Output)
	spectra (:,:) double
end
for k = 1:size(bands,1)
	if size(bands,2) == 2
		firstBin = round(bands(k,1)); lastBin = firstBin; boostDB = bands(k,2);
	elseif size(bands,2) == 3
		firstBin = round(bands(k,1)); lastBin = round(bands(k,2)); boostDB = bands(k,3);
	else
		error("Bright bands must have two or three columns.");
	end
	firstBin = max(1,firstBin); lastBin = min(size(spectra,1),lastBin);
	if firstBin <= lastBin
		spectra(firstBin:lastBin,:) = spectra(firstBin:lastBin,:) .* 10^(boostDB/10);
	end
end
end
