#include <stdint.h>
#include <time.h>

int c_get_clock_realtime() {
  return CLOCK_REALTIME;
}

// Nanoseconds on CLOCK_MONOTONIC, which is unaffected by changes to the system clock.
// (CLOCK_MONOTONIC_RAW is not used: it isn't available on FreeBSD, and on macOS it
// doesn't count time while the system is asleep. This is also the clock that the sockets
// library uses.) Returning an int64_t avoids allocating a timespec on the Dylan side.
// Returns -1 if the clock can't be read, which doesn't happen on supported systems.
int64_t c_monotonic_nanoseconds() {
  struct timespec ts;
  if (clock_gettime(CLOCK_MONOTONIC, &ts) != 0) {
    return -1;
  }
  return (int64_t)ts.tv_sec * 1000000000LL + (int64_t)ts.tv_nsec;
}

struct tm* c_gmtime_r(const time_t* time, struct tm* parts) {
  return gmtime_r(time, parts);
}
