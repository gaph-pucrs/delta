//------------------------------------------------------------------------------
// IVAN PALADIN JUNIOR - 15/DEZ/2026
//------------------------------------------------------------------------------
// * GAPH - Hardware Design Support Group
// * PUCRS - Pontifical Catholic University of Rio Grande do Sul
//------------------------------------------------------------------------------
// PIPELINE: SOURCE (0,0) -> MIDDLE (0,2) -> SINK (2,2)
// SOURCE: sends one packet per entry of pipe_sizes[] to MIDDLE.
// Packet: flit 0 = header, flit 1 = size n, flits 2..n+1 = data
//------------------------------------------------------------------------------

#include <stdio.h>
#include <stdint.h>
#include <string.h>

#include "pipe_std.h"

static volatile uint32_t * const spm_tx = (volatile uint32_t*)SPM_TX_BASE;

//////////////////////////////////////////////////////////////////////////////
// SIZES OF THE PACKETS TO SEND (NUMBER OF DATA FLITS)
// each packet must fit in half of the scratchpad: n <= SPM_SIZE/8 - 2
//////////////////////////////////////////////////////////////////////////////
static const int pipe_sizes[] = {10, 40, 100};
#define N_MSGS  ((int)(sizeof(pipe_sizes) / sizeof(pipe_sizes[0])))

// TX
static void msg_send(uint32_t target, const uint32_t *data, int n_data)
{
    /* AGUARDO O ENVIO ANTERIOR TERMINAR: the TX buffer is reused */
    while (DMNI_STATUS & DMNI_SEND_ACTIVE);

    /* MEM_COPY PRA SCPAD (TX half) */
    spm_tx[0] = target;                     // flit 0: header
    spm_tx[1] = (uint32_t)n_data;           // flit 1: size
    memcpy((void*)&spm_tx[2], data, n_data * sizeof(uint32_t));

    /* -> DMNI -> TX */
    DMNI_HERMES_ADDRESS = SPM_TX_BASE;
    DMNI_HERMES_SIZE    = MSG_HEADER_FLITS + n_data;
    DMNI_HERMES_SIZE_2  = 0;
    DMNI_STATUS         = DMNI_SEND_START;
}

int main()
{
    static uint32_t dado[SPM_SIZE / 2 / 4];

    puts("Inicio da aplicacao pipe_source");

    for (int i = 0; i < (int)(sizeof(dado) / sizeof(dado[0])); i++)
        dado[i] = 0xCAFE0000 + i + 1;

    for (int m = 0; m < N_MSGS; m++) {
        printf("pipe: SOURCE TX %d: %d data flits to (%d,%d)\n", m, pipe_sizes[m],
               (int)(PIPE_MIDDLE >> 8), (int)(PIPE_MIDDLE & 0xFF));
        msg_send(PIPE_MIDDLE, dado, pipe_sizes[m]);
    }


    /* AGUARDO PRA FINALIZAR (the last send) */
    while (DMNI_STATUS & DMNI_SEND_ACTIVE);
    printf("pipe: SOURCE TX done (%d packets)\n", N_MSGS);

    puts("Fim da aplicacao pipe_source");
    return 0;
}
