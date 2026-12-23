/* C syntax showcase: fixed-size power-of-two ring buffer */
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#define RING_CAPACITY 256u
#define RING_MASK     (RING_CAPACITY - 1u)

typedef struct {
    uint32_t head;
    uint32_t tail;
    uint8_t  data[RING_CAPACITY];
} ring_buf_t;

static inline void ring_init(ring_buf_t *rb) {
    rb->head = 0u;
    rb->tail = 0u;
}

static inline size_t ring_len(const ring_buf_t *rb) {
    return (size_t)(rb->head - rb->tail);
}

bool ring_push(ring_buf_t *rb, uint8_t byte) {
    if (ring_len(rb) >= RING_CAPACITY) {
        return false;
    }
    rb->data[rb->head & RING_MASK] = byte;
    rb->head += 1u;
    return true;
}

bool ring_pop(ring_buf_t *rb, uint8_t *out) {
    if (rb->head == rb->tail) {
        return false;
    }
    *out = rb->data[rb->tail & RING_MASK];
    rb->tail += 1u;
    return true;
}
