classdef WindConfig < handle
	%WINDCONFIG Selects and stores wind-profile generator settings.
	properties
				generator (1,1) string = "physical" % Selects "physical" or "perlin" wind generation.
		physical (1,1) PhysicalWindConfig
		perlin (1,1) PerlinWindConfig
	end
	methods
		function obj = WindConfig(values)
			obj.physical = PhysicalWindConfig();
			obj.perlin = PerlinWindConfig();
			if nargin == 0, return; end
			if isfield(values,"generator"), obj.generator = string(values.generator); end
			if isfield(values,"physical")
				if isa(values.physical,"PhysicalWindConfig"), obj.physical = values.physical;
				else, obj.physical = PhysicalWindConfig(values.physical); end
			end
			if isfield(values,"perlin")
				if isa(values.perlin,"PerlinWindConfig"), obj.perlin = values.perlin;
				else, obj.perlin = PerlinWindConfig(values.perlin); end
			end
		end
		function values = toStruct(obj)
			values = utils.config_object_to_struct(obj);
		end
	end
end
