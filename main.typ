#set page(margin: 3mm, flipped: true)
#set text(size: 5.5pt, font: "Arial")
#set rect(width: 100%)
#set par(leading: 0.25em, spacing: 0.275em)

#show rect: it => {
  block(it, below: 0em)
}

#set rect(stroke: 0.5pt)

#set table(stroke: 0.5pt)

#show heading.where(level: 1): it => {
  set text(fill: white, weight: "bold", size: 5pt)
  set align(center)
  set block(above: 0em, below: 0em)
  rect(
    fill: black,
    stroke: 0.5pt + black,
    width: 100%,
    it.body,
    inset: 0.3em,
  )
}

#show heading.where(level: 2): it => {
  set text(fill: black, weight: "bold", size: 5pt)
  set align(center)
  set block(above: 0em, below: 0em)
  rect(
    fill: silver,
    stroke: 0.5pt + black,
    width: 100%,
    it.body,
    inset: 0.3em,
  )
}
#show heading.where(level: 3): it => {
  set text(fill: black, weight: "bold", style: "italic", size: 5pt)
  set align(center)
  set block(above: 0em, below: 0em)
  rect(
    fill: luma(245),
    stroke: 0.5pt + black,
    width: 100%,
    it.body,
    inset: 0.3em,
  )
}


#columns(4, gutter: 0pt)[
  #stack(
    include "sections/01_introduction.typ",
    include "sections/02_power_management.typ",
    include "sections/03_structuring_embedded_sw.typ",
    include "sections/04_digital_sensors.typ",
    include "sections/05_hw_timer_to_dispatcher.typ",
    include "sections/06_rtos.typ",
    include "sections/07_partitioning_reactive_systems.typ",
    include "sections/08_handling_data.typ",
    include "sections/09_verification.typ",
    include "sections/10_watchdogs.typ",
    include "sections/11_security.typ",
  )
]
