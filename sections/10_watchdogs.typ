= Watchdogs
#rect()[
  When everything breaks, program is stuck (i.e. deadlock, branch out of code area, infinite loop, power glitches) watchdogs are a hardware feature that can be used to reset the system.
]
== Independent Watchdog
#rect()[
  The independent watchdog is a hardware timer that runs independently of the main system clock. It can be used to reset the system if the software fails to reset the watchdog timer within a specified time period.
  - Allows detection of sys clock failure
]
#rect(inset: 1pt)[
  #image("/assets/image-22.png")
]
#rect()[
  - TODO: timeout periods
  - TODO: Reset timing due to timeout/refresh / general interrupt timing
]
== Window Watchdog
#rect()[
  The window watchdog runs on PCLK (APB1 - peripheral clock derived from the main system clock) clock
  - detection of software failure (external interference, unforeseen logical conditions)
  - Disabled in stop and standby modes
]
#rect()[
  - TODO: timing diagram
  - TODO: Timeout formula (t wwdg = tpclx x ...)
]
== When the Watchdog Bites
#rect()[
  - TODO: RSTF flags
  - TODO: reset output line
  - TODO: which source triggered reset?
  - TODO: watchdog status bit
]
#rect()[
  - TODO: when to kick the dog (sanity checks)
  - TODO: multiple checkpoints and markers and clear markers
  - TODO: reloading a watchdog
]
#rect()[
  - TODO: choosing timeout values
  - TODO: wd and power down modes
  - TODO: extenral watchdogs
]
