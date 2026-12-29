classdef Config < handle
	%CONFIG Mutable root configuration for a reproducible synthetic observation.
	properties
		schema (1,1) string = "synth-config-2"
		seed (1,1) double = 20261228
		rngAlgorithm (1,1) string = "mt19937ar"
		altitudeRange (1,1) string = "lower"
		headerOverrides (1,1) struct = struct()
		observationTime (1,1) datetime = NaT
		wind (1,1) WindConfig
		spectrum (1,1) SpectrumConfig
		clutter (1,1) ClutterConfig
	end
	methods
		function obj = Config()
			obj.wind = WindConfig();
			obj.spectrum = SpectrumConfig();
			obj.clutter = ClutterConfig();
		end
		function values = toStruct(obj)
			% Keep JSON plain and stable while the in-memory config remains composed objects.
			if isnat(obj.observationTime)
				timeValue = "";
			else
				timeValue = string(obj.observationTime,"yyyy-MM-dd'T'HH:mm:ss.SSS");
			end
			values = struct( ...
				"schema",obj.schema,"seed",obj.seed, ...
				"rngAlgorithm",obj.rngAlgorithm,"altitudeRange",obj.altitudeRange, ...
				"headerOverrides",obj.headerOverrides, ...
				"observationTime",timeValue, ...
				"wind",obj.wind.toStruct(), ...
				"spectrum",obj.spectrum.toStruct(), ...
				"clutter",obj.clutter.toStruct());
		end
	end
end
