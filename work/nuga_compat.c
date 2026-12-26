#include <stdint.h>
#include <stddef.h>

/* Forward declarations for Android 7.0 (API 24) libc.so functions */
typedef long ssize_t;
typedef int pid_t;
typedef uint32_t socklen_t;

struct timeval {
    long tv_sec;
    long tv_usec;
};

struct timespec {
    long tv_sec;
    long tv_nsec;
};

struct prop_info;

extern int __system_property_read(const struct prop_info* pi, char* name, char* value);
extern uint32_t __system_property_serial(const struct prop_info* pi);
extern ssize_t sendto(int sockfd, const void* buf, size_t len, int flags, const void* dest_addr, socklen_t addrlen);
extern int futimens(int fd, const struct timespec times[2]);
extern int posix_memalign(void** memptr, size_t alignment, size_t size);
extern int ioctl(int fd, int request, ...);
extern int open(const char* pathname, int flags, ...);
extern ssize_t read(int fd, void* buf, size_t count);
extern int close(int fd);
extern pid_t fork(void);
extern int execve(const char* pathname, char* const argv[], char* const envp[]);
extern int execvp(const char* file, char* const argv[]);
extern void _exit(int status);
extern int* __errno(void);
extern long syscall(long number, ...);
extern int mprotect(void* addr, size_t len, int prot);
extern int __android_log_print(int prio, const char* tag, const char* fmt, ...);

struct dl_phdr_info {
    uint64_t dlpi_addr;
    const char* dlpi_name;
    const void* dlpi_phdr;
    uint16_t dlpi_phnum;
};
extern int dl_iterate_phdr(int (*callback)(struct dl_phdr_info*, size_t, void*), void* data);

typedef struct {
    uint32_t p_type;
    uint32_t p_flags;
    uint64_t p_offset;
    uint64_t p_vaddr;
    uint64_t p_paddr;
    uint64_t p_filesz;
    uint64_t p_memsz;
    uint64_t p_align;
} Elf64_Phdr;

typedef struct {
    int64_t d_tag;
    uint64_t d_val;
} Elf64_Dyn;

#define EXPORT __attribute__((visibility("default")))

/* =========================================================================
 * 0. DT_ANDROID_RELR runtime relocator for Android 7.0 (API 24)
 *    Android 7.0 Bionic ignores DT_ANDROID_RELR (0x6fffe000, added in API 28).
 *    Because libchrome.so has DT_NEEDED: libaaudio.so, this constructor runs
 *    BEFORE libchrome.so's constructors and applies all RELR relocations!
 * ========================================================================= */
static uint64_t g_relocated_bases[64];
static int g_relocated_count = 0;

static int is_already_relocated(uint64_t base) {
    for (int i = 0; i < g_relocated_count; ++i) {
        if (g_relocated_bases[i] == base) return 1;
    }
    return 0;
}

static int apply_relr_cb(struct dl_phdr_info* info, size_t size, void* data) {
    (void)size;
    (void)data;
    uint64_t base = info->dlpi_addr;
    if (base == 0 || is_already_relocated(base)) return 0;

    const Elf64_Phdr* phdrs = (const Elf64_Phdr*)info->dlpi_phdr;
    const Elf64_Dyn* dyn = (const Elf64_Dyn*)0;
    uint64_t relro_start = 0, relro_len = 0;

    for (uint16_t i = 0; i < info->dlpi_phnum; ++i) {
        if (phdrs[i].p_type == 2 /* PT_DYNAMIC */) {
            dyn = (const Elf64_Dyn*)(base + phdrs[i].p_vaddr);
        } else if (phdrs[i].p_type == 0x6474e552 /* PT_GNU_RELRO */) {
            uint64_t s = (base + phdrs[i].p_vaddr) & ~(uint64_t)0xfff;
            uint64_t e = (base + phdrs[i].p_vaddr + phdrs[i].p_memsz + 0xfff) & ~(uint64_t)0xfff;
            relro_start = s;
            relro_len = e - s;
        }
    }
    if (!dyn) return 0;

    uint64_t relr_vaddr = 0, relr_sz = 0;
    for (const Elf64_Dyn* d = dyn; d->d_tag != 0; ++d) {
        if (d->d_tag == 0x6fffe000 /* DT_ANDROID_RELR */ || d->d_tag == 36 /* DT_RELR */) {
            relr_vaddr = d->d_val;
        } else if (d->d_tag == 0x6fffe001 /* DT_ANDROID_RELRSZ */ || d->d_tag == 35 /* DT_RELRSZ */) {
            relr_sz = d->d_val;
        }
    }
    if (!relr_vaddr || !relr_sz) return 0;

    if (g_relocated_count < 64) {
        g_relocated_bases[g_relocated_count++] = base;
    }

    if (relro_len > 0) {
        mprotect((void*)relro_start, (size_t)relro_len, 3 /* PROT_READ | PROT_WRITE */);
    }

    const uint64_t* begin = (const uint64_t*)(base + relr_vaddr);
    const uint64_t* end = (const uint64_t*)((uintptr_t)begin + relr_sz);
    uint64_t* where = (uint64_t*)0;
    uint64_t count = 0;

    for (const uint64_t* p = begin; p < end; ++p) {
        uint64_t entry = *p;
        if ((entry & 1) == 0) {
            where = (uint64_t*)(base + entry);
            *where += base;
            ++where;
            ++count;
        } else {
            uint64_t bitmap = entry >> 1;
            for (int i = 0; bitmap != 0; ++i, bitmap >>= 1) {
                if (bitmap & 1) {
                    where[i] += base;
                    ++count;
                }
            }
            where += 63;
        }
    }

    if (relro_len > 0) {
        mprotect((void*)relro_start, (size_t)relro_len, 1 /* PROT_READ */);
    }

    __android_log_print(4 /* ANDROID_LOG_INFO */, "NugaCompat",
        "Applied %llu RELR relocations to %s (base=0x%llx)",
        (unsigned long long)count,
        info->dlpi_name ? info->dlpi_name : "(null)",
        (unsigned long long)base);
    return 0;
}

__attribute__((constructor))
EXPORT void nuga_apply_all_relr(void) {
    dl_iterate_phdr(apply_relr_cb, (void*)0);
}

/* =========================================================================
 * 1. Real implementations of Android 8.0 / 9.0 (API 26-28) libc functions
 * ========================================================================= */

EXPORT void __system_property_read_callback(
    const struct prop_info* pi,
    void (*callback)(void* cookie, const char* name, const char* value, uint32_t serial),
    void* cookie) {
    if (!pi || !callback) return;
    char name[92];   /* PROP_NAME_MAX (32 on N, 92+ safe) */
    char value[92];  /* PROP_VALUE_MAX = 92 */
    name[0] = '\0';
    value[0] = '\0';
    __system_property_read(pi, name, value);
    uint32_t serial = __system_property_serial(pi);
    callback(cookie, name, value, serial);
}

EXPORT ssize_t __sendto_chk(
    int fd, const void* buf, size_t len, size_t buflen,
    int flags, const void* dest_addr, socklen_t addrlen) {
    (void)buflen;
    return sendto(fd, buf, len, flags, dest_addr, addrlen);
}

EXPORT int futimes(int fd, const struct timeval tv[2]) {
    if (!tv) {
        return futimens(fd, (const struct timespec*)0);
    }
    struct timespec ts[2];
    ts[0].tv_sec = tv[0].tv_sec;
    ts[0].tv_nsec = tv[0].tv_usec * 1000L;
    ts[1].tv_sec = tv[1].tv_sec;
    ts[1].tv_nsec = tv[1].tv_usec * 1000L;
    return futimens(fd, ts);
}

EXPORT int mallopt(int param, int value) {
    (void)param;
    (void)value;
    return 0;
}

EXPORT void* aligned_alloc(size_t alignment, size_t size) {
    void* ptr = (void*)0;
    if (alignment < sizeof(void*)) {
        alignment = sizeof(void*);
    }
    if (posix_memalign(&ptr, alignment, size) != 0) {
        return (void*)0;
    }
    return ptr;
}

EXPORT ssize_t getrandom(void* buf, size_t buflen, unsigned int flags) {
    /* __NR_getrandom on aarch64 Linux is 278 */
    long r = syscall(278, buf, buflen, flags);
    if (r >= 0) return (ssize_t)r;
    /* Fallback to /dev/urandom if kernel lacks getrandom (ENOSYS=38) */
    int fd = open("/dev/urandom", 0 /* O_RDONLY */);
    if (fd < 0) return -1;
    size_t total = 0;
    uint8_t* p = (uint8_t*)buf;
    while (total < buflen) {
        ssize_t n = read(fd, p + total, buflen - total);
        if (n <= 0) break;
        total += (size_t)n;
    }
    close(fd);
    return (ssize_t)total;
}

EXPORT int posix_spawn(
    pid_t* pid, const char* path,
    const void* file_actions, const void* attrp,
    char* const argv[], char* const envp[]) {
    (void)file_actions;
    (void)attrp;
    pid_t child = fork();
    if (child < 0) {
        return *__errno();
    }
    if (child == 0) {
        execve(path, argv, envp);
        _exit(127);
    }
    if (pid) *pid = child;
    return 0;
}

EXPORT int posix_spawnp(
    pid_t* pid, const char* file,
    const void* file_actions, const void* attrp,
    char* const argv[], char* const envp[]) {
    (void)file_actions;
    (void)attrp;
    (void)envp;
    pid_t child = fork();
    if (child < 0) {
        return *__errno();
    }
    if (child == 0) {
        execvp(file, argv);
        _exit(127);
    }
    if (pid) *pid = child;
    return 0;
}

/* =========================================================================
 * 2. AAudio stubs (API 26/27+ -> return AAUDIO_ERROR_UNIMPLEMENTED = -896)
 * ========================================================================= */
#define AAUDIO_ERROR_UNIMPLEMENTED (-896)

EXPORT int32_t AAudio_createStreamBuilder(void** builder) {
    if (builder) *builder = (void*)0;
    return AAUDIO_ERROR_UNIMPLEMENTED;
}
EXPORT int32_t AAudioStreamBuilder_delete(void* b) { (void)b; return 0; }
EXPORT int32_t AAudioStreamBuilder_openStream(void* b, void** s) { (void)b; if (s) *s = (void*)0; return AAUDIO_ERROR_UNIMPLEMENTED; }
EXPORT void AAudioStreamBuilder_setChannelCount(void* b, int32_t c) { (void)b; (void)c; }
EXPORT void AAudioStreamBuilder_setDataCallback(void* b, void* cb, void* ud) { (void)b; (void)cb; (void)ud; }
EXPORT void AAudioStreamBuilder_setDeviceId(void* b, int32_t id) { (void)b; (void)id; }
EXPORT void AAudioStreamBuilder_setDirection(void* b, int32_t d) { (void)b; (void)d; }
EXPORT void AAudioStreamBuilder_setErrorCallback(void* b, void* cb, void* ud) { (void)b; (void)cb; (void)ud; }
EXPORT void AAudioStreamBuilder_setFormat(void* b, int32_t f) { (void)b; (void)f; }
EXPORT void AAudioStreamBuilder_setFramesPerDataCallback(void* b, int32_t f) { (void)b; (void)f; }
EXPORT void AAudioStreamBuilder_setInputPreset(void* b, int32_t p) { (void)b; (void)p; }
EXPORT void AAudioStreamBuilder_setPerformanceMode(void* b, int32_t m) { (void)b; (void)m; }
EXPORT void AAudioStreamBuilder_setSampleRate(void* b, int32_t r) { (void)b; (void)r; }
EXPORT void AAudioStreamBuilder_setUsage(void* b, int32_t u) { (void)b; (void)u; }
EXPORT int32_t AAudioStream_close(void* s) { (void)s; return 0; }
EXPORT int32_t AAudioStream_getBufferSizeInFrames(void* s) { (void)s; return AAUDIO_ERROR_UNIMPLEMENTED; }
EXPORT int32_t AAudioStream_getChannelCount(void* s) { (void)s; return AAUDIO_ERROR_UNIMPLEMENTED; }
EXPORT int32_t AAudioStream_getDeviceId(void* s) { (void)s; return AAUDIO_ERROR_UNIMPLEMENTED; }
EXPORT int32_t AAudioStream_getFormat(void* s) { (void)s; return AAUDIO_ERROR_UNIMPLEMENTED; }
EXPORT int32_t AAudioStream_getFramesPerBurst(void* s) { (void)s; return AAUDIO_ERROR_UNIMPLEMENTED; }
EXPORT int32_t AAudioStream_getFramesPerDataCallback(void* s) { (void)s; return AAUDIO_ERROR_UNIMPLEMENTED; }
EXPORT int64_t AAudioStream_getFramesRead(void* s) { (void)s; return 0; }
EXPORT int64_t AAudioStream_getFramesWritten(void* s) { (void)s; return 0; }
EXPORT int32_t AAudioStream_getTimestamp(void* s, int32_t clk, int64_t* pos, int64_t* ns) { (void)s; (void)clk; (void)pos; (void)ns; return AAUDIO_ERROR_UNIMPLEMENTED; }
EXPORT int32_t AAudioStream_getXRunCount(void* s) { (void)s; return 0; }
EXPORT int32_t AAudioStream_requestStart(void* s) { (void)s; return AAUDIO_ERROR_UNIMPLEMENTED; }
EXPORT int32_t AAudioStream_requestStop(void* s) { (void)s; return AAUDIO_ERROR_UNIMPLEMENTED; }
EXPORT int32_t AAudioStream_setBufferSizeInFrames(void* s, int32_t f) { (void)s; (void)f; return AAUDIO_ERROR_UNIMPLEMENTED; }
EXPORT int32_t AAudioStream_waitForStateChange(void* s, int32_t in_st, int32_t* next_st, int64_t ns) { (void)s; (void)in_st; (void)next_st; (void)ns; return AAUDIO_ERROR_UNIMPLEMENTED; }

/* =========================================================================
 * 3. AHardwareBuffer stubs (API 26+)
 * ========================================================================= */
EXPORT void AHardwareBuffer_acquire(void* b) { (void)b; }
EXPORT void AHardwareBuffer_release(void* b) { (void)b; }
EXPORT int AHardwareBuffer_allocate(const void* desc, void** outBuffer) { (void)desc; if (outBuffer) *outBuffer = (void*)0; return -38; }
EXPORT void AHardwareBuffer_describe(const void* b, void* outDesc) {
    (void)b;
    if (outDesc) {
        uint8_t* p = (uint8_t*)outDesc;
        for (int i = 0; i < 40; i++) p[i] = 0;
    }
}
EXPORT void* AHardwareBuffer_fromHardwareBuffer(void* env, void* obj) { (void)env; (void)obj; return (void*)0; }
EXPORT int AHardwareBuffer_lock(void* b, uint64_t u, int32_t f, const void* r, void** out) { (void)b; (void)u; (void)f; (void)r; if (out) *out = (void*)0; return -38; }
EXPORT int AHardwareBuffer_unlock(void* b, int32_t* f) { (void)b; if (f) *f = -1; return -38; }
EXPORT int AHardwareBuffer_recvHandleFromUnixSocket(int fd, void** out) { (void)fd; if (out) *out = (void*)0; return -38; }
EXPORT int AHardwareBuffer_sendHandleToUnixSocket(const void* b, int fd) { (void)b; (void)fd; return -38; }

/* =========================================================================
 * 4. AImage / AImageReader stubs (API 26/28+)
 * ========================================================================= */
#define AMEDIA_ERROR_UNSUPPORTED (-10000)

EXPORT int32_t AImageReader_newWithUsage(int32_t w, int32_t h, int32_t fmt, uint64_t usage, int32_t maxImages, void** reader) {
    (void)w; (void)h; (void)fmt; (void)usage; (void)maxImages;
    if (reader) *reader = (void*)0;
    return AMEDIA_ERROR_UNSUPPORTED;
}
EXPORT int32_t AImageReader_acquireLatestImageAsync(void* r, void** img, int* fence) { (void)r; if (img) *img = (void*)0; if (fence) *fence = -1; return AMEDIA_ERROR_UNSUPPORTED; }
EXPORT int32_t AImageReader_acquireNextImageAsync(void* r, void** img, int* fence) { (void)r; if (img) *img = (void*)0; if (fence) *fence = -1; return AMEDIA_ERROR_UNSUPPORTED; }
EXPORT void AImage_deleteAsync(void* img, int fence) { (void)img; if (fence >= 0) close(fence); }
EXPORT int32_t AImage_getHardwareBuffer(const void* img, void** out) { (void)img; if (out) *out = (void*)0; return AMEDIA_ERROR_UNSUPPORTED; }

/* =========================================================================
 * 5. AMediaCodec / AMediaFormat constants & stubs (API 26-28+)
 * ========================================================================= */
EXPORT const char* AMEDIAFORMAT_KEY_BITRATE_MODE = "bitrate-mode";
EXPORT const char* AMEDIAFORMAT_KEY_COLOR_RANGE = "color-range";
EXPORT const char* AMEDIAFORMAT_KEY_COLOR_STANDARD = "color-standard";
EXPORT const char* AMEDIAFORMAT_KEY_COLOR_TRANSFER = "color-transfer";
EXPORT const char* AMEDIAFORMAT_KEY_LATENCY = "latency";
EXPORT const char* AMEDIAFORMAT_KEY_LEVEL = "level";
EXPORT const char* AMEDIAFORMAT_KEY_PRIORITY = "priority";
EXPORT const char* AMEDIAFORMAT_KEY_PROFILE = "profile";
EXPORT const char* AMEDIAFORMAT_KEY_SLICE_HEIGHT = "slice-height";
EXPORT const char* AMEDIAFORMAT_KEY_TEMPORAL_LAYERING = "ts-schema";
EXPORT const char* AMEDIAFORMAT_KEY_TEMPORAL_LAYER_ID = "temporal-layer-id";

EXPORT void* AMediaCodec_getBufferFormat(void* c, size_t idx) { (void)c; (void)idx; return (void*)0; }
EXPORT void* AMediaCodec_getInputFormat(void* c) { (void)c; return (void*)0; }
EXPORT int32_t AMediaCodec_getName(void* c, char** outName) { (void)c; if (outName) *outName = (void*)0; return AMEDIA_ERROR_UNSUPPORTED; }
EXPORT void AMediaCodec_releaseName(void* c, char* name) { (void)c; (void)name; }
EXPORT int32_t AMediaCodec_setAsyncNotifyCallback(void* c, void* cb, void* ud) { (void)c; (void)cb; (void)ud; return AMEDIA_ERROR_UNSUPPORTED; }
EXPORT int32_t AMediaCodec_setParameters(void* c, const void* params) { (void)c; (void)params; return AMEDIA_ERROR_UNSUPPORTED; }

/* =========================================================================
 * 6. ANativeWindow / ASharedMemory (API 26/27+)
 *    Real /dev/ashmem implementation for Android 7.0 (API 24)!
 * ========================================================================= */
#define ASHMEM_SET_NAME      0x41007701
#define ASHMEM_SET_SIZE      0x40087703
#define ASHMEM_GET_SIZE      0x00007704
#define ASHMEM_SET_PROT_MASK 0x40087705

EXPORT void* ANativeWindow_toSurface(void* env, void* window) { (void)env; (void)window; return (void*)0; }
EXPORT int ASharedMemory_dupFromJava(void* env, void* obj) { (void)env; (void)obj; return -1; }
EXPORT int ASharedMemory_create(const char* name, size_t size) {
    int fd = open("/dev/ashmem", 2 /* O_RDWR */ | 0x80000 /* O_CLOEXEC */);
    if (fd < 0) return -1;
    if (name && name[0]) {
        ioctl(fd, ASHMEM_SET_NAME, name);
    }
    if (ioctl(fd, ASHMEM_SET_SIZE, size) < 0) {
        close(fd);
        return -1;
    }
    return fd;
}
EXPORT int ASharedMemory_setProt(int fd, int prot) {
    return ioctl(fd, ASHMEM_SET_PROT_MASK, (unsigned long)prot);
}
EXPORT size_t ASharedMemory_getSize(int fd) {
    int sz = ioctl(fd, ASHMEM_GET_SIZE, 0);
    return sz > 0 ? (size_t)sz : 0;
}
