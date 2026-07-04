
#define _GNU_SOURCE
#include <link.h>
#include <stdio.h>
#include <elf.h>
#include <stdlib.h>
#include <job_system.h>
_Thread_local int x = 10;
fiber fib1 ;
fiber fib2 ;

void Job1(fiber* self , void* arg){
    (void)self;
    (void)arg;
    printf("Hello world from job1 \n");
}

void Job2(fiber* self , void* arg){
    (void)self;
    (void)arg;
    printf("Hello world from job2 \n");
}



static int callback(struct dl_phdr_info *info, size_t size, void *data) {
    (void)size;
    (void)data;

    for (int i = 0; i < info->dlpi_phnum; i++) {
        const ElfW(Phdr) *ph = &info->dlpi_phdr[i];

        if (ph->p_type == PT_TLS) {
            printf("object: %s\n", info->dlpi_name[0] ? info->dlpi_name : "main executable");
            printf("TLS mem size:  %lu bytes\n", (unsigned long)ph->p_memsz);
            printf("TLS file size: %lu bytes\n", (unsigned long)ph->p_filesz);
            printf("TLS align:     %lu bytes\n", (unsigned long)ph->p_align);
        }
    }

    return 0;
}
char msg[1024]= {0};

int main(void){
    
    int res = fiber_init(&fib1 , 4 * 1024 , Job1 , NULL);
    if (res != __FIBER_ERR_OK){
        
        sprintf(msg , "Error : %d\n" , res);
        FIBER_ASSERT( 0 , msg);
        exit(1);
    }

    res = fiber_init(&fib2, 4 * 1024 , Job2 , NULL);
    if (res != __FIBER_ERR_OK){
        printf("Error : %d" , res);
        exit(1);
    }
    
    
    res = fiber_switch(&fib1);
    if (res != __FIBER_ERR_OK){
        printf("Error : %d" , res);
        exit(1);
    }

    res = fiber_switch(&fib2);
    if (res != __FIBER_ERR_OK){
        printf("Error : %d" , res);
        exit(1);
    }

    

    printf("Now hello from main , we gone finish here\n");
    res = fiber_switch(NULL);
    if (res != __FIBER_ERR_OK){
        printf("Error : %d\n" , res);
        exit(1);
    }
    // hehe i switch back to my self
    printf("And switching back to my self is valid , oh yeah !!!\n");
    
    

    dl_iterate_phdr(callback, NULL);
    return 0;
}