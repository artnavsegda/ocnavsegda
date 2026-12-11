#import "ViewController.h"
#import <math.h>

@interface ViewController ()

@property (nonatomic, weak) IBOutlet UILabel *countLabel;
@property (nonatomic, weak) IBOutlet UILabel *stepLabel;
@property (nonatomic, weak) IBOutlet UISlider *stepSlider;

@property (nonatomic) NSInteger count;

@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.countLabel.text = [self stringForCount:self.count];
    [self updateStepLabel];
}

#pragma mark - Actions

- (IBAction)incrementTapped:(id)sender {
    [self applyDelta:[self stepValue]];
}

- (IBAction)decrementTapped:(id)sender {
    [self applyDelta:-[self stepValue]];
}

- (IBAction)resetTapped:(id)sender {
    self.count = 0;
    self.countLabel.text = [self stringForCount:self.count];
}

- (IBAction)stepChanged:(UISlider *)sender {
    [self updateStepLabel];
}

#pragma mark - Helpers

- (NSInteger)stepValue {
    return (NSInteger)lroundf(self.stepSlider.value);
}

- (void)updateStepLabel {
    self.stepLabel.text = [NSString stringWithFormat:@"Step: %ld", (long)[self stepValue]];
}

- (void)applyDelta:(NSInteger)delta {
    self.count += delta;
    self.countLabel.text = [self stringForCount:self.count];

    self.countLabel.transform = CGAffineTransformMakeScale(1.12, 1.12);
    [UIView animateWithDuration:0.15 animations:^{
        self.countLabel.transform = CGAffineTransformIdentity;
    }];
}

- (NSString *)stringForCount:(NSInteger)count {
    return [NSString stringWithFormat:@"%ld", (long)count];
}

@end
