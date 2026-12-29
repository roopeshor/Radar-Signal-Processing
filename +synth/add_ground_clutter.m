function S = add_ground_clutter(S, frequency, relativePower, sigma)
%ADD_GROUND_CLUTTER Add broad zero-Doppler ground clutter by range gate.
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
