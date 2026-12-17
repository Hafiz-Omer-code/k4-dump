unset LD_PRELOAD
export PATH=/system/bin:/system/xbin:/product/bin
cd /
O=/sdcard/oneui_dump/apks
mkdir -p $O
LIST=$O/_found.txt
: > $LIST

# system partitions (priv-app/app folders)
for base in /system/priv-app /system/app /system_ext/priv-app /system_ext/app /product/priv-app /product/app /vendor/priv-app /vendor/app; do
  [ -d $base ] || continue
  for d in $(find $base -maxdepth 1 -type d \( -iname 'SystemUI*' -o -iname 'TouchWizHome*' -o -iname '*SamsungHome*' -o -iname '*OneUIHome*' -o -iname '*Launcher*' -o -iname '*HomeStar*' -o -iname '*HomeUp*' \) 2>/dev/null); do
    echo "$d" >> $LIST
  done
done

# updated copies installed to /data/app (Galaxy Store / Good Lock updates)
for d in $(find /data/app -maxdepth 3 -type d \( -name 'com.android.systemui-*' -o -name 'com.sec.android.app.launcher-*' -o -name 'com.samsung.android.app.homestar-*' \) 2>/dev/null); do
  echo "$d" >> $LIST
done

sort -u $LIST -o $LIST
cat $LIST
echo ---
while read d; do
  n=$(echo "$d" | tr '/' '_')
  echo "copying $d"
  mkdir -p "$O/$n"
  cp -a "$d"/. "$O/$n"/
done < $LIST

chmod -R a+rX $O
echo; du -sh $O/*
