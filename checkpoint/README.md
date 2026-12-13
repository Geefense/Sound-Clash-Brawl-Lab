# Champion Sound Clash — public checkpoint
Opening music removed pending permission. No deployment. From this folder in an isolated copy:
```
cat part0[0-6] > Champion-Current.zip
echo '6f61a31fda13e147d3e6bd2c089a14eb8bf9016eefb9bf7f7074fbd3e88ba9d1  Champion-Current.zip' | sha256sum -c -
unzip -q Champion-Current.zip -d staged
cd staged && sha256sum -c SHA256SUMS
```
Preserve existing production integration. Compare godot/archive/walks and registration.json with the arm review before promoting. Never overwrite the production project with this standalone lab.
