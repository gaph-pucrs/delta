//------------------------------------------------------------------------------
// IVAN PALADIN JUNIOR - 8/DEZ/2026
//------------------------------------------------------------------------------
// * GAPH - Hardware Design Support Group
// * PUCRS - Pontifical Catholic University of Rio Grande do Sul
//------------------------------------------------------------------------------


//////////////////////////////////////////////////////////////////////////////
// PIPELINE CONFIGURATION DEFINES
//////////////////////////////////////////////////////////////////////////////

// COORDENATES OF THE STAGES: XXYY
#ifndef PIPE_SOURCE
    #define PIPE_SOURCE                 0x0100
#endif

#ifndef PIPE_MIDDLE
    #define PIPE_MIDDLE                 0x0101
#endif

#ifndef PIPE_END
    #define PIPE_END                    0x0102
#endif

// HEADER + SIZE
#ifndef MSG_HEADER_FLITS
    #define MSG_HEADER_FLITS            2
#endif


//////////////////////////////////////////////////////////////////////////////
// SCRATCHPAD MEMORY DEFINES
//////////////////////////////////////////////////////////////////////////////

#ifndef SPM_SIZE
    #define SPM_SIZE                    1024
#endif

#ifndef SPM_ADDRESS
    #define SPM_ADDRESS                 0x30000000
#endif

#ifndef SPM_TX_BASE
    #define SPM_TX_BASE                 (SPM_ADDRESS + 0x000)
#endif

#ifndef SPM_RX_BASE
    #define SPM_RX_BASE                 (SPM_ADDRESS + (SPM_SIZE / 2))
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




