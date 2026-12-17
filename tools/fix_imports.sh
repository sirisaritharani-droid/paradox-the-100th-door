#!/bin/sh
# Turns on mipmaps for 3D textures and marks normal maps. Run after adding textures, then re-import.
cd "$(dirname "$0")/../assets/textures" || exit 1
for f in *.png.import; do sed -i.bak 's/mipmaps\/generate=false/mipmaps\/generate=true/' "$f"; done
for f in *_normal.png.import; do sed -i.bak 's/compress\/normal_map=0/compress\/normal_map=1/' "$f"; done
rm -f ./*.bak
