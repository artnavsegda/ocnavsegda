//
//  DMDTask.m
//  demodesk
//

#import "DMDTask.h"

@implementation DMDTask

- (instancetype)initWithTitle:(NSString *)title {
    self = [super init];
    if (self) {
        _title = [title copy];
        _createdAt = [NSDate date];
    }
    return self;
}

- (instancetype)initWithDictionary:(NSDictionary<NSString *, id> *)dictionary {
    NSString *title = dictionary[@"title"];
    if (![title isKindOfClass:[NSString class]] || title.length == 0) {
        return nil;
    }

    self = [super init];
    if (self) {
        _title = [title copy];
        _completed = [dictionary[@"completed"] boolValue];

        NSNumber *timestamp = dictionary[@"createdAt"];
        _createdAt = [timestamp isKindOfClass:[NSNumber class]]
            ? [NSDate dateWithTimeIntervalSince1970:timestamp.doubleValue]
            : [NSDate date];
    }
    return self;
}

- (NSDictionary<NSString *, id> *)dictionaryRepresentation {
    return @{
        @"title": self.title,
        @"completed": @(self.completed),
        @"createdAt": @(self.createdAt.timeIntervalSince1970),
    };
}

@end
