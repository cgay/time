#include <time.h>

int c_get_clock_realtime() {
  return CLOCK_REALTIME;
}

int c_get_clock_monotonic_raw() {
#if defined(CLOCK_MONOTONIC_RAW) && !defined(__APPLE__)
  return CLOCK_MONOTONIC_RAW;
#else
  // macOS has a CLOCK_MONOTONIC_RAW but it doesn't count time while the system is
  // asleep, and FreeBSD has none, so use CLOCK_MONOTONIC on those.
  return CLOCK_MONOTONIC;
#endif
}

struct tm* c_gmtime_r(const time_t* time, struct tm* parts) {
  return gmtime_r(time, parts);
}
