//------------------------------------------------------------------------------
// IVAN PALADIN JUNIOR - 8/DEZ/2026
//------------------------------------------------------------------------------
// * GAPH - Hardware Design Support Group
// * PUCRS - Pontifical Catholic University of Rio Grande do Sul
//------------------------------------------------------------------------------
// CONSUMER: receives packets of any size (the size comes in flit 1), forever.
// Packet: flit 0 = header, flit 1 = size n, flits 2..n+1 = data
//------------------------------------------------------------------------------
 
#include <stdio.h>
#include <stdint.h>
#include <string.h>
 
#include "prod_cons_std.h"
 
static volatile uint32_t * const spm_rx = (volatile uint32_t*)SPM_RX_BASE;
 
// RX: returns the number of data flits (n)
static int msg_receive(uint32_t *data, uint32_t *head)
{
    /* POLLING DMNI (blocking): wait for a header */
    while (!(DMNI_IRQ_PENDING & DMNI_RECV_AVAILABLE));
 
    *head = DMNI_HEAD;
 
    /* CONFIG DMNI -> aponta para SCPAD, with the size of the whole scratchpad:
       the DMNI stops by itself at the EOP of the packet */
    DMNI_HERMES_ADDRESS = SPM_RX_BASE;
    DMNI_HERMES_SIZE    = SPM_SIZE / 4;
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
    static uint32_t dado[SPM_SIZE / 4];
 
    puts("Inicio da aplicacao cons");
    printf("msg: RX waiting for messages\n");
 
    for (int m = 0; ; m++) {
        uint32_t head;
        int n = msg_receive(dado, &head);
 
        int errors = 0;
        for (int i = 0; i < n; i++) {
            if (dado[i] != 0xCAFE0000 + i + 1) {
                printf("msg: RX %d: flit %d = 0x%08x (expected 0x%08x)\n", m, i + 2,
                       (unsigned)dado[i], (unsigned)(0xCAFE0000 + i + 1));
                errors++;
            }
        }
        if (errors == 0)
            printf("msg: RX %d: header 0x%08x, %d data flits OK (0x%08x .. 0x%08x)\n",
                   m, (unsigned)head, n, (unsigned)dado[0], (unsigned)dado[n - 1]);
    }
 
//    puts("Fim da aplicacao cons");
//    return 0;
}
 