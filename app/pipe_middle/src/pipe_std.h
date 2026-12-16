//------------------------------------------------------------------------------
// IVAN PALADIN JUNIOR - 8/DEZ/2026
//------------------------------------------------------------------------------
// * GAPH - Hardware Design Support Group
// * PUCRS - Pontifical Catholic University of Rio Grande do Sul
//------------------------------------------------------------------------------


//////////////////////////////////////////////////////////////////////////////
// PIPELINE CONFIGURATION DEFINES
//////////////////////////////////////////////////////////////////////////////
// PIPELINE: SOURCE -> MIDDLE -> SINK (one app per stage)
//   pipe_source : generates the packets (0xCAFE0000 + i + 1)
//   pipe_middle : receives, adds 1 to each data flit, sends to SINK
//   PIPE_END   : receives and checks (0xCAFE0000 + i + 2)
// THIS FILE MUST BE THE SAME IN THE THREE APPS
//
// PACKET FORMAT:
//   flit 0      : header (target XXYY)
//   flit 1      : size n (number of data flits)
//   flit 2..n+1 : data
// A PACKET WITH n = 0 MEANS "END": EACH STAGE FORWARDS IT AND STOPS
// (currently commented out in the three apps, like prod/cons)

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
// THE SCRATCHPAD IS SPLIT IN TWO HALVES: TX AND RX
// (the MIDDLE stage receives the next packet while the previous one is still
//  being sent, so they can not share the same buffer)

// SCRATCHPAD SIZE IN BYTES (SPM_ADDR_BITS = 11 -> 2 KB)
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

// EACH PACKET (HEADER + SIZE + DATA) MUST FIT IN ONE HALF:
// n <= SPM_SIZE/8 - 2 (254 with 2 KB, 126 with 1 KB). NOT CHECKED IN THE CODE.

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




