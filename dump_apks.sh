unset LD_PRELOAD
export PATH=/system/bin:/system/xbin:/product/bin:/apex/com.android.runtime/bin
cd /
O=/sdcard/oneui_dump/apks
mkdir -p $O

for p in com.android.systemui com.sec.android.app.launcher com.samsung.android.app.homestar; do
  echo "== $p"
  paths=$(/system/bin/pm path $p 2>&1 | grep '^package:' | sed 's/^package://')
  if [ -z "$paths" ]; then
    paths=$(cmd package path $p 2>&1 | grep '^package:' | sed 's/^package://')
  fi
  if [ -z "$paths" ]; then
    echo "pm failed for $p, raw output:"; /system/bin/pm path $p 2>&1 | head -3
    continue
  fi
  for f in $paths; do
    d=$(dirname "$f")
    case "$d" in /data/app/*|/system/*|/system_ext/*|/product/*|/vendor/*|/odm/*) ;; *) echo "skip odd path $d"; continue;; esac
    echo "copying $d"
    mkdir -p $O/$p
    cp -a "$d"/. $O/$p/
  done
done
chmod -R a+rX $O
echo; ls -R $O | head -40; du -sh $O
