= Handling Data in Concurrent Systems
== Challenges
#rect()[
  - Threads can be preempted
  - ISR can interrupt threads
  - ISR is called async at any time - not params/return values
  How do we exchange data?
]
== Possible Solutions
=== Global variable
#rect()[
  #grid(
    columns: (1fr, 1fr),
    gutter: 0.5em,
    [
      main.c
      ```c
      extern volatile uint32_t count;

      int main(void)
      {
          // ...
          while (1) {
              LED_31_00 = count;
          }
      }
      ```
    ],
    [
      module interrupt
      ```c
      volatile uint32_t count = 0;

      void irq_handler(void)
      {
          count++;
      }
      ```
    ],
  )

  `volatile` necessary on optimization level `>0` because compiler may optimize out the read of `count` in the main loop, due to no visible writes to it in that context.
]
=== Registed private variable
#rect()[

  main.c
  ```c
  extern void init_irq(volatile uint32_t *c_ptr);

  int main(void)
  {
      volatile uint32_t irq_count = 0;
      init_irq(&irq_count);
      // ...
      while (1) {
          LED_31_00 = irq_count;
      }
  }
  ```

  \
  module interrupt
  ```c
  static volatile uint32_t *count_ptr;

  void init_irq(volatile uint32_t *c_ptr)
  {
      count_ptr = c_ptr;
  }

  void irq_handler(void)
  {
      (*count_ptr)++;
  }
  ```
  Variable is initialized and therefore allocated in the module interrupt, but the main.c module can still access it through a pointer.
]
=== Getter function
#rect()[
  #grid(
    columns: (1fr, 1fr),
    gutter: 0.5em,
    [
      main.c
      ```c
      extern uint32_t get_count(void);

      int main(void)
      {
          // ...
          while (1) {
              LED_31_00 = get_count();
          }
      }
      ```
    ],
    [
      module interrupt
      ```c
      static volatile uint32_t count = 0;

      uint32_t get_count(void)
      {
          return count;
      }

      void irq_handler(void)
      {
          count++;
      }
      ```
    ],
  )
  Getter function is used to access the private variable `count` in the module interrupt.

  Multi-word write are still not per se coherent.
]
=== Callback function
#rect()[
  main.c
  ```c
  // (# include interrupt.h)
  typedef void (*irq_handler_t)(void);
  extern void irq_register(irq_handler_t cb);

  static volatile uint32_t nr_of_irqs = 0;

  static void count_irqs(void)
  {
      nr_of_irqs++;
  }

  int main(void)
  {
      irq_register(count_irqs);
      enable_irq();
      while (1) {
          LED_31_00 = nr_of_irqs;
      }
  }
  ```
  \
  module interrupt
  ```c
  // (# include interrupt.h)
  // (# include interrupt.h) L1
  // (# include interrupt.h) L2

  static irq_handler_t handler = NULL;

  void irq_register(irq_handler_t cb)
  {
      handler = cb;
  }

  void irq_handler(void)
  {
      if (handler != NULL) {
          handler();
      }
  }
  ```
  Callback function is used to access the private variable `nr_of_irqs` in the main module. The callback function is registered in the main module and called in the interrupt module when the interrupt occurs. This allows the main module to handle the interrupt without exposing its internal state to the interrupt module.
]
=== ISR-safe Message Queue
#rect()[
  main.c
  ```c
  extern void init_irq(struct k_msgq *q_ptr);
  #define Q_CAPACITY 8

  int main(void)
  {
      struct k_msgq irq_queue;
      char queue_buffer[Q_CAPACITY * sizeof(uint32_t)];
      uint32_t m_data;

      k_msgq_init(&irq_queue, queue_buffer,
                  sizeof(uint32_t), Q_CAPACITY);
      init_irq(&irq_queue);

      while (1) {
          k_msgq_get(&irq_queue, &m_data, K_FOREVER);
          // ...
      }
  }
  ```
  \
  module interrupt
  ```c
  static struct k_msgq *i_q_ptr;

  void init_irq(struct k_msgq *q_ptr)
  {
      i_q_ptr = q_ptr;
  }

  void irq_handler(void)
  {
      uint32_t i_data = DIP_SWITCH_31_00;
      k_msgq_put(i_q_ptr, &i_data, K_NO_WAIT);
  }
  ```

  `main()` initializes a message queue registers its address with the interrupt module.
]
== Data consistency
=== Critical section reads
#rect()[
  main.c
  ```c
  volatile uint32_t count = 0;
  // ...
  while (1) {
    LED_31_00 = count;
    // ... critical section -> IRQ could happen here
    SEG7_HEX_3_00 = count;
  }
  ```
  main.c (possible solution)
  ```c
  volatile uint32_t count = 0;
  // ...
  while (1) {
    uint32_t count_copy = count;
    LED_31_00 = count_copy;
    // ... critical section -> IRQ could happen here
    SEG7_HEX_3_00 = count_copy; // still using old copy - not an issue
  }
  ```
]
=== Atomic multi-word data?
#rect()[
  #grid(
    columns: (1fr, 1fr),
    gutter: 0.5em,
    [
      main.c
      ```c
      volatile uint64_t count_64 = 0;

      int main(void)
      {
          uint64_t count_shadow_64;
          // ...

          while (1) {
              // read
              // NOT a single instruction
              count_shadow_64 = count_64;
              // ...
          }
      }
      ```


    ],
    [
      module interrupt
      ```c
      extern volatile uint64_t count_64;

      void irq_handler(void)
      {
          // write
          // NOT a single instruction
          count_64++;
      }
      ```
    ],
  )

]
=== Possible atomic solution: disable interrupts
#rect()[
  main.c
  ```c
  volatile uint64_t count_64 = 0;

  int main(void)
  {
      uint64_t count_shadow_64;
      // ...

      while (1) {
          // read
          // NOT a single instruction
          disable_irq();
          count_shadow_64 = count_64;
          enable_irq();
          // ...
      }
  }
  ```

  Problem? Nested disabling/enabling of interrupts would enable it to early.

  \
  Bare-metal solution: get `PRIMASK` before disabling and restore to it, instead of blindly enabling interrupts.
  \
  Zephyr solution: use `unsigned int key = irq_lock()` and `irq_unlock(key)` to restore to previous state.
]
=== Shared Memory
#rect()[
  - TODO: detecting shared objects (train eye)
]
