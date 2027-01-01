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
