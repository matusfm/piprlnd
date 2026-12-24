# Piprlnd: fastfetch raz pri kazdom novom interaktivnom terminali.
# PIPRLND_NO_FASTFETCH=1 ho vypne, napriklad pre skripty s terminalom.
case "$-" in
  *i*)
    if [ -t 0 ] && [ -t 1 ] \
      && [ "${PIPRLND_FASTFETCH_SHELL:-}" != "$$" ] \
      && [ -z "${PIPRLND_NO_FASTFETCH:-}" ] \
      && command -v fastfetch >/dev/null 2>&1; then
      export PIPRLND_FASTFETCH_SHELL="$$"
      fastfetch
    fi
    ;;
esac
