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

static volatile uint32_t * const spm_tx = (volatile uint32_t*)SPM_TX_BASE;

// TX
static void msg_send(uint32_t target, const uint32_t *data, int n_data)
{
    /* MEM_COPY PRA SCPAD */
    spm_tx[0] = target;
    memcpy((void*)&spm_tx[1], data, n_data * sizeof(uint32_t));

    DMNI_HERMES_ADDRESS = SPM_TX_BASE;
    DMNI_HERMES_SIZE    = 1 + n_data;       
    DMNI_HERMES_SIZE_2  = 0;
    DMNI_STATUS         = DMNI_SEND_START;  

   // while (!(DMNI_STATUS & DMNI_SEND_ACTIVE));
    while (  DMNI_STATUS & DMNI_SEND_ACTIVE );
}


int main()
{
    uint32_t me = DMNI_ADDRESS;
    uint32_t dado[N_DATA];

	puts("Inicio da aplicacao prod");

    if (me == PROD_COORDENATES) {
        for (int i = 0; i < N_DATA; i++)
            dado[i] = 0xCAFE0000 + i + 1;

        printf("msg: TX %d flits to PE (%d,%d)\n", N_FLITS,  (int)(CONS_COORDENATES >> 8), (int)(CONS_COORDENATES & 0xFF));
        msg_send(CONS_COORDENATES, dado, N_DATA);
        printf("msg: TX done\n");
    }
    else {
        printf("msg: PE %04x has no role, skipping\n", (unsigned)me);
    }

	puts("Fim da aplicacao prod");
	return 0;
}