#!/bin/sh
# Makes the .metal files of libraries/noice/boxes.na again. It needs Noira and spirv-cross:
#   tools/metal.sh path/to/noira
set -e
noira=$(realpath "$1")
library=$(realpath "$(dirname "$0")/../libraries/noice")
place=$(mktemp -d)
cp "$library/boxes.na" "$place"
{
  echo "use boxes"
  echo
  echo "fn main()"
  for name in packed_corners light_corners list_corners box_dots light_dots; do
    echo "  try write_file(\"$name.spv\", spirv($name))"
  done
} > "$place/main.na"
cd "$place"
"$noira" build main.na --out main > /dev/null
./main
# Metal counts from the bottom to the top there.
for name in packed_corners light_corners list_corners; do
  spirv-cross --msl --msl-version 20300 --flip-vert-y "$name.spv" --output "$library/$name.metal"
done
for name in box_dots light_dots; do
  spirv-cross --msl --msl-version 20300 "$name.spv" --output "$library/$name.metal"
done
rm -r "$place"
