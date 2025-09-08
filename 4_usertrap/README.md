# CS3500 - Lab 4: Implementing User Space Traps
ee22b142, Savar Verma

## High Level Overview
We want to run a func (from a process) periodically after certain length of time, without affecting the execution of the original process using context switching.  

## Files and Code edited
1 Make new syscalls that manage alarm stuff  
2 Edit proc struct for alarm stuff  
3 Modify usertrap() to handle alarm stuff  

The files:  

- user/user.h func declarations
- user/usys.pl stubs generation
- kernel/syscall.h defining syscall numbers
- kernel/syscall.c entries for sys_xxx()
- kernel/sysproc.c implementing the sys_xxx() funcs
- kernel/proc.h editing the `struct proc` for adding alarm-stuff to each process
- kernel/proc.c initialising the newly introduced variables in allocproc(), and freeing in freeproc()
- kernel/trap.c modifying usertrap() to count the ticks and compare with interval (if sigalarm is called for the proc)
- Makefile for alarmtest.c

## struct proc
```c
int alarm_interval;          // Alarm interval in ticks
void (*alarm_handler)();     // Pointer to alarm handler function
int alarm_ticks;             // Ticks since last alarm
int alarm_enabled;           // Whether alarm is enabled
struct trapframe *alarm_trapframe; // Saved trapframe for alarm handling
```

## the syscalls
**sys_sigalarm()**  
This initialises the stuff defined in proc, with the arguments (interval and handler func) passed by the user.  
```c
uint64
sys_sigalarm(void)
{
  int interval;
  uint64 handler;

  argint(0, &interval);
  argaddr(1, &handler);

  struct proc *p = myproc();
  p->alarm_interval = interval;
  p->alarm_handler = (void(*)())handler;
  p->alarm_ticks = 0;
  p->alarm_enabled = (interval > 0);

  return 0;
}
```
**sys_sigreturn()**  
This resets everything related to alarm in a proc and restores the trapframe; helps in continuing the execution of the original process seamlessly, returning the original a0 value. It needs to be called by the handler function.  
```c
uint64
sys_sigreturn(void)
{
  struct proc *p = myproc();
  if(p->alarm_trapframe == 0)
    return -1;
  // Restore the original trapframe
  *p->trapframe = *p->alarm_trapframe;
  // Free the saved trapframe
  kfree((void*)p->alarm_trapframe);
  p->alarm_trapframe = 0;
  return p->trapframe->a0; // Return the original a0 value
}
```

## usertrap()
This is where the real magic happens.  
Over here, we count the ticks (each interrupt by the cpu is counted as a tick, and this is the function that handles that in xv6), and once it reaches the given interval size, it saves the current process's stuff in the alarm_trapframe, and executes the handler function. Once the handler fn finishes executing, the original process's trapframe is restores and it continues exectuting.  
```c
// in the kernel/trap.c usertrap()
  if(which_dev == 2) {
    // Handle alarm ticks
    if(p->alarm_enabled > 0) {
      p->alarm_ticks++;
      if(p->alarm_ticks >= p->alarm_interval && p->alarm_trapframe == 0) {
        // Save the current trapframe
        p->alarm_trapframe = (struct trapframe*)kalloc();
        *p->alarm_trapframe = *p->trapframe;
         // Exception Program Counter, exists for interrupts
        p->trapframe->epc = (uint64)p->alarm_handler;
        p->alarm_ticks = 0;
      }
    }
  }
  yield(); // Needs to be in the end (after handling the alarm stuff)
```

This allows the user to run a func after a certain length of time, keeping the original process's execution virtually unaffected and giving an illusion of continuous execution (context switching).  

Note that the user is meant to call `sigreturn()` in the handler function, so every time ticks == interval, sigreturn() will be run in the end of the handler function.  
