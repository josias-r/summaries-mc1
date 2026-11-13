= Partitioning Reactive Systems
== Cooperating FSMs
#rect()[
  - FSM can output a message via port
  - The second FSM handles it that input message as an event
  - For example: Button released/down could be couppled to an FSM that handles lamp on_off
]
== Implementing Queues: FIFO Ring Buffer
#rect()[
  - Circular buffer with head and tail pointers
  - *Head* points to the next element to be read
  - *Tail* points to the next element to be written

  ```c
  #define QUEUE_SIZE 20
  typedef struct {
      uint32_t head; // idx of next element to read
      uint32_t tail; // idx of next element to write
      uint32_t queue_data[QUEUE_SIZE]; // content of the queue
  } queue_t;
  ```

  *Conditions:*
  - Queue is empty when head == tail
  - Queue is full when (tail + 1) % QUEUE_SIZE == head
    - _one slot remains empty to distinguish full vs empty_
]
#rect()[
  - Concurrent access needs to be handled - we use Zephyr `l_msgq_get` and `k_msgq_put` to manage access to the queue.
  - Reserving 0 in a custom API will differ from Zephyr's `k_msgq_put` (`0 = success`)
]
#rect()[
  TODO: impplementation details? zephyr references? not sure what to cover
]
