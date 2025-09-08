# CS3500 - Lab 3: Memory Management
ee22b142, Savar Verma

## 1 Page table tree printing
### Goal
Print all the page table entries of the current process.  

### Key Logic
The recursive approach mimics how xv6's freewalk() function operates, checking if a PTE points to another page table level (when R/W/X bits are not set) and recursively processing it.  

### Files Modified
- kernel/defs.h  
prototype `void vmprint(pagetable_t);`
- kernel/exec.c  
in exec(), printing the pagetable using our implemented `vmprint()`
- kernel/vm.c  
implementing `void vmprint(pagetable_t pagetable)`

## 2 Optimizing getpid() with USYSCALL
### Goal
Make a page, read only by user, that stores the pid of the current process. This can be an alterate way to fetch the pid of the process.  
Compared to the original way, that is using a syscall, this should be faster and efficient because essentially we are just reading a value from a memory location accessible by user, contrary to getpid() where we would have to make a kernel trap every time.  
NOTE: the usyscall page isn't actually common, it just appears to be common in virtual memory (right below trapframe), but physically every process has their own usyscall frame.  

### File Modifications
- kernel/memlayout.h  
    - USYSCALL addr definition
    - `struct usyscall` containing the pid
- kernel/proc.h  
added pointer to the USYSCALL page in `struct proc`
- kernel/proc.c  
managing the lifecycle of the page  
    - allocproc()  
    give physical memory to our page (using kalloc())
    - proc_pagetable()  
    map the page using `mappages()`
    - freeproc()  
    free the physical memory (using kfree())
    - proc_freepagetable()  
    unmap the page (virtual mem) using `uvmunmap()`
- user/test_q2.c  
To test this problem

## 3 Implementing pgaccess()
### Goal
Print out the accessed page table entries in a page table of a process.  
The way we do this is  
1 Implement a syscall that does the same for us.  
2 Call it form the user side.  

### Files Modified
- kernel/riscv.h  
`PTE_A (1L << 6)`
- kernel/sysproc.c  
implemented `sys_pgaccess()`
- kernel/syscall.c  
    - extern line
    - syscall array
- kernel/syscall.h  
`#define sys_pgaccess 35`
- user/user.h  
prototype for user side `pgaccess()`
- user/usys.pl  
entry for stubs generation

## Reference
`freewalk()` implementation for `vmprint()`  
implementation of trapframe for usyscall page  
how syscalls are managed in xv6 from previous labs for the third problem   
some deepseek  
