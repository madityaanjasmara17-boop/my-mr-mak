#!/bin/sh
# Rebuilds every vampire GIF from its Google Vids source video (24 fps).
# Run from projects/mak-buddy: sh characters/vampire/src/rebuild-gifs.sh
G() { node tools/make-gif.mjs "characters/vampire/src/$1.mp4" --character vampire --height 360 --replace "${@:2}" 2>&1 | grep -E '"registered"|warning|make-gif: [a-z]+ ' ; }
G idle-a --id idle-a --label "Idle santai" --type idle --start 1.0 --boomerang
G idle-b --id idle-b --label "Idle lirik" --type idle --end 2.2 --boomerang
G stretch --id stretch --label "Peregangan" --type fidget
G hair-twirl --id hair-twirl --label "Mainin rambut" --type fidget
G peek --id peek --label "Ngintip" --type fidget
G bat-wink --id bat-wink --label "Kelelawar kedip" --type fidget
G dance --id dance --label "Joget" --type dance
G walk-v2 --id walk --label "Jalan" --type walk --start 1.0 --loop-find 0.7
G talk --id talk --label "Ngomong" --type talk
G think --id think --label "Mikir" --type think --boomerang
G greet --id greet --label "Lambai" --type greet
G pat --id pat --label "Dielus" --type pat --speck 0.05
G happy --id happy --label "Senang" --type emote --moods senang,manja
G sulk --id sulk --label "Ngambek" --type emote --moods ngambek
G sad --id sad --label "Sedih" --type emote --moods sedih,ngantuk
G angry --id angry --label "Marah" --type emote --moods marah
G shy --id shy --label "Malu" --type emote --moods malu,manja
G surprised --id surprised --label "Kaget" --type emote --moods kaget
G drag-v3 --id drag --label "Diangkat" --type drag --start 1.0 --boomerang --char-height 594
G fall --id fall --label "Jatuh" --type fall --start 1.2 --boomerang --char-height 594
G land --id land --label "Mendarat" --type land
G sleep --id sleep --label "Tidur" --type sleep --start 2.0 --boomerang --char-height 594
