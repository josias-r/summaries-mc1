= Verification of Embedded Systems
#rect()[
  *Verification*:
  - establish truth of the correspondence between a software and its specification
  *Validation*:
  - establish fitness or worth of a software for its operational mission (user needs)
]
#rect()[
  TODO: unit testing idk
]
#rect()[
  - TODO: "controllability and observability"
  - TODO: design for test
  - TODO: "stimuli" word used often
  - TODO: Target only tests
  - TODO: Host-controlled target tests via UART and DIOs
  - TODO: Host only tests

  \
  - TODO: Stress long-term tests
]
#rect()[
  TODO: conclusion of
  Finding bugs

  #strong[Purpose of Testing]
  #v(1em)

  Testing individual assumptions on behavior

  #strong[Unit Tests]
  #v(1em)

  How does your system behave under load?

  #strong[Stress / Long-term Tests]
  #v(1em)

  Ensure that your new features do not break existing tests

  #strong[Regression Testing]
  #v(1em)

  Where do I run my tests?

  #strong[Test Platforms]
  #v(1em)

  Testing target code on a host

  #strong[Host-only Tests]
  #v(1em)

  Host controls and observes execution on target

  #strong[Semi-hosted Tests]
]
