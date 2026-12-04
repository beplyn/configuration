# GRUB theme assets in $out; @name@ comes from grub-theme.nix
# GRUB only reads 8-bit RGB(A) PNGs: slices and icons are forced to PNG32
set -eu
# $'\uXXXX' below needs a UTF-8 locale
export LC_ALL=C.UTF-8
mkdir -p "$out/icons"
cd "$out"

font() {
  find "@fontDir@" -name "*-$1.ttf" | sort | head -n1
}
regular="$(font Regular)"
bold="$(font Bold)"
bold="${bold:-$regular}"

# ascii, latin-1, arrows, bullets: the whole font would take seconds to load
range=0x20-0x7E,0xA0-0xFF,0x2190-0x21FF,0x2022-0x2022
grub-mkfont -n Maple -s @px20@ -r "$range" -o maple-20.pf2 "$regular"
grub-mkfont -n Maple -s @px24@ -r "$range" -o maple-24.pf2 "$regular"
grub-mkfont -n Maple -s @px28@ -r "$range" -o maple-28.pf2 "$regular"
grub-mkfont -n Maple -s @px28@ -r "$range" -o maple-bold-28.pf2 "$bold"
grub-mkfont -n Maple -s @px60@ -r "$range" -o maple-bold-60.pf2 "$bold"

# slice <file> <name> <size> <corner>: cut a square into GRUB's nine box parts
slice() {
  local f=$1 name=$2 s=$3 c=$4
  local m=$((s - 2 * c)) far=$((s - c))
  magick "$f" -crop "${c}x${c}+0+0" +repage "PNG32:${name}_nw.png"
  magick "$f" -crop "${m}x${c}+${c}+0" +repage "PNG32:${name}_n.png"
  magick "$f" -crop "${c}x${c}+${far}+0" +repage "PNG32:${name}_ne.png"
  magick "$f" -crop "${c}x${m}+0+${c}" +repage "PNG32:${name}_w.png"
  magick "$f" -crop "${m}x${m}+${c}+${c}" +repage "PNG32:${name}_c.png"
  magick "$f" -crop "${c}x${m}+${far}+${c}" +repage "PNG32:${name}_e.png"
  magick "$f" -crop "${c}x${c}+0+${far}" +repage "PNG32:${name}_sw.png"
  magick "$f" -crop "${m}x${c}+${c}+${far}" +repage "PNG32:${name}_s.png"
  magick "$f" -crop "${c}x${c}+${far}+${far}" +repage "PNG32:${name}_se.png"
  rm "$f"
}

# box name size radius fill stroke strokewidth corner: rounded rect, sliced
box() {
  local name=$1 s=$2 r=$3 fill=$4 stroke=$5 w=$6 c=$7
  local lo=$((w / 2)) hi=$((s - 1 - w / 2))
  magick -size "${s}x${s}" xc:none -fill "$fill" -stroke "$stroke" -strokewidth "$w" \
    -draw "roundrectangle $lo,$lo $hi,$hi $r,$r" box.png
  slice box.png "$name" "$s" "$c"
}

# pill <name> <colour>: a thin bar, centred in GRUB's 28px row
pill() {
  magick -size @px28@x@px28@ xc:none -fill "$2" -draw "roundrectangle 0,@px10@ $((@px28@ - 1)),@px17@ @px4@,@px4@" pill.png
  slice pill.png "$1" @px28@ @px10@
}

# the card is the menu's own box; the selection is a soft accent tint with a hairline
box panel @px96@ @px12@ "@mantle@e6" "@accent@59" 2 @px12@
# the selected entry is a solid accent; the others are rounded rows of the card's mantle
box select @px56@ @px10@ "@accent@66" "@accent@" 2 @px10@
box item @px56@ @px10@ "@mantle@d9" "@surface@" 2 @px10@
pill track "@surface@"
pill fill "@accent@"
box thumb @px12@ @px4@ "@muted@" none 0 @px4@

# background: the random wallpaper, cover-cropped to the screen, darker towards
# the bottom so the menu reads on any picture
magick "@bootImage@" -resize @width@x@height@^ -gravity center -extent @width@x@height@ bg.png
magick -size @width@x@height@ gradient:"rgba(0,0,0,0.25)"-"rgba(0,0,0,0.7)" scrim.png
magick bg.png scrim.png -composite grid.png
rm scrim.png
# the glass column behind the menu: the wallpaper blurred and tinted, as on the LUKS screen
magick grid.png \( grid.png -blur 0x$((40 * @height@ / 1440)) \
  -crop $((@width@ * 46 / 100))x@height@+0+0 +repage -fill "@background@" -colorize 45 \) \
  -composite grid.png
# a rainbow foot along the bottom edge, one colour per palette accent
stripe=()
for c in "@red@" "@orange@" "@yellow@" "@green@" "@cyan@" "@blue@" "@purple@"; do
  stripe+=(xc:"$c")
done
magick -size 275x5 "${stripe[@]}" +append -resize '@width@x5!' stripe.png
magick grid.png \
  stripe.png -geometry +0+$((@height@ - 5)) -composite \
  png24:background.png
rm bg.png grid.png stripe.png

# icon class glyph colour: Nerd Font glyph, trimmed and centred in the icon box
icon() {
  magick -background none -fill "$3" -font "$regular" -pointsize 96 label:"$2" \
    -trim +repage -resize @px30@x@px30@ -gravity center -extent @px36@x@px36@ "PNG32:icons/$1.png"
}
icon nixos      $'' "@subtext@"
icon submenu    $'' "@subtext@"
icon efi        $'' "@subtext@"
icon windows    $'' "@subtext@"
icon gnu-linux  $'' "@subtext@"
icon linux      $'' "@subtext@"
icon os         $'' "@subtext@"
icon arch       $'' "@subtext@"
icon debian     $'' "@subtext@"
icon ubuntu     $'' "@subtext@"
icon fedora     $'' "@subtext@"
icon manjaro    $'' "@subtext@"
icon opensuse   $'' "@subtext@"
icon gentoo     $'' "@subtext@"
icon macosx     $'' "@subtext@"

cp "@themeTxt@" theme.txt
