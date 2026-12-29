function write_csv(filepath, headers, values)
%IO.WRITE_CSV Write numeric columns with an exact CSV header row.
arguments
	filepath (1,1) string
	headers (1,:) string
	values (:,:) double
end
if size(values,2) ~= numel(headers)
	error("io:CsvColumnCountMismatch", ...
		"The number of CSV headers must match the number of data columns.");
end

fid = fopen(filepath, "w", "n", "UTF-8");
if fid < 0
	error("io:CsvOpenFailed", "Could not open %s for writing.", filepath);
end
cleanup = onCleanup(@() fclose(fid));

header_line = strjoin(headers, ",") + newline;
if fwrite(fid, header_line, "char") ~= strlength(header_line)
	error("io:CsvWriteFailed", "Could not write the CSV header to %s.", filepath);
end

format = strjoin(repmat("%.17g", 1, numel(headers)), ",") + newline;
for row = 1:size(values,1)
	if fprintf(fid, char(format), values(row,:)) < 0
		error("io:CsvWriteFailed", "Could not write CSV row %d to %s.", row, filepath);
	end
end
end
