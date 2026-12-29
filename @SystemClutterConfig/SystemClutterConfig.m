classdef SystemClutterConfig < handle
	%SYSTEMCLUTTERCONFIG Configures the smeared zero-Doppler system contribution.
	properties
		relativePower (1,1) double {mustBeNonnegative} = 0.2 % Power ratio relative to the weather echo.
		sigmaBins (1,2) double = [1 8] % Gaussian width range in Doppler-bin units across altitude.
	end
	methods
		function obj = SystemClutterConfig(values)
			if nargin > 0, utils.assign_config_properties(obj,values); end
		end
		function values = toStruct(obj)
			values = utils.config_object_to_struct(obj);
		end
	end
end
