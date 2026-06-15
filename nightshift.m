#import <Foundation/Foundation.h>
#import <objc/message.h>
#import <objc/runtime.h>
#include <stdbool.h>
#include <stdio.h>
#include <string.h>

typedef struct {
    int hour;
    int minute;
} CBBlueLightScheduleTime;

typedef struct {
    CBBlueLightScheduleTime fromTime;
    CBBlueLightScheduleTime toTime;
} CBBlueLightSchedule;

typedef struct {
    bool active;
    bool enabled;
    bool sunSchedulePermitted;
    int mode;
    CBBlueLightSchedule schedule;
    unsigned long long disableFlags;
    bool available;
} CBBlueLightStatus;

static int fail(const char *message) {
    fprintf(stderr, "nightshift: %s\n", message);
    return 1;
}

static void print_usage(FILE *stream) {
    fputs(
        "nightshift - toggle macOS Night Shift from the command line.\n"
        "\n"
        "Usage:\n"
        "  nightshift toggle\n"
        "\n"
        "Commands:\n"
        "  toggle    Turn Night Shift on if it is off, or off if it is on.\n",
        stream
    );
}

static int usage_error(void) {
    print_usage(stderr);
    return 64;
}

int main(int argc, const char *argv[]) {
    if (argc == 2 && (strcmp(argv[1], "--help") == 0 || strcmp(argv[1], "-h") == 0)) {
        print_usage(stdout);
        return 0;
    }

    if (argc != 2 || strcmp(argv[1], "toggle") != 0) {
        return usage_error();
    }

    @autoreleasepool {
        NSBundle *bundle = [NSBundle bundleWithPath:@"/System/Library/PrivateFrameworks/CoreBrightness.framework"];
        if (bundle == nil || ![bundle load]) {
            return fail("failed to load CoreBrightness.framework");
        }

        Class clientClass = NSClassFromString(@"CBBlueLightClient");
        if (clientClass == nil) {
            return fail("CBBlueLightClient is unavailable on this macOS version");
        }

        id client = [[clientClass alloc] init];
        if (client == nil) {
            return fail("failed to create CBBlueLightClient");
        }

        SEL getStatusSelector = NSSelectorFromString(@"getBlueLightStatus:");
        SEL setEnabledSelector = NSSelectorFromString(@"setEnabled:");
        if (![client respondsToSelector:getStatusSelector] || ![client respondsToSelector:setEnabledSelector]) {
            return fail("Night Shift methods are unavailable on this macOS version");
        }

        CBBlueLightStatus status = {0};
        bool gotStatus = ((bool (*)(id, SEL, CBBlueLightStatus *))objc_msgSend)(client, getStatusSelector, &status);
        if (!gotStatus) {
            return fail("failed to read Night Shift status");
        }

        bool nextEnabled = !status.enabled;
        bool changed = ((bool (*)(id, SEL, bool))objc_msgSend)(client, setEnabledSelector, nextEnabled);
        if (!changed) {
            return fail("failed to update Night Shift status");
        }

        printf("Night Shift %s\n", nextEnabled ? "enabled" : "disabled");
    }

    return 0;
}
