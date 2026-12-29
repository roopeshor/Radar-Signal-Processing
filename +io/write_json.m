function write_json(value, filepath)
%IO.WRITE_JSON Write a MATLAB struct in UTF-8 JSON form.
arguments
	value (1,1) struct
	filepath (1,1) string
end
jsonText = jsonencode(value,"PrettyPrint",true);
fid = fopen(filepath,"w","n","UTF-8");
if fid < 0, error("io:JsonOpenFailed","Could not open %s",filepath); end
cleanup = onCleanup(@() fclose(fid));
count = fwrite(fid,jsonText,"char");
if count ~= strlength(jsonText)
	error("io:JsonWriteFailed","Could not write complete JSON to %s",filepath);
end
end
