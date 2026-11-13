= RTOS - Real-Time Operating System (i.e. Zephyr)
#rect()[
  #highlight[TODO: just yotted down slides for now, filter for relevancy]
]
== Typical functions
#rect()[
  - Scheduling and dispatching tasks
    - Managing the execution of "parallel" tasks
  - Abstract the hardware and control the access to resources
    - Processor, memory, peripherals, interfaces, ...
    - E.g., a timer or a calendar clock for time references and defined delays
  - Inter-task communication
    - Message-system and exchange of events and data between tasks
  - Task synchronization
    - Signaling/events and mutual exclusion (mutexes, semaphores, ...)
]
== Process vs Thread
#rect()[
  - *Process:* A unit of work, a running program (covered in MC2)
  - *Thread:* An independent flow of control that can be scheduled individually. Each thread has its own context (register set) and stack _but shares the data section with other threads_
]
#rect()[
  + Scheduler 1)
    - Organizes the queue(s) of threads
    - Selects the next eligible thread according to the
  scheduling policy.
  - Various policies, none is “perfect”
  + Dispatcher
    - Takes the thread at the head of the queue
  and “puts it on” the processor
  + Threads get their share of execution time until 2)
    - They block on (wait for) some I/O
    - Sleep deliberately / wait on some event
    - A higher-priority thread wants to run
    - They used up their maximum time quota
  + Then they may have to wait until it’s their turn again
]
== Cooperative vs Preemptible Threads
#rect()[
  #image("/assets/image-13.png")
]
== Context Switch
#rect()[
  #image("/assets/image-14.png")
  Take register -> store in stack (usually) -> load new PC -> run ISR -> recover register values -> continue were left off
]
= Threads and Scheduling in Zephyr
#rect(inset: 1pt)[
  #image("/assets/image-15.png")
]
#rect(inset: 1pt)[
  #image("/assets/image-16.png")
]
== Spawning Threads
#rect()[
  + *Declare Thread at compile time*
    + Use the `K_THREAD_DEFINE()` macro to declare a thread at compile time. This macro takes the following parameters:
      - Thread name
      - Stack size
      - Thread entry function
      - Thread entry function parameters (up to 3)
      - Thread priority (lower number = higher priority)
      - Thread options (optional)
      - Delay in _ms_
  + *Create Thread at runtime*
    + Use the `k_thread_create()` function to create a thread at runtime. This function takes the following parameters:
      - Pointer to a `k_thread` structure that will hold the thread's state
      - Pointer to thread's stack: `K_THREAD_STACK_DEFINE(stack_area, size)`
      - Stack size `K_THREAD_STACK_SIZEOF(stack_area)`
      - Thread entry function
      - Thread entry function parameters (up to 3)
      - Thread priority (lower number = higher priority)
      - Thread options (optional)
      - `K_NO_WAIT` or `K_MSEC(ms)` to specify when the thread should start
]
#rect()[
  + TODO: Scheduling concepts slides
]
== Round Robin Scheduling
#rect()[
  + TODO: RR scheduling and examples and time slicing
  + TODO: tickless (zephyr) mentioined? what does it mean
  + TODO: RR preemtion examples with slicing
]
= Inter-thread Communication
== Events
#rect()[
  - 32-bit value that trackes which events have been delivered to it
  - A thread (or ISR) can SET (delivery) a bit and another can WAIT (waiting) for a bit to be set
  - Wait can set mask, timeout, and whether to reset the bits when returning
  \
  - The kernel does allow an ISR to query an event object. However, the ISR must not attempt to wait for the events; I.e. use with `K_NO_WAIT.`
]
#rect(inset: 1pt)[
  #image("/assets/image-17.png")
]
== Synchronization of threads with events
#rect()[
  - Thread 1 sets event to a value
  - Thread 2 waits for event to be set before doing work
  - Thread 2 clears event when done (reset flag = clear BEFORE wait, not the same as clearing AFTER wait!)
]
== Message Queues
#rect()[
  ```C
  typedef struct { // define and initialize an empty message queue
      uint32_t field1;
      uint32_t field2;
      uint32_t field3;
  } data_item_t;

  // can hold 10 messages of type data_item_t:
  char my_msgq_buffer[10 * sizeof(data_item_t)];
  struct k_msgq my_msgq; // define the message queue object

  k_msgq_init(&my_msgq, my_msgq_buffer, sizeof(data_item_t), 10); //init
  ```
]
#rect(inset: 1pt)[
  #image("/assets/image-18.png")
]
== Mutexes - Mutual Exclusion
#rect(inset: 1pt)[
  #image("/assets/image-19.png")
]
#rect(inset: 1pt)[
  #image("/assets/image-20.png")
]
#rect()[
  Scenario

  - Low-priority L owns a mutex.
  - High-priority H needs it and blocks.
  - Medium-priority M can delay L, indirectly delaying H.
  - Zephyr's mutex priority inheritance temporarily raises L's priority so it can release the resource.
]
== Timers
#rect()[
  - Measures the passage of time using the kernel's system clock
  - When specified limit reached, updates its status, and, if configured, invokes cb
]
#rect(inset: 1pt)[
  #image("/assets/image-21.png")
]
#rect()[
  + TODO: timers additional fns
]
= Thread Management Revisited
#rect()[
  - TODO: Pendable Supervisor Service? PendSV\
  - TODO: With PendSV ISR can execute before thread is executed. Why? Idk the exact problem
  - Not allowed to block in ISR
]
