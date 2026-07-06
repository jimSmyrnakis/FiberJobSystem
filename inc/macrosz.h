#ifndef __FIBER_JOB_SYSTEM_MACROSZ_H__
#define __FIBER_JOB_SYSTEM_MACROSZ_H__

    #ifdef DEBUG
        
        #if defined(__i386__) || defined(__x86_64__)
            #define DEBUG_BREAK() __asm__ volatile("int3")

        #elif defined(__aarch64__)
            #define DEBUG_BREAK() __asm__ volatile("brk #0")

        #else
            #include <signal.h>
            #define DEBUG_BREAK() raise(SIGTRAP)
        #endif

    #else
        #define DEBUG_BREAK() ((void)0)
    #endif

    #define FIBER_ASSERT(cond , msg)  \
    if (!(cond)) {\
        printf("On %s:%d ==> Fatal Error : %s" , __FILE__ , __LINE__ , (msg));\
        DEBUG_BREAK();\
    }

#endif 