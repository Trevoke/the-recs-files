#!/usr/bin/env bash

exec "$@" &
pid1=$!

exec >/dev/null 2>&1

exec 0<&0 $(
  while read; do :; done
  kill -KILL $pid1
) &
pid2=$!

wait $pid1
ret=$?
kill -KILL $pid2
exit $ret
