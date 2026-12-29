function [u_qbo, v_qbo] = stratospheric_qbo(h, atmConfig)
arguments (Input)
	h (1, :) double
	atmConfig (1,1) PhysicalWindConfig
end
arguments (Output)
	u_qbo (1, :) double
	v_qbo (1, :) double
end
% Stratospheric QBO Regime (17 - 32 km)
qbo_envelope = 0.5 * (1 + tanh((h - atmConfig.qbo_alt) / 2.0));
u_qbo = atmConfig.qbo_u * sin(2 * pi * (h - atmConfig.qbo_alt) / atmConfig.qbo_lambda) .* qbo_envelope;
v_qbo = atmConfig.qbo_v * cos(2 * pi * (h - atmConfig.qbo_alt) / atmConfig.qbo_lambda) .* qbo_envelope;
end
