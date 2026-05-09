# get-audio

Batch download YouTube videos as MP3 audio files using a simple text-file playlist.

## Requirements

- [yt-dlp](https://github.com/yt-dlp/yt-dlp): `brew install yt-dlp`
- bash

## Usage

1. Edit `url.txt` to list what you want to download (see format below).
2. Run the script:
   ```
   ./download.sh
   ```
3. Files are saved to `./downloads/` next to the script.

## url.txt format

Each non-comment line has up to three pipe-delimited fields:

```
name|url|option
```

| Field  | Required | Description |
|--------|----------|-------------|
| name   | yes      | Output filename (without extension). |
| url    | yes      | YouTube video or playlist URL. |
| option | no       | Empty (single file), `split` (one file per chapter), or `playlist` (one file per playlist entry). |

Lines starting with `#` set an **album name** that gets prefixed to every following filename as `<album>_<name>`, until the next `#` line.

### Example

```
#MyAlbum
track1|https://www.youtube.com/watch?v=abc123|
track2|https://www.youtube.com/watch?v=def456|split

#Audiobook
chapter|https://www.youtube.com/watch?v=xyz789|split
```

This produces:
- `downloads/MyAlbum_track1.mp3`
- `downloads/MyAlbum_track2_01_<chapter title>.mp3`, `..._02_...`, etc.
- `downloads/Audiobook_chapter_01_<chapter title>.mp3`, ...
