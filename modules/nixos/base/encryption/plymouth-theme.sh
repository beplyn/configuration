# Plymouth theme images in $dir; @name@ comes from plymouth-theme.nix
# drawn for a 2560x1440 screen; unlock.script scales them to the real one
set -eu
export LC_ALL=C.UTF-8
dir="$out/share/plymouth/themes/palette"
mkdir -p "$dir"
cd "$dir"

# background: the random wallpaper, cover-cropped, darker towards the bottom
magick "@bootImage@" -resize 2560x1440^ -gravity center -extent 2560x1440 \
  \( -size 2560x1440 gradient:"rgba(0,0,0,0.25)"-"rgba(0,0,0,0.7)" \) -composite background.png

# the glass column: the same wallpaper, blurred, tinted with the background colour
magick "@bootImage@" -resize 2560x1440^ -gravity center -extent 2560x1440 -blur 0x40 \
  -crop 1178x1440+0+0 +repage -fill "@background@" -colorize 45 glass.png

# the greeter's font: fixed text is drawn here, so it matches the greeter exactly
font() {
  find "@fontDir@" -name "*-$1.ttf" | sort | head -n1
}
regular="$(font Regular)"
bold="$(font Bold)"
bold="${bold:-$regular}"
magick -background none -font "$bold" -pointsize 132 -fill "@accent@" \
  label:"@host@" -trim +repage PNG32:title.png
magick -background none -font "$regular" -pointsize 18 -fill "@subtext@" \
  label:"encrypted disk" -trim +repage PNG32:subtitle.png

# the snowflake, one accent colour, smaller, and the thin ring it sits in
magick -background none -density 600 "@snowflake@" -resize 112x112 \
  -fill "@accent@" -colorize 100 PNG32:logo.png
magick -size 176x176 xc:none -fill none -stroke "@accent@" -strokewidth 3 \
  -draw "circle 88,88 88,4" PNG32:ring.png

# dots: one per palette colour, in the spinner and the passphrase
i=0
for c in "@red@" "@orange@" "@yellow@" "@green@" "@cyan@" "@blue@" "@purple@"; do
  magick -size 16x16 xc:none -fill "$c" -draw "circle 8,8 8,2" "PNG32:dot-$i.png"
  i=$((i + 1))
done

# the card, as in the greeter, and the passphrase field inside it
magick -size 400x220 xc:none -fill "@mantle@e6" -stroke "@accent@66" -strokewidth 2 \
  -draw "roundrectangle 1,1 398,218 16,16" PNG32:card.png
magick -size 336x60 xc:none -fill "@background@" -stroke "@surface@" -strokewidth 2 \
  -draw "roundrectangle 1,1 334,58 14,14" PNG32:box.png
# the same field, edged red, for a wrong passphrase
magick -size 336x60 xc:none -fill "@background@" -stroke "@red@" -strokewidth 2 \
  -draw "roundrectangle 1,1 334,58 14,14" PNG32:box-error.png
# the unlock wipe: a soft band, clear at both edges, scaled by unlock.script
magick \( -size 128x256 gradient:"@accent@-@accent@00" -rotate 90 \) \
  \( -size 128x256 gradient:"@accent@00-@accent@" -rotate 90 \) +append PNG32:wipe.png

cp "@script@" palette.script
cat > palette.plymouth <<EOF
[Plymouth Theme]
Name=palette
Description=Palette-built unlock screen
ModuleName=script

[script]
ImageDir=$dir
ScriptFile=$dir/palette.script
EOF
