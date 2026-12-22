#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DeviceStatus : NSObject
@property (nonatomic, copy) NSString *modelCode;
@property (nonatomic, copy) NSString *marketingName;
@property (nonatomic, copy) NSString *osVersion;
@property (nonatomic, assign) BOOL wifiConnected;
@property (nonatomic, copy) NSString *wifiIP;
@property (nonatomic, assign) BOOL tunnelActive;
@property (nonatomic, copy) NSString *tunnelInterface;
@property (nonatomic, copy) NSString *tunnelIP;
@property (nonatomic, assign) double ramUsedMB;
@property (nonatomic, assign) double ramTotalMB;
@property (nonatomic, assign) int cpuCores;
@property (nonatomic, assign) double diskFreeGB;
@property (nonatomic, assign) double diskTotalGB;
@property (nonatomic, assign) long long cacheSizeBytes;
@end

@interface SwissBridge : NSObject
+ (DeviceStatus *)fetchDeviceStatus;
+ (double)runCPUBenchmark;
+ (long long)clearTemporaryCache;
+ (void)saveImageToPhotos:(UIImage *)image;
@end

NS_ASSUME_NONNULL_END
