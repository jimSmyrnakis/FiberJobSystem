#ifndef __FIBER_JOB_SYSTEM_REGISTERS_H__
#define __FIBER_JOB_SYSTEM_REGISTERS_H__

    #include <stdint.h>
    #include <stddef.h>

    // x64 SysV store regs
    struct _x64_SysV_store_regs{
        uintptr_t rbx; // 24
        uintptr_t r12; // 32
        uintptr_t r13; // 40
        uintptr_t r14; // 48
        uintptr_t r15; // 56
    }__attribute__((packed));
    typedef struct _x64_SysV_store_regs _x64_SysV_store_regs;


    // x86 cdecl store regs
    struct _x86_Cdecl_store_regs{
        uintptr_t ebx; // 24
        uintptr_t esi; // 32
        uintptr_t edi; // 40
    }__attribute__((packed));
    typedef struct _x86_Cdecl_store_regs _x86_Cdecl_store_regs;

    union _fiber_registers{
        _x64_SysV_store_regs    _x64_regs;
        _x86_Cdecl_store_regs   _x86_regs;
    };
    typedef union _fiber_registers _fiber_registers;

#endif 