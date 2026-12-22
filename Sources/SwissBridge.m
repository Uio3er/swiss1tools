#import "SwissBridge.h"
#import "NetCore.h"
#import <sys/sysctl.h>

@implementation DeviceStatus
@end

@implementation SwissBridge

+ (NSString *)hardwareModelCode {
    size_t size = 0;
    sysctlbyname("hw.machine", NULL, &size, NULL, 0);
    if (size == 0) return @"iPhone";
    char *machine = (char *)malloc(size);
    if (!machine) return @"iPhone";
    sysctlbyname("hw.machine", machine, &size, NULL, 0);
    NSString *code = [NSString stringWithUTF8String:machine];
    free(machine);
    return code ?: @"iPhone";
}

+ (NSString *)resolveMarketingName:(NSString *)code {
    NSDictionary<NSString *, NSString *> *map = @{
        @"iPhone12,1": @"iPhone 11",
        @"iPhone12,3": @"iPhone 11 Pro",
        @"iPhone12,5": @"iPhone 11 Pro Max",
        @"iPhone13,2": @"iPhone 12",
        @"iPhone14,5": @"iPhone 13",
        @"iPhone14,7": @"iPhone 14",
        @"iPhone15,4": @"iPhone 15",
        @"iPhone16,1": @"iPhone 15 Pro",
        @"iPhone17,1": @"iPhone 16 Pro",
        @"iPhone17,2": @"iPhone 16 Pro Max",
        @"iPhone17,3": @"iPhone 16",
        @"iPhone17,4": @"iPhone 16 Plus"
    };
    return map[code] ?: code;
}

+ (long long)calculateDirectorySize:(NSURL *)directoryURL {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSDirectoryEnumerator *enumerator = [fm enumeratorAtURL:directoryURL
                                 includingPropertiesForKeys:@[NSURLFileSizeKey]
                                                    options:0
                                               errorHandler:nil];
    long long totalSize = 0;
    for (NSURL *fileURL in enumerator) {
        NSNumber *fileSize = nil;
        [fileURL getResourceValue:&fileSize forKey:NSURLFileSizeKey error:nil];
        totalSize += [fileSize longLongValue];
    }
    return totalSize;
}

+ (DeviceStatus *)fetchDeviceStatus {
    CSystemTelemetry raw = collect_c_telemetry();
    DeviceStatus *status = [[DeviceStatus alloc] init];

    NSString *code = [self hardwareModelCode];
    status.modelCode = code;
    status.marketingName = [self resolveMarketingName:code];
    status.osVersion = [[UIDevice currentDevice] systemVersion];

    status.wifiConnected = raw.wifiConnected;
    status.wifiIP = [NSString stringWithUTF8String:raw.wifiIP] ?: @"—";
    status.tunnelActive = raw.tunnelActive;
    status.tunnelInterface = [NSString stringWithUTF8String:raw.tunnelInterface] ?: @"—";
    status.tunnelIP = [NSString stringWithUTF8String:raw.tunnelIP] ?: @"—";

    status.ramUsedMB = raw.ramUsedMB;
    status.ramTotalMB = raw.ramTotalMB;
    status.cpuCores = raw.cpuCores;

    NSURL *homeURL = [NSURL fileURLWithPath:NSHomeDirectory()];
    NSDictionary *vals = [homeURL resourceValuesForKeys:@[NSURLVolumeAvailableCapacityForImportantUsageKey, NSURLVolumeTotalCapacityKey] error:nil];
    long long freeBytes = [vals[NSURLVolumeAvailableCapacityForImportantUsageKey] longLongValue];
    long long totalBytes = [vals[NSURLVolumeTotalCapacityKey] longLongValue];
    status.diskFreeGB = (double)freeBytes / (1024.0 * 1024.0 * 1024.0);
    status.diskTotalGB = (double)totalBytes / (1024.0 * 1024.0 * 1024.0);

    NSURL *tmpURL = [NSURL fileURLWithPath:NSTemporaryDirectory()];
    NSURL *cacheURL = [[NSFileManager defaultManager] URLsForDirectory:NSCachesDirectory inDomains:NSUserDomainMask].firstObject;
    status.cacheSizeBytes = [self calculateDirectorySize:tmpURL] + (cacheURL ? [self calculateDirectorySize:cacheURL] : 0);

    return status;
}

+ (double)runCPUBenchmark {
    return run_c_cpu_stress();
}

+ (long long)clearTemporaryCache {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSURL *tmpURL = [NSURL fileURLWithPath:NSTemporaryDirectory()];
    NSArray<NSURL *> *items = [fm contentsOfDirectoryAtURL:tmpURL includingPropertiesForKeys:nil options:0 error:nil];
    for (NSURL *item in items) {
        [fm removeItemAtURL:item error:nil];
    }
    return [self calculateDirectorySize:tmpURL];
}

+ (void)saveImageToPhotos:(UIImage *)image {
    UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil);
}

@end
