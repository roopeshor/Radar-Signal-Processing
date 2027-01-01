classdef PhysicalWindConfig < handle
	%PHYSICALWINDCONFIG Parameters for the layered physical atmosphere model.
	properties
		bg_z0_m  (1,1) double = 0.05  % Surface roughness length, in m.
		bg_ustar (1,1) double = 0.3   % Friction velocity setting the boundary-layer wind scale, in m/s.
		bg_kappa (1,1) double = 0.4   % von Kármán constant for the logarithmic wind profile.
		bg_blh   (1,1) double = 1.5   % Boundary-layer height in km.

		sj_w      (1,1) double = 12   % Peak zonal speed of the Somali low-level jet, in m/s.
		sj_uv     (1,1) double = 14   % Peak meridional speed of the Somali low-level jet, in m/s.
		sj_center (1,1) double = 1.5  % Somali jet core altitude, in km.
		sj_s      (1,1) double = 0.8  % Gaussian standard deviation of the low-level jet, in km.

		tej_u      (1,1) double = 20   % Peak zonal speed of the tropical easterly jet, in m/s.
		tej_v      (1,1) double = 3    % Peak meridional speed of the tropical easterly jet, in m/s.
		tej_alt    (1,1) double = 15   % Tropical easterly jet core altitude, in km.
		tej_vthick (1,1) double = 2.5  % Vertical thickness scale of the tropical easterly jet, in km.

		qbo_lambda (1,1) double = 20  % Vertical wavelength of the QBO wind oscillation, in km.
		qbo_u      (1,1) double = 8   % Peak zonal QBO wind amplitude, in m/s.
		qbo_v      (1,1) double = 3   % Peak meridional QBO wind amplitude, in m/s.
		qbo_alt    (1,1) double = 17  % Lower altitude of the QBO region, in km.

		ou_alpha_slope (1,1) double = atan(3/20)  % Terrain slope used to estimate orographic uplift.
		ou_H_lift      (1,1) double = 2           % Vertical decay scale for orographic uplift, in km.

		gw_nmodes     (1,1) double = 20    % Number of gravity-wave modes summed into the profile.
		gw_amp        (1,1) double = 2.5   % Horizontal gravity-wave wind amplitude scale, in m/s.
		gw_max_lambda (1,1) double = 4     % Longest gravity-wave vertical wavelength, in km.
		gw_damp_scale (1,1) double = 12    % Upper-atmosphere gravity-wave damping scale, in km.
		gw_cf         (1,1) double = 0.05  % Ratio coupling vertical gravity-wave motion to horizontal motion.
		lw_Hs         (1,1) double = 7     % Atmospheric density scale height used for wave amplitude growth, in km.

		jitter_amp (1,1) double = 0.4  % Amplitude of smooth range-to-range wind perturbations, in m/s.

		plume_count   (1,1) double = 4
		plume_max_alt (1,1) double = 6

		kt_vaf            (1,1) double = 0.25   % Vertical-to-horizontal turbulence amplitude factor.
		kt_bf             (1,1) double = 1      % Baseline multiplier for turbulence strength.
		kt_maxT           (1,1) double = 2.5    % Maximum extra turbulence multiplier in unstable layers.
		kt_Ric            (1,1) double = 0.25   % Critical Richardson number used to flag unstable layers.
		kt_tlpeak         (1,1) double = 3      % Center altitude of the enhanced turbulence layer, in km.
		kt_vthick         (1,1) double = 2.5    % Vertical thickness of the enhanced turbulence layer, in km.
		lw_N_bv           (1,1) double = 0.012  % Brunt–Väisälä buoyancy frequency, in rad/s.
		turb_interm_sigma (1,1) double = 0.5    % Log-normal intermittency spread for turbulence strength.
	end
	methods
		function obj = PhysicalWindConfig(values)
			if nargin > 0, utils.assign_config_properties(obj,values); end
		end
		function values = toStruct(obj)
			values = utils.config_object_to_struct(obj);
		end
	end
end
