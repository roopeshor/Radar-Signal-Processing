classdef ClutterConfig < handle
	%CLUTTERCONFIG Composes system, ground, bright-band, and stray-peak settings.
	properties
		system (1,1) SystemClutterConfig
		strayPeaks (1,1) StrayPeakConfig

		% Bright band
		bb_count (1,1) double {mustBeInteger,mustBeNonnegative} = 2
		bb_heightBins (1,:) double = [] % Optional fixed range-bin centers; empty selects them randomly.
		bb_thicknessBins (1,2) double = [1 2] % Inclusive range of bright-band thicknesses, in range bins.
		bb_boostDB (1,2) double = [28 38] % Inclusive reflectivity boost range, in dB.

		% Ground clutter
		gc_relativePower (1,1) double {mustBeNonnegative} = 0.005 % Power ratio relative to the weather echo.
		gc_sigmaBins (1,2) double = [4 30] % Gaussian width range in Doppler-bin units across altitude.

		% Perlin noise
		pn_meanUVW (1,3) double = [0 0 0] % Mean [U,V,W] wind components, in m/s.
		pn_amplitudeUVW (1,3) double = [8 7 1.5] % Per-component Perlin variation amplitude, in m/s.
		pn_knotSpacingBins (1,3) double {mustBePositive} = [22 30 16] % Per-component base knot spacing, in range bins.
		pn_octaves (1,1) double {mustBeInteger,mustBePositive} = 3 % Number of Perlin scales combined per wind component.
	end
	methods
		function obj = ClutterConfig(values)
			obj.system = SystemClutterConfig();
			obj.strayPeaks = StrayPeakConfig();
			if nargin == 0, return; end
			if isfield(values,"system"), obj.system = SystemClutterConfig(values.system); end
			if isfield(values,"strayPeaks"), obj.strayPeaks = StrayPeakConfig(values.strayPeaks); end
			utils.assign_config_properties(obj,rmfield_if_present(values,["system","strayPeaks"]));
		end
		function values = toStruct(obj)
			values = utils.config_object_to_struct(obj);
		end
	end
end

function out = rmfield_if_present(in,names)
out = in;
for name = names
	if isfield(out,name), out = rmfield(out,name); end
end
end
