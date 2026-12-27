cd /home/claude/godot && ./g --headless --path proje --export-release Web 2>&1 | grep -E 'SCRIPT ERROR|Parse Error'
cp web/oyun.{js,wasm,pck} web/oyun.audio*.js site/
cp proje/arac/yukleme/{ok.js,ok_m.webp,ok_a.webp,ok_h.webp} site/
sed "s/@PCK/$(stat -c%s site/oyun.pck)/g;s/@WASM/$(stat -c%s site/oyun.wasm)/" proje/arac/index.html > site/index.html; ls -la site
