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

# the snowflake, one accent colour, and the thin ring it sits in
magick -background none -density 600 "@snowflake@" -resize 144x144 \
  -fill "@accent@" -colorize 100 PNG32:logo.png
magick -size 200x200 xc:none -fill none -stroke "@accent@" -strokewidth 3 \
  -draw "circle 100,100 100,4" PNG32:ring.png

# spinner dots: one accent colour
for i in 0 1 2 3 4 5 6; do
  magick -size 16x16 xc:none -fill "@accent@" -draw "circle 8,8 8,2" "PNG32:dot-$i.png"
done

# the card, as in the greeter, and the passphrase field inside it
magick -size 400x220 xc:none -fill "@mantle@e6" -stroke "@accent@66" -strokewidth 2 \
  -draw "roundrectangle 1,1 398,218 16,16" PNG32:card.png
magick -size 336x60 xc:none -fill "@background@" -stroke "@surface@" -strokewidth 2 \
  -draw "roundrectangle 1,1 334,58 14,14" PNG32:box.png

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
