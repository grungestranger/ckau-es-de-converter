#!/bin/bash

ROMS_DIR="${1%*/}"
ES_DIR="${2%*/}"
SYS="${3%*/}"
SHOULD_MOVE=false
SHOULD_DELETE_EMPTY_SYS_DIRS=false

if [ ! -d "$ROMS_DIR" ]; then
    echo "$ROMS_DIR/ is not a directory" >&2
    exit 1
fi

if [ ! -d "$ES_DIR" ]; then
    echo "$ES_DIR/ is not a directory" >&2
    exit 1
fi

if [[ "$SYS" != "" ]] && [ ! -d "$ROMS_DIR/$SYS" ]; then
    echo "$ROMS_DIR/$SYS/ is not a directory" >&2
    exit 1
fi

for arg in "$@"; do
	case "$arg" in
		"--move")
			SHOULD_MOVE=true;;
		"--delete-empty-sys-dirs")
			SHOULD_DELETE_EMPTY_SYS_DIRS=true;;
	esac
done

for sys_dir in "$ROMS_DIR/"*; do
	if [ -d "$sys_dir" ]; then
		sys_dir_basename="$(basename "$sys_dir")"

		if [ -z "$(ls -A "$sys_dir")" ]; then
			if $SHOULD_DELETE_EMPTY_SYS_DIRS; then
				echo "deleting: $sys_dir"
				rm -rf "$sys_dir"
			fi
		elif [[ "$SYS" == "$sys_dir_basename" ]] || [[ "$SYS" == "" ]]; then
			sys_dir_basename="$(basename "$sys_dir")"

			# gamelist

			gamelist="$sys_dir/gamelist.xml"
			es_gamelists_dir="$ES_DIR/gamelists/$sys_dir_basename"
			es_gamelist="$es_gamelists_dir/gamelist.xml"

			if [ -f "$gamelist" ] && [ ! -f "$es_gamelist" ]; then
				if [ ! -d "$es_gamelists_dir" ]; then
		    			echo "creating: $es_gamelists_dir"
		    			mkdir "$es_gamelists_dir"
				fi

				if $SHOULD_MOVE; then
					echo "moving: $gamelist to $es_gamelist"
					mv "$gamelist" "$es_gamelist"
				else
					echo "copying: $gamelist to $es_gamelist"
					cp "$gamelist" "$es_gamelist"
				fi
			fi

			# media

			media_dir="$sys_dir/media"
			es_media_dir="$ES_DIR/downloaded_media/$sys_dir_basename"

			if [ -d "$media_dir" ] && [ ! -d "$es_media_dir" ]; then
				if $SHOULD_MOVE; then
					echo "moving: $media_dir to $es_media_dir"
					mv "$media_dir" "$es_media_dir"
				else
					echo "copying: $media_dir to $es_media_dir"
					cp -r "$media_dir" "$es_media_dir"
				fi
			fi

			if [ -d "$es_media_dir" ]; then
				for dir_from in "$es_media_dir/"*; do
					case "$(basename "$dir_from")" in
						"art")
							dir_to_basename="screenshots";;
						"boxart")
							dir_to_basename="covers";;
						"manual")
							dir_to_basename="manuals";;
						"video")
							dir_to_basename="videos";;
						"wheel")
							dir_to_basename="marquees";;
						*)
							dir_to_basename="";;
					esac

					if [[ "$dir_to_basename" != "" ]]; then
						dir_to="$es_media_dir/$dir_to_basename"
						
						if [ ! -d "$dir_to" ]; then
							echo "moving: $dir_from to $dir_to"
							mv "$dir_from" "$dir_to"
						fi
					fi
				done

				for dir in "$es_media_dir/"*; do
					case "$(basename "$dir")" in
						"screenshots")
							part="screenshot";;
						"covers")
							part="boxart";;
						"fanart")
							part="fanart";;
						"manuals")
							part="manual";;
						"videos")
							part="video";;
						"marquees")
							part="wheel";;
						*)
							part="";;
					esac

					if [[ "$part" != "" ]]; then
						for item in "$dir/"*"-$part."*; do
							if [ -f "$item" ]; then
								item_new_path="${item/"-$part."/"."}"

								echo "moving: $item to $item_new_path"
								mv "$item" "$item_new_path"
							fi
						done
					fi
				done

				# nested dirs

				sys_dir_len="$((${#sys_dir} + 1))"

				find "$sys_dir/"*"/"* -not \( -path "$sys_dir/media/*" -prune \) -type f -print0 2>/dev/null | while IFS= read -r -d '' file; do
					echo "$file"

					file_basename="$(basename "$file")"
					file_basename_wo_ext="${file_basename%"."*}."
					file_dir="$(dirname "$file")"
					file_middle_path="${file_dir:"$sys_dir_len"}"

					find "$es_media_dir/"*"/$file_basename_wo_ext"* -type f -maxdepth 0 -print0 2>/dev/null | while IFS= read -r -d '' media_file; do
						media_file_basename="$(basename "$media_file")"
						media_file_dir="$(dirname "$media_file")"
						media_file_new_dir="$media_file_dir/$file_middle_path"
						media_file_new_path="$media_file_new_dir/$media_file_basename"

						if [ ! -f "$media_file_new_path" ]; then
							if [ ! -d "$media_file_new_dir" ]; then
								echo "creating: $media_file_new_dir"
								mkdir -p "$media_file_new_dir"
							fi

							echo "moving: $media_file to $media_file_new_path"
							mv "$media_file" "$media_file_new_path"
						fi
					done
				done
			fi
		fi
	fi
done

