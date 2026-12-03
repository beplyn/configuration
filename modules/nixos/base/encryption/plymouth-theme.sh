# Plymouth theme images in $dir; @name@ comes from plymouth-theme.nix
set -eu
export LC_ALL=C.UTF-8
dir="$out/share/plymouth/themes/palette"
mkdir -p "$dir"
cd "$dir"

# background: the random wallpaper, cover-cropped, darker towards the bottom, and the rainbow foot
magick "@bootImage@" -resize 1920x1080^ -gravity center -extent 1920x1080 \
  \( -size 1920x1080 gradient:"rgba(0,0,0,0.25)"-"rgba(0,0,0,0.7)" \) -composite bg.png
stripe=()
for c in "@red@" "@orange@" "@yellow@" "@green@" "@cyan@" "@blue@" "@purple@"; do
  stripe+=(xc:"$c")
done
magick -size 275x5 "${stripe[@]}" +append -resize '1920x5!' stripe.png
magick bg.png stripe.png -geometry +0+1075 -composite png24:background.png
rm bg.png stripe.png

# snowflake: two-tone from blue to accent, with a bright edge
magick -background none -density 600 "@snowflake@" -resize 150x150 \
  -channel RGB -colorspace gray -auto-level +level-colors "@blue@","@accent@" +channel PNG32:logo.png

# spinner dots: one per palette colour, as in the rainbow foot
i=0
for c in "@red@" "@orange@" "@yellow@" "@green@" "@cyan@" "@blue@" "@purple@"; do
  magick -size 16x16 xc:none -fill "$c" -draw "circle 8,8 8,2" "PNG32:dot-$i.png"
  i=$((i + 1))
done

# the card the prompt sits in, with an accent edge, and the passphrase field inside it
magick -size 380x210 xc:none -fill "@mantle@e6" -stroke "@accent@66" -strokewidth 2 \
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
