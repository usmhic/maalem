# Fonts

The app ships its own fonts, so text looks the same on every phone and matches
the web app.

| Font | Used for | Licence |
| --- | --- | --- |
| [Inter](https://rsms.me/inter/) | Latin text: French, English, Spanish | SIL Open Font License 1.1, [Inter-OFL.txt](Inter-OFL.txt) |
| [IBM Plex Sans Arabic](https://github.com/IBM/plex) | Arabic text | SIL Open Font License 1.1, [IBMPlexSansArabic-OFL.txt](IBMPlexSansArabic-OFL.txt) |

Each comes in four weights (400, 500, 600, 700). The Inter files are cut down to
the Latin characters the app needs. The IBM Plex Sans Arabic files are the
originals, unchanged, because its licence reserves the name "Plex" for
unmodified copies.

## How the files were made

The sources are the files in the [Google Fonts repository](https://github.com/google/fonts)
(`ofl/inter/Inter[opsz,wght].ttf` and `ofl/ibmplexsansarabic/*.ttf`). The Plex
files are copied as they are. Inter is made with
[fontTools](https://github.com/fonttools/fonttools) (`pip install fonttools`):

```sh
# Inter: one static instance per weight at text optical size, Latin only.
for w in 400:Regular 500:Medium 600:SemiBold 700:Bold; do
  fonttools varLib.instancer "Inter[opsz,wght].ttf" wght=${w%%:*} opsz=14 -o Inter-${w##*:}.full.ttf
  pyftsubset Inter-${w##*:}.full.ttf --layout-features='*' \
    --unicodes="U+0000-017F,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+2000-206F,U+20AC,U+2122,U+2190-2199,U+2212,U+2215,U+FEFF,U+FFFD" \
    --output-file=Inter-${w##*:}.ttf
done
```
