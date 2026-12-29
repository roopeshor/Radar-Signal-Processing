function [u_llj, v_llj] = somali_jet(h, atmConfig)
arguments (Input)
	h (1, :) double
	atmConfig (1,1) PhysicalWindConfig
end
arguments (Output)
	u_llj (1, :) double
	v_llj (1, :) double
end
% Low-Level Somali Jet (~1.5 km peak) - Onshore SW Monsoon flow
u_llj = atmConfig.sj_w * exp(-((h - atmConfig.sj_center) / atmConfig.sj_s).^2);
v_llj = atmConfig.sj_uv * exp(-((h - atmConfig.sj_center) / atmConfig.sj_s).^2);
end
