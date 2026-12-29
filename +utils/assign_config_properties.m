function assign_config_properties(target, values)
%UTILS.ASSIGN_CONFIG_PROPERTIES Apply fields from a config struct to a handle config.
arguments
	target (1,1) handle
	values (1,1) struct
end
names = fieldnames(values);
for k = 1:numel(names)
	name = names{k};
	if ~isprop(target,name)
		error("config:UnknownProperty", ...
			"%s has no configuration property named '%s'.",class(target),name);
	end
	target.(name) = values.(name);
end
end
