# CS3500 - Lab 1: Utilities
ee22b142, Savar Verma

## Issues faced during installation
There weren't many issues in setting up the docker and xv6 themselves, except for one trivial one where I was refering to the xv6 directory relatively.  
```bash
docker run -it -v \
xv6-riscv:/home/os-iitm/xv6-riscv \
svkv/riscv-tools:v1.0
```
Where I really should have been calling it with the absolute path, or at least refering it in the current directory.  
```bash
docker run -it -v \
./xv6-riscv:/home/os-iitm/xv6-riscv \
svkv/riscv-tools:v1.0
```

### Issues while writing the code

Initially, the OS did not even compile. After scouring the internet a bit, and asking LLMs about compiling user programs in xv6, I realised I was refering to the main text block in HelloWorld.S as `_start`, while the xv6 make instructions look for the `main` entry point. Fixing this at least compiled.  

Once I loaded up the OS, and tried running the HelloWorld binary, I realised I was using the wrong syscalls. I had used the standard RISCV ones, 93 and 64 for exit and write respectively, and disregarded xv6's actual syscall table. Once this taken care of, I was able to run the program successfully.  

## Steps to Run the code
Assuming you're in the root of the xv6-riscv source using the docker image.  

Copy the `HelloWorld.S` to `user/`.  
Open `Makefile`, and find the `UPROGS` variable.  
Add `$U/_HelloWorld\` as one of the lines.  
```bash
...
$U/_mkdir\
$U/_HelloWorld\
$U/_rm\
...
```
Save and exit the file, and run `make clean qemu`.  
This should compile and run the xv6 operating system in using qemu, and if you `ls`, you should be able to see the `HelloWorld` binary along with other user programs.  

## Explaination of the Code
This is where we write the actual logic of the program:  
```asm
.section .text
```

The xv6 compiler using the `make qemu` command looks for the `main` entry point.  
```asm
.global main
main:
```

We start with writing to stdout.  
`write` takes three arguments (hence we use a0, a1 and a2).  
```asm
li a0, 1
la a1, hello
li a2, 33
```
First the file descriptor, that is where to output (in our case, stdout which corresponds to 1).  
Second the address of the string we want to display.  
Third the size of the string (33 chars in our case).  

The following code sends an interupt to the OS and asks it to perform write:  
```asm
li a7, 16
ecall
```
The 16 in the a7 register is what directs the OS to write, which is executed once we ecall.  

Now, we need to exit the program.  
```asm
li a7, 2
ecall
```
While the linux exit takes one argument for the error code, our xv6 takes none, and just terminates the program.  
The code 2 in a7 is what directs the OS to exit, once we ecall.  

The .data section is where we store constants that do not change.  
`hello` will be the address where the string is stored in memory.  
```asm
.section .data
hello: .ascii "Hello EE22B142! Welcome to CS3500"
```
Note: I believe the string should also have a `\n` in the end for presentation, but the assignment does not have one, hence I did not add either.  

### Description of the instructions in riscv assembly
li - load immediate (store direct value in the register)  
la - load address (store a memory address)  
ecall - environment/system call  
a7 - stores the information/argument for system call  
a0, a1, a2 - function argument registers  

## References
kernel/syscall.h header file  
[riscv assembly iitd reference](https://www.cse.iitd.ac.in/~srsarangi/archbook/chapters/riscv.pdf)  
[xv6 official manual](https://pdos.csail.mit.edu/6.828/2018/xv6/book-rev11.pdf)    
[riscv assembly tutorial](https://www.youtube.com/watch?v=0IeOaiKszLk)
