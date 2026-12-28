# N games against BARb easy with one fixed version: tools/yardstick.sh <kept folder> <snapshot> <N>. One at a time, each started only when his game is
# off and memory allows; a game cut short (his game began) is set aside and played again. Results: <folder>/vs-barb.jsonl
k=$1; s=$2; n=$3; cd /c/Users/apexe/WebstormProjects/bar-learned; bad=0
while powershell -NoProfile -Command "if (Get-CimInstance Win32_Process -Filter \"Name='python.exe'\" | Where-Object {\$_.CommandLine -match 'vs_barb.py.*keep-isidis35'}) {exit 0} else {exit 1}"; do sleep 20; done      # one already playing: its result first
while :; do
  c=$( [ -f $k/vs-barb.jsonl ] && grep -c '"ok": true' $k/vs-barb.jsonl || echo 0 ); [ "$c" -ge "$n" ] && break; [ "$bad" -ge 6 ] && { echo "six failures in a row"; exit 1; }
  while :; do m=$(python tools/machine.py); g=$(echo "$m" | sed -E 's/.*GB: [0-9.]+ ([0-9]+).*/\1/'); case "$m" in *"game: False"*) [ "$g" -ge 13 ] && break;; esac; sleep 60; done
  BARB_VERSION=barbtest python -u tools/vs_barb.py $k --games easy --snap $s --minutes 35 > $k/out.txt 2>&1
  [ -f $k/vs-barb.jsonl ] && { grep -v '"ok": true' $k/vs-barb.jsonl >> $k/vs-barb-cut.jsonl; grep '"ok": true' $k/vs-barb.jsonl > $k/ok.tmp; mv $k/ok.tmp $k/vs-barb.jsonl; }
  d=$( [ -f $k/vs-barb.jsonl ] && grep -c '"ok": true' $k/vs-barb.jsonl || echo 0 ); if [ "$d" -gt "$c" ]; then bad=0; tail -1 $k/vs-barb.jsonl; else bad=$((bad+1)); tail -3 $k/out.txt; sleep 60; fi
done; echo done
