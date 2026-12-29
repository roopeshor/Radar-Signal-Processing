function ensure_folder(folder_path)
arguments
	folder_path (1,1) string
end
if ~isfolder(folder_path)
	mkdir(folder_path);
end
end
