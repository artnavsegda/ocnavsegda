//
//  DMDTask.h
//  demodesk
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface DMDTask : NSObject

@property (nonatomic, copy) NSString *title;
@property (nonatomic, assign, getter=isCompleted) BOOL completed;
@property (nonatomic, strong) NSDate *createdAt;

- (instancetype)initWithTitle:(NSString *)title;
- (nullable instancetype)initWithDictionary:(NSDictionary<NSString *, id> *)dictionary;

- (NSDictionary<NSString *, id> *)dictionaryRepresentation;

@end

NS_ASSUME_NONNULL_END
