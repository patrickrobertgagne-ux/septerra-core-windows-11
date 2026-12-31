/*
 * Septerra Core compatibility fix, added to cnc-ddraw (MIT license, same as cnc-ddraw).
 *
 * The original 1999 program sometimes keeps using a memory block after freeing
 * it. The block is handed out again in between, two objects then share it, and
 * the game crashes, mostly during battles. Here, freed blocks wait in a queue
 * before they really go, so a late use stays harmless. Freeing a block that is
 * already waiting does nothing.
 *
 * This only redirects the program's HeapFree import, in memory, while it runs.
 * It does not touch the files, the code or the data of the game, and it does not
 * read or change anything about the player's progress.
 */
#include <windows.h>
#include <string.h>
#include "heap_guard.h"

#define WAIT 16384                       /* a power of two */
#define WAIT_BYTES (48u << 20)

static struct { HANDLE heap; void* p; SIZE_T n; } q[WAIT];
static void* seen[WAIT * 4];             /* open addressing: the blocks in q */
static unsigned q_head, q_tail;
static SIZE_T q_bytes;
static CRITICAL_SECTION q_lock;
static BOOL(WINAPI* real_free)(HANDLE, DWORD, void*);

static unsigned slot_of(void* p) { return (((unsigned)p >> 3) * 2654435761u >> 16) % (WAIT * 4); }

static int seen_at(void* p)
{
    unsigned i = slot_of(p);
    while (seen[i]) { if (seen[i] == p) return (int)i; i = (i + 1) % (WAIT * 4); }
    return -1 - (int)i;
}

static void seen_drop(void* p)
{
    int at = seen_at(p);
    if (at < 0) return;
    unsigned i = at, j = at;
    for (;;) {
        seen[i] = NULL;
        for (;;) {
            j = (j + 1) % (WAIT * 4);
            if (!seen[j]) return;
            unsigned k = slot_of(seen[j]);
            if (i <= j ? (i < k && k <= j) : (i < k || k <= j)) continue;
            break;
        }
        seen[i] = seen[j];
        i = j;
    }
}

static BOOL WINAPI guarded_free(HANDLE heap, DWORD flags, void* p)
{
    if (!p) return real_free(heap, flags, p);
    EnterCriticalSection(&q_lock);
    int at = seen_at(p);
    if (at >= 0) {
#ifdef GUARD_LOG
        OutputDebugStringA("heap_guard: double free ignored\n");
#endif
        LeaveCriticalSection(&q_lock);
        return TRUE;
    }
    SIZE_T n = HeapSize(heap, 0, p);
    if (n == (SIZE_T)-1) n = 0;
    while (q_head - q_tail >= WAIT || (q_head != q_tail && q_bytes + n > WAIT_BYTES)) {
        unsigned t = q_tail++ % WAIT;
        q_bytes -= q[t].n;
        seen_drop(q[t].p);
        real_free(q[t].heap, 0, q[t].p);
    }
    at = seen_at(p);
    seen[-1 - at] = p;
    unsigned h = q_head++ % WAIT;
    q[h].heap = heap; q[h].p = p; q[h].n = n;
    q_bytes += n;
    LeaveCriticalSection(&q_lock);
    return TRUE;
}

void heap_guard_init(void)
{
    char path[MAX_PATH];
    DWORD len = GetModuleFileNameA(NULL, path, MAX_PATH);
    if (!len || len >= MAX_PATH) return;
    char* name = strrchr(path, '\\');
    if (_stricmp(name ? name + 1 : path, "septerra.exe") != 0) return;

    BYTE* base = (BYTE*)GetModuleHandleA(NULL);
    IMAGE_NT_HEADERS* nt = (IMAGE_NT_HEADERS*)(base + ((IMAGE_DOS_HEADER*)base)->e_lfanew);
    DWORD rva = nt->OptionalHeader.DataDirectory[IMAGE_DIRECTORY_ENTRY_IMPORT].VirtualAddress;
    if (!rva) return;

    for (IMAGE_IMPORT_DESCRIPTOR* d = (IMAGE_IMPORT_DESCRIPTOR*)(base + rva); d->Name; d++) {
        if (_stricmp((char*)base + d->Name, "kernel32.dll") != 0 || !d->OriginalFirstThunk) continue;
        IMAGE_THUNK_DATA* names = (IMAGE_THUNK_DATA*)(base + d->OriginalFirstThunk);
        IMAGE_THUNK_DATA* calls = (IMAGE_THUNK_DATA*)(base + d->FirstThunk);
        for (; names->u1.AddressOfData; names++, calls++) {
            if (names->u1.Ordinal & IMAGE_ORDINAL_FLAG) continue;
            IMAGE_IMPORT_BY_NAME* n = (IMAGE_IMPORT_BY_NAME*)(base + names->u1.AddressOfData);
            if (strcmp((char*)n->Name, "HeapFree") != 0) continue;

            /* the redirected call lives in this DLL: it must stay loaded */
            HMODULE self;
            if (!GetModuleHandleExA(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_PIN,
                (LPCSTR)heap_guard_init, &self)) return;

            DWORD old;
            void** slot = (void**)&calls->u1.Function;
            InitializeCriticalSection(&q_lock);
            real_free = *slot;
            if (VirtualProtect(slot, sizeof(*slot), PAGE_READWRITE, &old)) {
                *slot = (void*)guarded_free;
                VirtualProtect(slot, sizeof(*slot), old, &old);
#ifdef GUARD_LOG
                OutputDebugStringA("heap_guard: ready\n");
#endif
            }
            return;
        }
    }
}
