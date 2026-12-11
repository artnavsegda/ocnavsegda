//
//  DMDTaskStore.h
//  demodesk
//

#import <Foundation/Foundation.h>

@class DMDTask;

NS_ASSUME_NONNULL_BEGIN

@interface DMDTaskStore : NSObject

@property (nonatomic, strong, readonly) NSMutableArray<DMDTask *> *tasks;
@property (nonatomic, copy) NSString *notes;
@property (nonatomic, assign, readonly) BOOL hasSavedState;

- (void)addTask:(DMDTask *)task;
- (void)removeTaskAtIndex:(NSInteger)index;
- (void)save;

@end

NS_ASSUME_NONNULL_END
