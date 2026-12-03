# Plymouth theme images in $dir; @name@ comes from plymouth-theme.nix
set -eu
export LC_ALL=C.UTF-8
dir="$out/share/plymouth/themes/palette"
mkdir -p "$dir"
cd "$dir"

# background: a radial vignette, lighter behind the card (as in the GRUB theme)
magick -size 1920x1080 radial-gradient:"@mantle@"-"@background@" background.png

# snowflake: one accent colour, no glow
magick -background none -density 600 "@snowflake@" -resize 150x150 \
  -fill "@accent@" -colorize 100 PNG32:logo.png

# spinner dots, one per step of the wave
for i in 0 1 2 3 4 5 6; do
  magick -size 16x16 xc:none -fill "@accent@" -draw "circle 8,8 8,2" "PNG32:dot-$i.png"
done

# the card the prompt sits in, and the passphrase field inside it
magick -size 380x210 xc:none -fill "@mantle@e6" -stroke "@surface@" -strokewidth 2 \
  -draw "roundrectangle 1,1 378,208 16,16" PNG32:card.png
magick -size 300x46 xc:none -fill "@background@" -stroke "@surface@" -strokewidth 2 \
  -draw "roundrectangle 1,1 298,44 22,22" PNG32:box.png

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
