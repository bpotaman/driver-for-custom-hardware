#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/ioport.h>
#include <linux/proc_fs.h>
#include <linux/string.h>
#include <linux/uaccess.h>
#include <asm/errno.h>
#include <asm/io.h>

MODULE_INFO(intree, "Y");
MODULE_LICENSE("GPL");
MODULE_AUTHOR("Bartlomiej Potaman");
MODULE_DESCRIPTION("Kernel module for SYKOM lecture");
MODULE_VERSION("0.01");


// adresy modułu verilog
/* ----------------------------------------- */
// początek przestrzeni adresowej tego modułu i rozmiar 
#define SYKT_GPIO_BASE_ADDR (0x00100000)
#define SYKT_GPIO_SIZE (0x20000)

// arg1
#define SYKT_GPIO_ARG1_LSB ((SYKT_GPIO_BASE_ADDR) + 0x2A0)
#define SYKT_GPIO_ARG1_MSB ((SYKT_GPIO_BASE_ADDR) + 0x2A8)

// arg2
#define SYKT_GPIO_ARG2_LSB ((SYKT_GPIO_BASE_ADDR) + 0x2B0)
#define SYKT_GPIO_ARG2_MSB ((SYKT_GPIO_BASE_ADDR) + 0x2B8)

// res
#define SYKT_GPIO_RES_LSB ((SYKT_GPIO_BASE_ADDR) + 0x2C8)
#define SYKT_GPIO_RES_MSB ((SYKT_GPIO_BASE_ADDR) + 0x2D0)

#define SYKT_GPIO_CTRL ((SYKT_GPIO_BASE_ADDR) + 0x2D8)
#define SYKT_GPIO_STATE ((SYKT_GPIO_BASE_ADDR) + 0x2C0)

#define SYKT_EXIT (0x3333)
#define SYKT_EXIT_CODE (0x7F)

/* ----------------------------------------- */

// procfs
/* ----------------------------------------- */

#define PROCFS_MAX_SIZE 2048UL

// arg1

static struct proc_dir_entry *a1poba;
static char a1poba_buffer[PROCFS_MAX_SIZE];
static size_t a1poba_buffer_size = 0;

// arg2
static struct proc_dir_entry *a2poba;
static char a2poba_buffer[PROCFS_MAX_SIZE];
static size_t a2poba_buffer_size = 0;

// res
static struct proc_dir_entry *repoba;
#define REPOBA_BUF_SIZE 32
static char repoba_buffer[REPOBA_BUF_SIZE];

// crtl
static struct proc_dir_entry *ctpoba;
static char ctpoba_buffer[PROCFS_MAX_SIZE];
static size_t ctpoba_buffer_size = 0;

// state
static struct proc_dir_entry *stpoba;
#define STPOBA_BUF_SIZE 25
static char stpoba_buffer[STPOBA_BUF_SIZE];

/* pomocnicze funkcje */
/* ----------------------------------------- */

void write_verilog(u32 data, resource_size_t address) {
    // przekaż data modułowi verilog
    void __iomem *data_ptr = ioremap(address, 4);
    writel(data, data_ptr);
    iounmap(data_ptr);
}

/* ----------------------------------------- */

/* a1poba */
/* ----------------------------------------- */
static ssize_t a1poba_read(struct file *filp, char __user *buffer,
                           size_t length, loff_t *offset)
{
    if (*offset || a1poba_buffer_size == 0) {
        pr_debug("a1poba_read: END\n");
        *offset = 0;
        return 0;
    }
    size_t count = min_t(size_t, a1poba_buffer_size, length);
    
    if (copy_to_user(buffer, a1poba_buffer, count))  // skopiuj zawartość procfs_buffer do buffer
        return -EFAULT;
    *offset += count;

    pr_debug("a1poba_read: read %zu bytes\n", a1poba_buffer_size);
    return count;
}

static ssize_t a1poba_write(struct file *file, const char __user *buffer,
                            size_t len, loff_t *off)
{
    a1poba_buffer_size = min_t(size_t, PROCFS_MAX_SIZE, len);
    if (copy_from_user(a1poba_buffer, buffer, a1poba_buffer_size))
        return -EFAULT;
    *off += a1poba_buffer_size;
    a1poba_buffer[a1poba_buffer_size] = '\0';
    
    /* TU POWINIENEŚ SPRAWDZIĆ POPRAWNOŚĆ INPUTU */
    u64 arg1;

    int ret = kstrtou64(a1poba_buffer, 16, &arg1);
    if (ret)
        return -EINVAL;
    
    u64 mask = 0xFFFFFFFF;

    // wyślij do modułu verilog
    write_verilog(arg1 & mask, SYKT_GPIO_ARG1_LSB);
    write_verilog((arg1 >> 32) & mask, SYKT_GPIO_ARG1_MSB);
    
    return a1poba_buffer_size;
}

/* ----------------------------------------- */

/* a2poba */
/* ----------------------------------------- */

static ssize_t a2poba_read(struct file *filp, char __user *buffer,
                            size_t length, loff_t *offset)
{
    if (*offset || a2poba_buffer_size == 0) {
        *offset = 0;
        return 0;
    }

    size_t count = min_t(size_t, a2poba_buffer_size, length);

    if (copy_to_user(buffer, a2poba_buffer, count))
        return -EFAULT;

    *offset += count;
    return count;
}

static ssize_t a2poba_write(struct file *file,
                             const char __user *buffer,
                             size_t len, loff_t *off)
{
    a2poba_buffer_size = min_t(size_t, PROCFS_MAX_SIZE, len);

    if (copy_from_user(a2poba_buffer, buffer, a2poba_buffer_size))
        return -EFAULT;

    *off += a2poba_buffer_size;
   
    a2poba_buffer[a2poba_buffer_size] = '\0';
    

    /* TU POWINIENEŚ SPRAWDZIĆ POPRAWNOŚĆ INPUTU */
    u64 arg2;

    int ret = kstrtou64(a2poba_buffer, 16, &arg2);

    if (ret)
        return -EINVAL;
    
    u64 mask = 0xFFFFFFFF;

    // wyślij do modułu verilog
    write_verilog(arg2 & mask, SYKT_GPIO_ARG2_LSB);
    write_verilog((arg2 >> 32) & mask, SYKT_GPIO_ARG2_MSB);
    

    return a2poba_buffer_size;
}

/* ----------------------------------------- */

/* repoba */
/* ----------------------------------------- */

static ssize_t repoba_read(struct file *filp, char __user *buffer,
                            size_t length, loff_t *offset)
{
   
    if (*offset) {
        pr_debug("repoba_read: END\n");
        *offset = 0;
        return 0;
    }
    
    void __iomem* state_ptr = ioremap(SYKT_GPIO_STATE, 4);
    u32 state;
    
    // pulling
    for (;;) {
        state = readl(state_ptr);
        if (state != 1)
            break;
    }
    if (state == 2)
        printk(KERN_INFO "overflow occured and reading inf hopefully\n");

    iounmap(state_ptr);

    // get result from module
    void __iomem* res_ptr = ioremap(SYKT_GPIO_RES_LSB, 4);
    u32 res_lsb = readl(res_ptr);
    
    res_ptr = ioremap(SYKT_GPIO_RES_MSB, 4);
    u32 res_msb = readl(res_ptr);
    iounmap(res_ptr);
    
    
    int len = scnprintf(repoba_buffer, sizeof(repoba_buffer), "0x%08x%08x", res_msb, res_lsb);
    
    *offset += len;
    if (copy_to_user(buffer, repoba_buffer, len))
        return -EFAULT;

    return len;
}

/* ----------------------------------------- */

/* ctpoba */
/* ----------------------------------------- */
static ssize_t ctpoba_read(struct file *filp, char __user *buffer,
                            size_t length, loff_t *offset)
{
    if (*offset || ctpoba_buffer_size == 0) {
        *offset = 0;
        return 0;
    }

    size_t count = min_t(size_t, ctpoba_buffer_size, length);

    if (copy_to_user(buffer, ctpoba_buffer, ctpoba_buffer_size))
        return -EFAULT;

    *offset += count;
    return count;
}

static ssize_t ctpoba_write(struct file *file,
                             const char __user *buffer,
                             size_t len, loff_t *off)
{
    ctpoba_buffer_size = min_t(size_t, PROCFS_MAX_SIZE, len);

    if (copy_from_user(ctpoba_buffer, buffer, ctpoba_buffer_size))
        return -EFAULT;
    
    *off += ctpoba_buffer_size;
    

    ctpoba_buffer[ctpoba_buffer_size] = '\0';

    /* TU POWINIENEŚ SPRAWDZIĆ POPRAWNOŚĆ INPUTU */
    u64 ctrl;

    int ret = kstrtou64(ctpoba_buffer, 10, &ctrl);

    if (ret)
        return -EINVAL;
    
    u64 mask_lsb = 0xFFFFFFFF;

    // wyślij do modułu verilog
    write_verilog(ctrl & mask_lsb, SYKT_GPIO_CTRL);
   
    return ctpoba_buffer_size;
}
/* ----------------------------------------- */

/* stpoba */
/* ----------------------------------------- */
static ssize_t stpoba_read(struct file *filp, char __user *buffer,
                            size_t length, loff_t *offset)
{
    if (*offset) {
        pr_debug("stpoba_read: END\n");
        *offset = 0;
        return 0;
    }
    

    void __iomem* state_ptr = ioremap(SYKT_GPIO_STATE, 4);
    u32 state = readl(state_ptr);
    iounmap(state_ptr);
    

    if (state == 0)
        strscpy(stpoba_buffer, "check result in repoba\n", sizeof(stpoba_buffer));
    
    else if (state == 1) 
        strscpy(stpoba_buffer, "calculating\n", sizeof(stpoba_buffer));
    else if (state == 2) 
        strscpy(stpoba_buffer, "overflow\n", sizeof(stpoba_buffer));
    else if (state == 3)
        strscpy(stpoba_buffer, "underflow\n", sizeof(stpoba_buffer));
    else
        strscpy(stpoba_buffer, "error\n", sizeof(stpoba_buffer));
    
    int len = strlen(stpoba_buffer);

    *offset += len;

    if (copy_to_user(buffer, stpoba_buffer, len))
        return -EFAULT;

    return len;
}


/* ----------------------------------------- */

static int procfs_open(struct inode *inode, struct file *file)
{
    return 0;
}

static int procfs_close(struct inode *inode, struct file *file)
{
    return 0;
}

static const struct file_operations file_ops_4_a1poba = {
    .read = a1poba_read,
    .write = a1poba_write,
    .open = procfs_open,
    .release = procfs_close,
};
// #endif
static const struct file_operations file_ops_4_a2poba = {
    .read = a2poba_read,
    .write = a2poba_write,
    .open = procfs_open,
    .release = procfs_close,
};
static const struct file_operations file_ops_4_repoba = {
    .read = repoba_read,
    .open = procfs_open,
    .release = procfs_close,
};
static const struct file_operations file_ops_4_stpoba = {
    .read = stpoba_read,
    .open = procfs_open,
    .release = procfs_close,
};
static const struct file_operations file_ops_4_ctpoba = {
    .read = ctpoba_read,
    .write = ctpoba_write,
    .open = procfs_open,
    .release = procfs_close,
};


static int __init procfs3_init(void)
{
   // arg1
    a1poba = proc_create("a1poba", 0644, NULL, &file_ops_4_a1poba);
    if (a1poba == NULL) {
        pr_debug("Error: Could not initialize /proc/%s\n", "a1poba");
        return -ENOMEM;
    }
    proc_set_size(a1poba, 80);
    proc_set_user(a1poba, GLOBAL_ROOT_UID, GLOBAL_ROOT_GID);

    pr_debug("/proc/%s created\n", "a1poba");

    // arg2
    a2poba = proc_create("a2poba", 0644, NULL, &file_ops_4_a2poba);
    if (a2poba == NULL) {
        pr_debug("Error: Could not initialize /proc/%s\n", "a2poba");
        return -ENOMEM;
    }
    proc_set_size(a2poba, 80);
    proc_set_user(a2poba, GLOBAL_ROOT_UID, GLOBAL_ROOT_GID);

    pr_debug("/proc/%s created\n", "a2poba");

    // res
    repoba = proc_create("repoba", 0444, NULL, &file_ops_4_repoba);
    if (repoba == NULL) {
        pr_debug("Error: Could not initialize /proc/%s\n", "repoba");
        return -ENOMEM;
    }
    proc_set_size(repoba, 80);
    proc_set_user(repoba, GLOBAL_ROOT_UID, GLOBAL_ROOT_GID);

    pr_debug("/proc/%s created\n", "repoba");

    // ctrl
    ctpoba = proc_create("ctpoba", 0644, NULL, &file_ops_4_ctpoba);
    if (ctpoba == NULL) {
        pr_debug("Error: Could not initialize /proc/%s\n", "ctpoba");
        return -ENOMEM;
    }
    proc_set_size(ctpoba, 80);
    proc_set_user(ctpoba, GLOBAL_ROOT_UID, GLOBAL_ROOT_GID);

    pr_debug("/proc/%s created\n", "ctpoba");

    // state
    stpoba = proc_create("stpoba", 0444, NULL, &file_ops_4_stpoba);
    if (stpoba == NULL) {
        pr_debug("Error: Could not initialize /proc/%s\n", "stpoba");
        return -ENOMEM;
    }
    proc_set_size(stpoba, 80);
    proc_set_user(stpoba, GLOBAL_ROOT_UID, GLOBAL_ROOT_GID);

    pr_debug("/proc/%s created\n", "stpoba");

    return 0;
}

static void __exit procfs3_exit(void)
{
    pr_debug("/proc/ and all its files removed\n");
}

/* ----------------------------------------- */


// zmienna globalna
void __iomem *baseptr;


int my_init_module(void) {
    printk(KERN_INFO "Init my module.\n");
    baseptr = ioremap(SYKT_GPIO_BASE_ADDR, SYKT_GPIO_SIZE);
    procfs3_init();

    return 0;
}



void my_cleanup_module(void) {
    printk(KERN_INFO "Cleanup my module.\n");
    procfs3_exit();
    writel(SYKT_EXIT | ((SYKT_EXIT_CODE) << 16), baseptr);
    iounmap(baseptr);
}

module_init(my_init_module);
module_exit(my_cleanup_module);
