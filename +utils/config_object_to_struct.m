function value = config_object_to_struct(source)
%UTILS.CONFIG_OBJECT_TO_STRUCT Recursively convert composed config objects to structs.
arguments
	source
end
arguments (Output)
	value
end
if isobject(source)
	names = properties(source);
	value = struct();
	for k = 1:numel(names)
		value.(names{k}) = utils.config_object_to_struct(source.(names{k}));
	end
	return;
end
if isstruct(source) && isscalar(source)
	value = source;
	names = fieldnames(source);
	for k = 1:numel(names)
		value.(names{k}) = utils.config_object_to_struct(source.(names{k}));
	end
else
	value = source;
end
end
