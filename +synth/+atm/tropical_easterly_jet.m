function [u_tej, v_tej] = tropical_easterly_jet(h, atmConfig)
arguments (Input)
	h (1, :) double
	atmConfig (1,1) PhysicalWindConfig
end
arguments (Output)
	u_tej (1, :) double
	v_tej (1, :) double
end
% Tropical Easterly Jet (~15 km peak)
u_tej = atmConfig.tej_u * exp(-((h - atmConfig.tej_alt) / atmConfig.tej_vthick).^2);
v_tej = atmConfig.tej_v * exp(-((h - atmConfig.tej_alt) / atmConfig.tej_vthick).^2);
end
