//------------------------------------------------------------------------------
// IVAN PALADIN JUNIOR - 15/DEZ/2026
//------------------------------------------------------------------------------
// * GAPH - Hardware Design Support Group
// * PUCRS - Pontifical Catholic University of Rio Grande do Sul
//------------------------------------------------------------------------------
// PIPELINE: SOURCE (0,0) -> MIDDLE (0,2) -> SINK (2,2)
// SINK: receives from MIDDLE and checks the data, forever.
// Packet: flit 0 = header, flit 1 = size n, flits 2..n+1 = data
//------------------------------------------------------------------------------

#include <stdio.h>
#include <stdint.h>
#include <string.h>

#include "pipe_std.h"

static volatile uint32_t * const spm_rx = (volatile uint32_t*)SPM_RX_BASE;

// RX: returns the number of data flits (n)
static int msg_receive(uint32_t *data, uint32_t *head)
{
    /* POLLING DMNI (blocking): wait for a header */
    while (!(DMNI_IRQ_PENDING & DMNI_RECV_AVAILABLE));

    *head = DMNI_HEAD;

    /* CONFIG DMNI -> aponta para SCPAD (RX half), with the size of the whole
       half: the DMNI stops by itself at the EOP of the packet */
    DMNI_HERMES_ADDRESS = SPM_RX_BASE;
    DMNI_HERMES_SIZE    = SPM_SIZE / 2 / 4;
    DMNI_STATUS         = DMNI_RECV_START;

    /* DUMMY READ: the DMNI clears DMNI_RECD_CNT one cycle after RECV_START, so
       the first read can still return the previous packet's count.
       Every read after this one is correct. */
    (void)DMNI_RECD_CNT;

    /* wait for header + size (flit 1) to be written into the scratchpad */
    while (DMNI_RECD_CNT < MSG_HEADER_FLITS * sizeof(uint32_t));

    uint32_t n = spm_rx[1];

    /* AGUARDO FINALIZAR: the whole packet written into the scratchpad */
    while (DMNI_RECD_CNT < (MSG_HEADER_FLITS + n) * sizeof(uint32_t));

    /* MEM_COPY PRA $D */
    memcpy(data, (const void*)&spm_rx[MSG_HEADER_FLITS], n * sizeof(uint32_t));

    return (int)n;
}

int main()
{
    static uint32_t dado[SPM_SIZE / 2 / 4];

    puts("Inicio da aplicacao pipe_end");

    for (int m = 0; ; m++) {
        uint32_t head;
        int n = msg_receive(dado, &head);

        int errors = 0;
        for (int i = 0; i < n; i++) {
            uint32_t expected = 0xCAFE0000 + i + 2;     // SOURCE: i + 1, MIDDLE: + 1
            if (dado[i] != expected) {
                printf("pipe: END RX %d: flit %d = 0x%08x (expected 0x%08x)\n", m, i + 2,
                       (unsigned)dado[i], (unsigned)expected);
                errors++;
            }
        }
        if (errors == 0)
            printf("pipe: END RX %d: header 0x%08x, %d data flits OK (0x%08x .. 0x%08x)\n",
                   m, (unsigned)head, n, (unsigned)dado[0], (unsigned)dado[n - 1]);
    }

//    puts("Fim da aplicacao pipe_end");
//    return 0;
}
