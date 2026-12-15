//------------------------------------------------------------------------------
// IVAN PALADIN JUNIOR - 8/DEZ/2026
//------------------------------------------------------------------------------
// * GAPH - Hardware Design Support Group
// * PUCRS - Pontifical Catholic University of Rio Grande do Sul
//------------------------------------------------------------------------------
// PRODUCER: sends one packet per entry of msg_sizes[], each with its own size,
// then an "end" packet (size 0).
// Packet: flit 0 = header, flit 1 = size n, flits 2..n+1 = data
//------------------------------------------------------------------------------

#include <stdio.h>
#include <stdint.h>
#include <string.h>

#include "prod_cons_std.h"

static volatile uint32_t * const spm_tx = (volatile uint32_t*)SPM_TX_BASE;

//////////////////////////////////////////////////////////////////////////////
// SIZES OF THE PACKETS TO SEND (NUMBER OF DATA FLITS)
//////////////////////////////////////////////////////////////////////////////
static const int msg_sizes[] = {10, 40, 100};

// TX
static void msg_send(uint32_t target, const uint32_t *data, int n_data)
{
    /* AGUARDO O ENVIO ANTERIOR TERMINAR: the scratchpad buffer is reused */
    while (DMNI_STATUS & DMNI_SEND_ACTIVE);

    /* MEM_COPY PRA SCPAD */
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
    static uint32_t dado[SPM_SIZE / 4];

    puts("Inicio da aplicacao prod");

    for (int i = 0; i < (int)(sizeof(dado) / sizeof(dado[0])); i++)
        dado[i] = 0xCAFE0000 + i + 1;

    for (int m = 0; m < (int)(sizeof(msg_sizes) / sizeof(msg_sizes[0])); m++) {
        printf("msg: TX %d: %d data flits to PE (%d,%d)\n", m, msg_sizes[m],
                (int)(CONS_COORDENATES >> 8), (int)(CONS_COORDENATES & 0xFF));
        msg_send(CONS_COORDENATES, dado, msg_sizes[m]);
        }

    while (DMNI_STATUS & DMNI_SEND_ACTIVE);
    printf("msg: TX done (%d packets)\n", (int)(sizeof(msg_sizes) / sizeof(msg_sizes[0])));

    puts("Fim da aplicacao prod");
    return 0;
}
