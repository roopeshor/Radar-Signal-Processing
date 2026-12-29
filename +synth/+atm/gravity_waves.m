function [u_gw, v_gw, w_gw] = gravity_waves(h, atmConfig, stream)
arguments (Input)
	h (1, :) double
	atmConfig (1,1) PhysicalWindConfig
	stream (1,1) RandStream
end
arguments (Output)
	u_gw (1, :) double
	v_gw (1, :) double
	w_gw (1, :) double
end
% Continuous Gravity Wave Spectrum
h = h';
N = length(h);

m_wavenumbers = linspace(2*pi/atmConfig.gw_max_lambda, 2*pi/0.4, atmConfig.gw_nmodes)';
phases_u = rand(stream, atmConfig.gw_nmodes, 1) * 2 * pi;
phases_v = rand(stream, atmConfig.gw_nmodes, 1) * 2 * pi;

E_m = (m_wavenumbers).^(-1.5);
E_m = E_m / sum(E_m);

u_wave_spec = zeros(N, 1);
v_wave_spec = zeros(N, 1);
for i = 1:atmConfig.gw_nmodes
	u_wave_spec = u_wave_spec + sqrt(E_m(i)) * cos(m_wavenumbers(i) * h + phases_u(i));
	v_wave_spec = v_wave_spec + sqrt(E_m(i)) * sin(m_wavenumbers(i) * h + phases_v(i));
end

amp_growth = exp(h / (2 * atmConfig.lw_Hs)) .* exp(-h / atmConfig.gw_damp_scale);
u_gw = (atmConfig.gw_amp * (u_wave_spec / std(u_wave_spec)) .* amp_growth)';
v_gw = (atmConfig.gw_amp * (v_wave_spec / std(v_wave_spec)) .* amp_growth)';
w_gw = -atmConfig.gw_cf * u_gw;
end
