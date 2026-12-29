function spectra = add_dc(spectra, frequency, relativePower, sigma)
% Add smeared system DC clutter centered at zero Doppler.
arguments (Input)
	spectra (:, :) double
	frequency (1, :) double
	relativePower (1, 1) double {mustBeNonnegative}
	sigma (1, :) double
end
arguments (Output)
	spectra (:, :) double
end
sigma = sigma(:);
rowPower = sum(spectra, 2);
spectra = spectra + relativePower .* rowPower .* exp(-frequency.^2 ./ (2*sigma.^2));
end
