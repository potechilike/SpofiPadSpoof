// SpofiPadSpoof 1.0.3 (fat armv7+arm64; Spotify 1.8.1 is armv7-only)
// Makes Spotify (com.spotify.client only, via MobileSubstrate filter)
// believe the device is an iPad Air (iPad4,1) -- model spoofing only.
// Hooks: UIDevice model/localizedModel,
//        spt_hardwareIdentifier (if present),
//        sysctlbyname hw.machine/hw.model, uname machine,
//        MGCopyAnswer ProductType/DeviceClass.
// v0.3.0 REMOVED the userInterfaceIdiom / userInterfaceIdiomIsPhone
// spoofing: with v0.2.0 playback worked after clean reinstall + first
// login while spoofed, but Spotify rendered the iPad UI (squeezed
// sidebar, hugely cropped Now Playing artwork, repeat button
// off-screen) on the 320x568 screen. Anywhere's virtual-model likely
// spoofs model only, not idiom. Hypothesis: model spoofing alone is
// enough for tablet streaming rules, and phone idiom keeps phone UI.
// Does NOT touch screen size, network, or login behavior.

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <substrate.h>
#import <dlfcn.h>
#import <string.h>
#import <errno.h>
#import <sys/utsname.h>
#import <sys/sysctl.h>

static const char *kSpoofMachine = "iPad4,1";

// strcmp is not exported for arm64 in the 9.3 SDK's libsystem tbds; roll our own.
static BOOL strEqual(const char *a, const char *b) {
    while (*a && *b) {
        if (*a != *b) return NO;
        a++; b++;
    }
    return *a == *b;
}

// ---------- UIDevice ----------
static NSString *(*orig_model)(id, SEL);
static NSString *spoof_model(id self, SEL _cmd) { return @"iPad"; }

static NSString *(*orig_localizedModel)(id, SEL);
static NSString *spoof_localizedModel(id self, SEL _cmd) { return @"iPad"; }

#if 0
// DISABLED in v0.3.0: spoofing idiom made Spotify render the iPad UI
// on a 320x568 screen (broken layout, repeat button unreachable).
// Kept for reference / easy re-enable if model-only spoofing turns
// out not to unlock tablet playback rules.
static UIUserInterfaceIdiom (*orig_idiom)(id, SEL);
static UIUserInterfaceIdiom spoof_idiom(id self, SEL _cmd) {
    return UIUserInterfaceIdiomPad;
}
#endif

// Spotify's own UIDevice category (present in 1.8.1 binary strings;
// BDaySpotify hooks this too). Hooked only if it exists at runtime.
static NSString *(*orig_sptHardwareIdentifier)(id, SEL);
static NSString *spoof_sptHardwareIdentifier(id self, SEL _cmd) {
    return @"iPad4,1";
}

#if 0
// DISABLED in v0.3.0 (same reason as userInterfaceIdiom above).
// Selector seen in 1.8.1 strings, owning class unknown; was hooked
// only if UIDevice actually responded to it.
static BOOL (*orig_idiomIsPhone)(id, SEL);
static BOOL spoof_idiomIsPhone(id self, SEL _cmd) { return NO; }
#endif

// ---------- sysctlbyname ----------
static int (*orig_sysctlbyname)(const char *, void *, size_t *, void *, size_t);
static int spoof_sysctlbyname(const char *name, void *oldp, size_t *oldlenp,
                              void *newp, size_t newlen) {
    if (name && newp == NULL &&
        (strEqual(name, "hw.machine") || strEqual(name, "hw.model"))) {
        size_t required = strlen(kSpoofMachine) + 1;
        if (oldp == NULL) {
            if (oldlenp) *oldlenp = required;
            return 0;
        }
        if (oldlenp == NULL) {
            errno = EINVAL;
            return -1;
        }
        if (*oldlenp < required) {
            *oldlenp = required;
            errno = ENOMEM;
            return -1;
        }
        memcpy(oldp, kSpoofMachine, required);
        *oldlenp = required;
        return 0;
    }
    return orig_sysctlbyname(name, oldp, oldlenp, newp, newlen);
}

// ---------- uname ----------
static int (*orig_uname)(struct utsname *);
static int spoof_uname(struct utsname *uts) {
    int ret = orig_uname(uts);
    if (ret == 0 && uts) {
        strlcpy(uts->machine, kSpoofMachine, sizeof(uts->machine));
    }
    return ret;
}

// ---------- MGCopyAnswer (MobileGestalt) ----------
typedef CFTypeRef (*MGCopyAnswer_t)(CFStringRef);
static MGCopyAnswer_t orig_MGCopyAnswer;
static CFTypeRef spoof_MGCopyAnswer(CFStringRef key) {
    if (key) {
        if (CFEqual(key, CFSTR("ProductType"))) {
            return CFRetain(CFSTR("iPad4,1"));
        }
        if (CFEqual(key, CFSTR("DeviceClass"))) {
            return CFRetain(CFSTR("iPad"));
        }
    }
    return orig_MGCopyAnswer(key);
}

__attribute__((constructor))
static void SpofiPadSpoofInit(void) {
    Class deviceClass = objc_getClass("UIDevice");
    if (deviceClass) {
        MSHookMessageEx(deviceClass, @selector(model),
                        (IMP)spoof_model, (IMP *)&orig_model);
        MSHookMessageEx(deviceClass, @selector(localizedModel),
                        (IMP)spoof_localizedModel, (IMP *)&orig_localizedModel);
        // NOTE v0.3.0: userInterfaceIdiom / userInterfaceIdiomIsPhone
        // intentionally NOT hooked (see top comment). Phone idiom is
        // left intact so Spotify renders the phone UI.
        SEL sptSel = NSSelectorFromString(@"spt_hardwareIdentifier");
        if (class_getInstanceMethod(deviceClass, sptSel)) {
            MSHookMessageEx(deviceClass, sptSel,
                            (IMP)spoof_sptHardwareIdentifier,
                            (IMP *)&orig_sptHardwareIdentifier);
        }
    }

    void *sysctlFn = dlsym(RTLD_DEFAULT, "sysctlbyname");
    if (sysctlFn) {
        MSHookFunction(sysctlFn, (void *)spoof_sysctlbyname,
                       (void **)&orig_sysctlbyname);
    }

    void *unameFn = dlsym(RTLD_DEFAULT, "uname");
    if (unameFn) {
        MSHookFunction(unameFn, (void *)spoof_uname, (void **)&orig_uname);
    }

    void *mgHandle = dlopen("/usr/lib/libMobileGestalt.dylib", RTLD_NOW);
    if (mgHandle) {
        void *mgFn = dlsym(mgHandle, "MGCopyAnswer");
        if (mgFn) {
            MSHookFunction(mgFn, (void *)spoof_MGCopyAnswer,
                           (void **)&orig_MGCopyAnswer);
        }
    }

    NSLog(@"[SpofiPadSpoof] loaded v1.0.3: model spoofed as iPad4,1 (idiom left as phone)");
}
