function sigma_v = compute_spectrum_spread(z, u, v, w, v_radial, spectrumCfg, stream)
arguments (Input)
	z (1, :) double
	u (1, :) double
	v (1, :) double
	w (1, :) double
	v_radial (1, :) double
	spectrumCfg (1,1) SpectrumConfig
	stream (1,1) RandStream = RandStream.getGlobalStream
end
arguments (Output)
	%
	sigma_v (1, :) double
end

N_gates = length(z);
dz_m = (z(2) - z(1)) * 1000; % Range gate resolution in meters

% cross-beam velocity magnitude
v_cross = sqrt(u.^2 + v.^2 + w.^2 - v_radial.^2);

% Vertical shear broadening across gate width
dv_dz = abs(gradient(v_radial, dz_m));
sigma_shear = (dv_dz .* dz_m) / sqrt(12);
% Antenna beam broadening (finite one-way beamwidth)
theta_3db = deg2rad(3.3);
sigma_beam = (theta_3db / (2 * sqrt(2 * log(2)))) * abs(v_cross);
% turbulence
sigma_turb_base = spectrumCfg.sigmaTurbBase * ones(1, N_gates); % [m/s]

% Unmodulated spectral width
sigma_v_base = sqrt(sigma_shear.^2 + sigma_beam.^2 + sigma_turb_base.^2);

% Spatially Correlated Log-Normal Stochastic Process
mu_chi = -0.5 * spectrumCfg.sigmaChi^2;   % Mean-preserving offset

raw_noise = randn(stream, 1, N_gates);

% Apply Gaussian spatial smoothing filter (correlation length ~ 450 m)
corr_length_gates = round(0.45 / (z(2) - z(1)));
eta_corr = smoothdata(raw_noise, 'gaussian', max(3, corr_length_gates));
eta_corr = eta_corr / std(eta_corr); % Renormalize variance to 1

% Compute log-normal multiplier
chi = exp(mu_chi + spectrumCfg.sigmaChi * eta_corr);

% final spectrum broadening Width
sigma_v = sigma_v_base .* chi;

end
