// SPM umbrella header for KTVHTTPCache.
// This file is used only by Swift Package Manager.
// CocoaPods and framework builds use KTVHTTPCache/KTVHTTPCache.h directly.

#import <Foundation/Foundation.h>

// Public types
#import "../Classes/KTVHCCommon/KTVHCError.h"
#import "../Classes/KTVHCCommon/KTVHCRange.h"
#import "../Classes/KTVHCDataStorage/KTVHCDataReader.h"
#import "../Classes/KTVHCDataStorage/KTVHCDataLoader.h"
#import "../Classes/KTVHCDataStorage/KTVHCDataHLSLoader.h"
#import "../Classes/KTVHCDataStorage/KTVHCDataRequest.h"
#import "../Classes/KTVHCDataStorage/KTVHCDataResponse.h"
#import "../Classes/KTVHCDataStorage/KTVHCDataCacheItem.h"
#import "../Classes/KTVHCDataStorage/KTVHCDataCacheItemZone.h"

// Main class
@interface KTVHTTPCache : NSObject

#pragma mark - HTTP Server

+ (BOOL)proxyStart:(NSError **)error;
+ (void)proxyStop;
+ (void)proxySetPort:(UInt16)port;
+ (BOOL)proxyIsRunning;
+ (BOOL)proxyIsProxyURL:(NSURL *)URL;
+ (NSURL *)proxyURLWithOriginalURL:(NSURL *)URL;
+ (NSURL *)proxyURLWithOriginalURL:(NSURL *)URL bindToLocalhost:(BOOL)bindToLocalhost;
+ (NSURL *)proxyOriginalURLWithURL:(NSURL *)URL;

#pragma mark - Data Storage

+ (NSURL *)cacheCompleteFileURLWithURL:(NSURL *)URL;
+ (KTVHCDataReader *)cacheReaderWithRequest:(KTVHCDataRequest *)request;
+ (KTVHCDataLoader *)cacheLoaderWithRequest:(KTVHCDataRequest *)request;
+ (KTVHCDataHLSLoader *)cacheHLSLoaderWithRequest:(KTVHCDataRequest *)request;
+ (void)cacheSetMaxCacheLength:(long long)maxCacheLength;
+ (long long)cacheMaxCacheLength;
+ (long long)cacheTotalCacheLength;
+ (KTVHCDataCacheItem *)cacheCacheItemWithURL:(NSURL *)URL;
+ (NSArray<KTVHCDataCacheItem *> *)cacheAllCacheItems;
+ (void)cacheDeleteCacheWithURL:(NSURL *)URL;
+ (void)cacheDeleteAllCaches;

#pragma mark - Encode

+ (void)encodeSetURLConverter:(NSURL * (^)(NSURL *URL))URLConverter;

#pragma mark - HLS

+ (void)hlsSetContentHandler:(NSString * (^)(NSString *content))contentHandler;

#pragma mark - Download

+ (void)downloadSetTimeoutInterval:(NSTimeInterval)timeoutInterval;
+ (NSTimeInterval)downloadTimeoutInterval;
+ (void)downloadSetWhitelistHeaderKeys:(NSArray<NSString *> *)whitelistHeaderKeys;
+ (NSArray<NSString *> *)downloadWhitelistHeaderKeys;
+ (void)downloadSetAdditionalHeaders:(NSDictionary<NSString *, NSString *> *)additionalHeaders;
+ (NSDictionary<NSString *, NSString *> *)downloadAdditionalHeaders;
+ (void)downloadSetAcceptableContentTypes:(NSArray<NSString *> *)acceptableContentTypes;
+ (NSArray<NSString *> *)downloadAcceptableContentTypes;
+ (void)downloadSetUnacceptableContentTypeDisposer:(BOOL(^)(NSURL *URL, NSString *contentType))unacceptableContentTypeDisposer;

#pragma mark - Log

+ (void)logAddLog:(NSString *)log;
+ (void)logSetConsoleLogEnable:(BOOL)consoleLogEnable;
+ (BOOL)logConsoleLogEnable;
+ (void)logSetRecordLogEnable:(BOOL)recordLogEnable;
+ (BOOL)logRecordLogEnable;
+ (NSURL *)logRecordLogFileURL;
+ (void)logDeleteRecordLogFile;
+ (NSDictionary<NSURL *, NSError *> *)logErrors;
+ (NSError *)logErrorForURL:(NSURL *)URL;
+ (void)logCleanErrorForURL:(NSURL *)URL;

@end
