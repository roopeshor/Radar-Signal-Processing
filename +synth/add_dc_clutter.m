function S = add_dc_clutter(S, frequency, relativePower, sigma)
%ADD_DC_CLUTTER Add smeared system DC clutter centered at zero Doppler.
arguments
	S (:,:) double
	frequency (1,:) double
	relativePower (1,1) double {mustBeNonnegative}
	sigma (1,:) double
end
arguments (Output)
	S (:,:) double
end
sigma = sigma(:);
rowPower = sum(S,2);
S = S + relativePower .* rowPower .* exp(-frequency.^2 ./ (2*sigma.^2));
end
