CAPTURAS=1 flutter test test/zz_orden_foto_test.dart 2>&1 | tail -20
mkdir /tmp/c
cp build/capturas/orden/*.png /tmp/c/ || exit 0
cd /tmp/c && git init -q && git checkout -q -b diag-capturas && git add . && git -c user.name=ci -c user.email=ci@x commit -qm capturas
git push -qf "https://x-access-token:$TOKEN@github.com/JuanMrtin/mma_manager" diag-capturas
