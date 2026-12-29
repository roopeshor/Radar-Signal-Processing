function u_bl = synoptic_bg(h, atmConfig)
arguments (Input)
	h (1, :) double
	atmConfig (1,1) PhysicalWindConfig
end
arguments (Output)
	u_bl (1, :) double
end
% Synoptic Background Profile
% Smooth logarithmic boundary layer fading by 2 km
z_m = h * 1000;
u_bl = (atmConfig.bg_ustar / atmConfig.bg_kappa) * log((z_m + atmConfig.bg_z0_m) / atmConfig.bg_z0_m) .* exp(-h / atmConfig.bg_blh);
end
