# CS3500 - Lab 2
ee22b142, Savar Verma  

I have added the xv6 Source code corresponding to this lab as a zip file.  

## Problem 1: System Call Tracing in xv6
What we are essentially doing here is, making a new system call that is `SYS_trace`, at the kernel level, that allows us to trace other syscalls. And we call it with a user program defined by user/trace.c.  

### Files Modified
- Makefile  
Added `$U/_trace` into `UPROGS`
- user/trace.c  
Creating the user program trace
- user/user.h  
`int trace(int);` prototype
- user/usys.pl  
Adding an entry so that it adds to the syscall stub in user/usys.S, which helps us transition from user mode to kernel mode
- kernel/syscall.h  
`#define SYS_trace 22`
- kernel/sysproc.c  
Implementing the `sys_trace()`
- kernel/proc.h  
add `trace_mask` to the proc structure
- kernel/syscall.c  
edited `syscall()`, if mask enabled for a process, print.  

### Internal working
1. user runs `trace` program -> calls `trace(mask)`, and execs the command we want to run  
(calling `trace(mask)` sets myproc\'s trace_mask, and exec basically transfers the same pid to the actual command)  
Note: even tho `trace(int)` is nowhere explicitly implemented, the user/usys.S, implements it for us, and runs the `sys_trace()` fn, which copies the stored mask in a0 to `p->trace_mask`  
2. after the exec, our process has a `trace_mask` set, and whenever it makes any system call, that is whenever it runs the `syscall()` fn, the fn will check if any `trace_mask` is set (we had edited the `syscall()` fn as well), and if so, prints out the details.  


## Problem 2: Kernel Backtrace in xv6
We want to trace all the previous frames that led us to the current one, so we make a `backtrace()` function in the kernel to allow us to do so. The user calls it using user/bttest.c.  

### Files Modified
- kernel/riscv.h  
Implementing `r_fp()`, which returns the int in s0, ready to be stored as a variable
- kernel/printf.c  
`backtrace()` is implemented here, and calling `backtrace()` in `panic()`
- kernel/defs.h  
Prototype for `backtrace()`
- kernel/sysproc.c  
Calling `backtrace()` in `sys_sleep()`
- user/bttest.c  
A new file for the `bttest` user program
- Makefile  
`$U/_bttest` in `$UPROGS`

### Overview
So, the s0 register is what stores where the current frame pointer points to. We can use this as our starting point for backtracing.  
Now, every frame, has information about the address that called it (the previous frame), at `fp - 8`, and where it needs to return to (the next frame), at `fp - 16`.  
We implement the `backtrace()` function somewhere in the kernel, which essentially prints out the address of where the current frame pointer points, and all the addresses it has pointed before.  
Then we call `backtrace()` in `sys_sleep()` and `panic()`.  
Whenever `sys_sleep()` and `panic()` are called, `backtrace()` would also run.  
Finally, we implement the `user/bttest.c` creating a user program, that calls `sleep(1)` which calls `backtrace()` subsequently.  

### Internal working
```bash
User runs `bttest` -> `sleep()` -> `sys_sleep()` -> `backtrace()`  
            |  
            | (once returns from the prev call)  
            |   
             -> `exit()` [ !-> `panic()` -> `backtrace()`  ]  
                            |
                          Never Calls `panic()`
```
## References
[mit trace lab](https://pdos.csail.mit.edu/6.S081/2020/labs/syscall.html)  
[system calls in xv6](https://clownote.github.io/2021/03/02/xv6/Xv6-Lab-system-calls/)  
some Deepseek for understanding  
