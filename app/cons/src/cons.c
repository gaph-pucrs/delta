//------------------------------------------------------------------------------
// IVAN PALADIN JUNIOR - 8/DEZ/2026
//------------------------------------------------------------------------------
// * GAPH - Hardware Design Support Group
// * PUCRS - Pontifical Catholic University of Rio Grande do Sul
//------------------------------------------------------------------------------

#include <stdio.h>
#include <stdint.h>
#include <string.h>

#include "prod_cons_std.h"

static volatile uint32_t * const spm_rx = (volatile uint32_t*)SPM_RX_BASE;

// RX
static uint32_t msg_receive(uint32_t *data, int n_data)
{
    while (!(DMNI_IRQ_PENDING & DMNI_RECV_AVAILABLE));

    uint32_t head = DMNI_HEAD;

    DMNI_HERMES_ADDRESS = SPM_RX_BASE;
    DMNI_HERMES_SIZE    = 1 + n_data;
    DMNI_STATUS         = DMNI_RECV_START;

    while (DMNI_RECD_CNT < (1 + n_data) * sizeof(uint32_t));

    memcpy(data, (const void*)&spm_rx[1], n_data * sizeof(uint32_t));

    return head;
}

int main()
{
    uint32_t me = DMNI_ADDRESS;
    uint32_t dado[N_DATA];

    puts("Inicio da aplicacao cons");

 if (me == CONS_COORDENATES) {
        printf("msg: RX waiting for a message\n");
        uint32_t head = msg_receive(dado, N_DATA);
        printf("msg: RX header 0x%08x\n", (unsigned)head);

        int errors = 0;
        for (int i = 0; i < N_DATA; i++) {
            if (dado[i] != 0xCAFE0000 + i + 1) {
                printf("msg: RX flit %d = 0x%08x (expected 0x%08x)\n", i + 1, (unsigned)dado[i], (unsigned)(0xCAFE0000 + i + 1));
                errors++;
            }
        }
        if (errors == 0)
            printf("msg: RX %d data flits OK (0x%08x .. 0x%08x)\n", N_DATA, (unsigned)dado[0], (unsigned)dado[N_DATA - 1]);
    }
    puts("Fim da aplicacao cons");
    return 0;
}

