function w_oro = orographic_updraft(h, u_mean, atmConfig)
arguments (Input)
	h (1, :) double
	u_mean (1, :) double
	atmConfig (1,1) PhysicalWindConfig
end
arguments (Output)
	w_oro (1, :) double
end
% Orographic Updraft
w_oro = max(0, abs(u_mean)) * tan(atmConfig.ou_alpha_slope) .* exp(-h / atmConfig.ou_H_lift);
end
