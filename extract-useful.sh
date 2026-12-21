#! /bin/bash

# Run from the repo, wherever this was called from
cd "$(dirname "$(readlink -f "$0")")" || exit 1

echo "missing config files=.config/pip/pip.conf .pypirc .aws/config"


function mv-to-old-files-dir () {
  full_filename="$1"
  target_dir="$2"
  
  if [[ -e "$full_filename" ]]; then
    mv "$full_filename" "$target_dir"
  fi
}


mkdir -p "${HOME}/old-dot-files"

while IFS= read -r short_file_name; do
  mv-to-old-files-dir "${HOME}/${short_file_name}" "${HOME}/old-dot-files/"
  cp "home-files/${short_file_name}" "${HOME}/"
done < home_files.txt


mkdir -p "${HOME}/bin" "${HOME}/old-bin-files"

for file in bin-files/*; do
  [[ -f "$file" ]] || continue
  name="${file##*/}"
  mv-to-old-files-dir "${HOME}/bin/${name}" "${HOME}/old-bin-files/"
  cp "$file" "${HOME}/bin/"
done


# Every file under the repo .config tree, with its path relative to .config
while IFS= read -r config_file; do
  rel_dir="$(dirname "$config_file")"
  config_dir="${HOME}/.config/${rel_dir}"
  old_dir="${HOME}/old-config/${rel_dir}"
  mkdir -p "$config_dir" "$old_dir"
  mv-to-old-files-dir "${HOME}/.config/${config_file}" "${old_dir}/"
  cp ".config/${config_file}" "${config_dir}/"
done < <(find .config -type f -printf '%P\n')
