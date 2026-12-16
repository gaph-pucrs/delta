//------------------------------------------------------------------------------
// IVAN PALADIN JUNIOR - 15/DEZ/2026
//------------------------------------------------------------------------------
// * GAPH - Hardware Design Support Group
// * PUCRS - Pontifical Catholic University of Rio Grande do Sul
//------------------------------------------------------------------------------

#include <stdio.h>
#include <stdint.h>
#include <string.h>

#include "pipe_std.h"

static volatile uint32_t * const spm_tx = (volatile uint32_t*)SPM_TX_BASE;
static volatile uint32_t * const spm_rx = (volatile uint32_t*)SPM_RX_BASE;

// TX
static void msg_send(uint32_t target, const uint32_t *data, int n_data)
{
    /* AGUARDO O ENVIO ANTERIOR TERMINAR*/
    while (DMNI_STATUS & DMNI_SEND_ACTIVE);

    /* MEM_COPY PRA SCPAD */
    spm_tx[0] = target;                     // flit 0: header
    spm_tx[1] = (uint32_t)n_data;           // flit 1: size
    memcpy((void*)&spm_tx[2], data, n_data * sizeof(uint32_t));

    DMNI_HERMES_ADDRESS = SPM_TX_BASE;
    DMNI_HERMES_SIZE    = MSG_HEADER_FLITS + n_data;
    DMNI_HERMES_SIZE_2  = 0;
    DMNI_STATUS         = DMNI_SEND_START;
}

// RX
static int msg_receive(uint32_t *data, uint32_t *head)
{
    while (!(DMNI_IRQ_PENDING & DMNI_RECV_AVAILABLE));

    *head = DMNI_HEAD;

    DMNI_HERMES_ADDRESS = SPM_RX_BASE;
    DMNI_HERMES_SIZE    = SPM_SIZE / 2 / 4;
    DMNI_STATUS         = DMNI_RECV_START;

    (void)DMNI_RECD_CNT;

    while (DMNI_RECD_CNT < MSG_HEADER_FLITS * sizeof(uint32_t));

    uint32_t n = spm_rx[1];

    while (DMNI_RECD_CNT < (MSG_HEADER_FLITS + n) * sizeof(uint32_t));

    memcpy(data, (const void*)&spm_rx[MSG_HEADER_FLITS], n * sizeof(uint32_t));

    return (int)n;
}

int main()
{
    static uint32_t dado[SPM_SIZE / 2 / 4];

    puts("Inicio da aplicacao pipe_middle");

    for (int m = 0; ; m++) {
        uint32_t head;
        int n = msg_receive(dado, &head);

        for (int i = 0; i < n; i++)
            dado[i] = dado[i] + 1;

        printf("pipe: MIDDLE %d: received %d data flits, +1, sending to (%d,%d)\n", m, n,
               (int)(PIPE_END >> 8), (int)(PIPE_END & 0xFF));
        msg_send(PIPE_END, dado, n);
    }

    while (DMNI_STATUS & DMNI_SEND_ACTIVE);

    puts("Fim da aplicacao pipe_middle");
    return 0;
}
