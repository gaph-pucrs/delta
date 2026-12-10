//------------------------------------------------------------------------------
// IVAN PALADIN JUNIOR - 8/DEZ/2026
//------------------------------------------------------------------------------
// * GAPH - Hardware Design Support Group
// * PUCRS - Pontifical Catholic University of Rio Grande do Sul
//------------------------------------------------------------------------------


//////////////////////////////////////////////////////////////////////////////
// PACKAGE CONFIGURATION DEFINES
//////////////////////////////////////////////////////////////////////////////

// NUMBER OF DATA THAT IS GOING TO BE SENT
#ifndef N_DATA
    #define N_DATA                      80
#endif 

#ifndef N_FLITS
    #define N_FLITS                     (1 + N_DATA)
#endif 

// COORDENATES OF THE PE WHICH WILL RUN PRODUCER TASK: XXYY
#ifndef PROD_COORDENATES
    #define PROD_COORDENATES              0x0000  
#endif

// COORDENATES OF THE PE WHICH WILL RUN CONSUMER TASK: XXYY
#ifndef CONS_COORDENATES
    #define CONS_COORDENATES              0x0202   
#endif


//////////////////////////////////////////////////////////////////////////////
// SCRATCHPAD MEMORY DEFINES
//////////////////////////////////////////////////////////////////////////////

#ifndef SPM_ADDRESS
    #define SPM_ADDRESS                 0x30000000
#endif

#ifndef SPM_TX_BASE
    #define SPM_TX_BASE                 (SPM_ADDRESS + 0x000)
#endif

#ifndef SPM_RX_BASE
    #define SPM_RX_BASE                 (SPM_ADDRESS + 0x000)
#endif

//////////////////////////////////////////////////////////////////////////////
// DMNI DEFINES
//////////////////////////////////////////////////////////////////////////////

#ifndef DMNI_MEMORY_ADDRESS
    #define DMNI_MEMORY_ADDRESS         0x50000000
#endif

#ifndef DMNI_STATUS
    #define DMNI_STATUS                 (*(volatile uint32_t*)(DMNI_MEMORY_ADDRESS + 0x00))
#endif

#ifndef DMNI_IRQ_PENDING
    #define DMNI_IRQ_PENDING            (*(volatile uint32_t*)(DMNI_MEMORY_ADDRESS + 0x08))
#endif

#ifndef DMNI_ADDRESS
    #define DMNI_ADDRESS                (*(volatile uint32_t*)(DMNI_MEMORY_ADDRESS + 0x10))
#endif

#ifndef DMNI_HEAD
    #define DMNI_HEAD                   (*(volatile uint32_t*)(DMNI_MEMORY_ADDRESS + 0x20))
#endif

#ifndef DMNI_RECD_CNT
    #define DMNI_RECD_CNT               (*(volatile uint32_t*)(DMNI_MEMORY_ADDRESS + 0x24))
#endif

#ifndef DMNI_HERMES_SIZE
    #define DMNI_HERMES_SIZE            (*(volatile uint32_t*)(DMNI_MEMORY_ADDRESS + 0x30))
#endif

#ifndef DMNI_HERMES_SIZE_2
    #define DMNI_HERMES_SIZE_2          (*(volatile uint32_t*)(DMNI_MEMORY_ADDRESS + 0x34))
#endif

#ifndef DMNI_HERMES_ADDRESS
    #define DMNI_HERMES_ADDRESS         (*(volatile uint32_t*)(DMNI_MEMORY_ADDRESS + 0x38))
#endif

#ifndef DMNI_RECV_AVAILABLE
    #define DMNI_RECV_AVAILABLE         (1 << 1)    
#endif

#ifndef DMNI_RECV_START
    #define DMNI_RECV_START             (1 << 1)    
#endif 

#ifndef DMNI_SEND_START
    #define DMNI_SEND_START             (1 << 0)
#endif 

#ifndef DMNI_SEND_ACTIVE
    #define DMNI_SEND_ACTIVE            (1 << 4)    
#endif 




