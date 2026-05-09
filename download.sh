#!/bin/bash

# Directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
URL_FILE="$SCRIPT_DIR/url.txt"
DOWNLOAD_DIR="$SCRIPT_DIR/downloads"

# Check if url.txt exists
if [[ ! -f "$URL_FILE" ]]; then
  echo "Error: url.txt not found"
  exit 1
fi

# Create downloads folder if it doesn't exist
mkdir -p "$DOWNLOAD_DIR"

# Track current album name
current_album=""

# Read each line and download
while IFS='|' read -r name url options || [[ -n "$name" ]]; do
  # Skip empty lines
  [[ -z "$name" ]] && continue

  # Skip comment lines ("# " or "#!" — hash followed by space or bang)
  [[ "$name" == "#" || "$name" == \#\ * || "$name" == \#!* ]] && continue

  # If line starts with #, set album name
  if [[ "$name" == \#* ]]; then
    current_album="${name#\#}"
    echo "Album: $current_album"
    continue
  fi

  # Skip lines without URL
  [[ -z "$url" ]] && continue

  # Build filename with album prefix
  if [[ -n "$current_album" ]]; then
    filename="${current_album}_${name}"
  else
    filename="$name"
  fi

  # Check download options
  if [[ "$options" == "playlist" ]]; then
    echo "Downloading playlist: $filename"
    yt-dlp -x --audio-format mp3 --yes-playlist \
      -o "$DOWNLOAD_DIR/${filename}_%(playlist_index)02d_%(title)s.%(ext)s" \
      "$url"
  elif [[ "$options" == "split" ]]; then
    echo "Downloading (split by chapters): $filename"
    yt-dlp -x --audio-format mp3 --no-playlist --split-chapters \
      -o "chapter:$DOWNLOAD_DIR/${filename}_%(section_number)02d_%(section_title)s.%(ext)s" \
      "$url"
  else
    echo "Downloading: $filename"
    yt-dlp -x --audio-format mp3 --no-playlist -o "$DOWNLOAD_DIR/${filename}.%(ext)s" "$url"
  fi
done < "$URL_FILE"

echo "Done!"
