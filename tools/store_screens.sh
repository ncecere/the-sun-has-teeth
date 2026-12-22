#!/bin/bash
# Retakes the eight store pictures from the running game and puts them in store/screens.
# Run after anything that changes how the game looks, or after new voyages are recorded.
set -e; cd "$(dirname "$0")/.."; LINES_MAX=60 tools/shots.sh --size=1920x1080 store
.venv/bin/python - <<'EOF'
import os,time
from PIL import Image
for a,b in dict(store_1_steal='01_steal',store_2_orchard='02_orchard',store_3_regent='03_noon_regent',store_8_route='04_route',store_5_tides='05_mother_of_tides',store_6_hunger='06_first_hunger',store_4_three='07_three_at_once',store_7_ink='08_ink_tide').items():
    f=f'tests/out/{a}_1920x1080.png'; assert time.time()-os.path.getmtime(f)<300,f+' is old'
    Image.open(f).convert('RGB').save(f'store/screens/{b}.jpg',quality=92,subsampling=0)
print('8 pictures')
EOF
