//
//  DMDTaskStore.m
//  demodesk
//

#import "DMDTaskStore.h"
#import "DMDTask.h"

@interface DMDTaskStore ()

@property (nonatomic, strong, readwrite) NSMutableArray<DMDTask *> *tasks;
@property (nonatomic, assign, readwrite) BOOL hasSavedState;
@property (nonatomic, strong) NSString *stateFilePath;

@end

@implementation DMDTaskStore

- (instancetype)init {
    self = [super init];
    if (self) {
        _tasks = [NSMutableArray array];
        _notes = @"";
        [self load];
    }
    return self;
}

#pragma mark - Persistence

- (NSString *)stateFilePath {
    if (!_stateFilePath) {
        NSString *basePath = [NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES) firstObject];
        if (basePath.length == 0) {
            basePath = NSTemporaryDirectory();
        }
        NSString *directory = [basePath stringByAppendingPathComponent:@"demodesk"];
        [[NSFileManager defaultManager] createDirectoryAtPath:directory
                                  withIntermediateDirectories:YES
                                                   attributes:nil
                                                        error:NULL];
        _stateFilePath = [directory stringByAppendingPathComponent:@"state.json"];
    }
    return _stateFilePath;
}

- (void)load {
    NSData *data = [NSData dataWithContentsOfFile:self.stateFilePath];
    if (data.length == 0) {
        return;
    }

    id json = [NSJSONSerialization JSONObjectWithData:data options:0 error:NULL];
    if (![json isKindOfClass:[NSDictionary class]]) {
        return;
    }

    NSDictionary *state = json;
    self.hasSavedState = YES;

    NSString *notes = state[@"notes"];
    if ([notes isKindOfClass:[NSString class]]) {
        self.notes = notes;
    }

    NSArray *taskDictionaries = state[@"tasks"];
    if ([taskDictionaries isKindOfClass:[NSArray class]]) {
        for (NSDictionary *dictionary in taskDictionaries) {
            if (![dictionary isKindOfClass:[NSDictionary class]]) {
                continue;
            }
            DMDTask *task = [[DMDTask alloc] initWithDictionary:dictionary];
            if (task) {
                [self.tasks addObject:task];
            }
        }
    }
}

- (void)save {
    NSMutableArray<NSDictionary<NSString *, id> *> *taskDictionaries = [NSMutableArray arrayWithCapacity:self.tasks.count];
    for (DMDTask *task in self.tasks) {
        [taskDictionaries addObject:[task dictionaryRepresentation]];
    }

    NSDictionary *state = @{
        @"version": @(1),
        @"notes": self.notes ?: @"",
        @"tasks": taskDictionaries,
    };

    NSError *error = nil;
    NSData *data = [NSJSONSerialization dataWithJSONObject:state options:NSJSONWritingPrettyPrinted error:&error];
    if (!data) {
        NSLog(@"Demodesk: failed to encode state: %@", error);
        return;
    }
    if (![data writeToFile:self.stateFilePath options:NSDataWritingAtomic error:&error]) {
        NSLog(@"Demodesk: failed to save state: %@", error);
        return;
    }
    self.hasSavedState = YES;
}

#pragma mark - Tasks

- (void)addTask:(DMDTask *)task {
    [self.tasks addObject:task];
    [self save];
}

- (void)removeTaskAtIndex:(NSInteger)index {
    if (index < 0 || index >= (NSInteger)self.tasks.count) {
        return;
    }
    [self.tasks removeObjectAtIndex:index];
    [self save];
}

@end
