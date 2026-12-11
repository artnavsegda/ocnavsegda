//
//  ViewController.m
//  demo
//
//  Created by Art Navsegda on 11.12.2026.
//

#import "ViewController.h"

static NSInteger DemoAccentIndex = 0;

static UIImage *DemoIconImage(NSString *symbolName, UIColor *color) {
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(30, 30)];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
        UIBezierPath *background = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 30, 30) cornerRadius:8];
        [color setFill];
        [background fill];

        UIImageConfiguration *configuration = [UIImageSymbolConfiguration configurationWithPointSize:15 weight:UIImageSymbolWeightSemibold];
        UIImage *symbol = [UIImage systemImageNamed:symbolName withConfiguration:configuration];
        UIImage *tintedSymbol = [symbol imageWithTintColor:UIColor.whiteColor renderingMode:UIImageRenderingModeAlwaysOriginal];
        CGSize size = tintedSymbol.size;
        [tintedSymbol drawInRect:CGRectMake((30 - size.width) / 2.0, (30 - size.height) / 2.0, size.width, size.height)];
    }];
}

static UIButton *DemoActionButton(NSString *title) {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButtonConfiguration *configuration = [UIButtonConfiguration filledButtonConfiguration];
    configuration.title = title;
    configuration.cornerStyle = UIButtonConfigurationCornerStyleCapsule;
    configuration.contentInsets = NSDirectionalEdgeInsetsMake(10, 18, 10, 18);
    button.configuration = configuration;
    return button;
}

static UIView *DemoMakeCard(void) {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.backgroundColor = UIColor.secondarySystemGroupedBackgroundColor;
    card.layer.cornerRadius = 18;
    card.layer.cornerCurve = kCACornerCurveContinuous;
    return card;
}

static void DemoResizeTableHeader(UITableView *tableView) {
    UIView *header = tableView.tableHeaderView;
    if (header == nil) {
        return;
    }
    CGFloat width = CGRectGetWidth(tableView.bounds);
    CGRect frame = header.frame;
    if (width <= 0 || fabs(frame.size.width - width) < 0.5) {
        return;
    }
    frame.size.width = width;
    header.frame = frame;
    tableView.tableHeaderView = header;
}

#pragma mark - Model

@interface DemoItem : NSObject
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *subtitle;
@property (nonatomic, copy) NSString *symbolName;
@property (nonatomic, strong) UIColor *tintColor;
@property (nonatomic, assign) Class viewControllerClass;
+ (instancetype)itemWithTitle:(NSString *)title subtitle:(NSString *)subtitle symbolName:(NSString *)symbolName tintColor:(UIColor *)tintColor viewControllerClass:(Class)viewControllerClass;
@end

@implementation DemoItem

+ (instancetype)itemWithTitle:(NSString *)title subtitle:(NSString *)subtitle symbolName:(NSString *)symbolName tintColor:(UIColor *)tintColor viewControllerClass:(Class)viewControllerClass {
    DemoItem *item = [[DemoItem alloc] init];
    item.title = title;
    item.subtitle = subtitle;
    item.symbolName = symbolName;
    item.tintColor = tintColor;
    item.viewControllerClass = viewControllerClass;
    return item;
}

@end

@interface DemoTask : NSObject
@property (nonatomic, copy) NSString *title;
@property (nonatomic, assign, getter=isDone) BOOL done;
+ (instancetype)taskWithTitle:(NSString *)title done:(BOOL)done;
@end

@implementation DemoTask

+ (instancetype)taskWithTitle:(NSString *)title done:(BOOL)done {
    DemoTask *task = [[DemoTask alloc] init];
    task.title = title;
    task.done = done;
    return task;
}

@end

#pragma mark - Banner

@interface DemoBannerView : UIView
@property (nonatomic, strong) CAGradientLayer *gradientLayer;
@end

@implementation DemoBannerView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        self.layer.cornerRadius = 22;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.clipsToBounds = YES;

        _gradientLayer = [CAGradientLayer layer];
        _gradientLayer.colors = @[
            (id)[UIColor colorWithRed:0.30 green:0.32 blue:0.85 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.58 green:0.28 blue:0.86 alpha:1.0].CGColor
        ];
        _gradientLayer.startPoint = CGPointMake(0, 0);
        _gradientLayer.endPoint = CGPointMake(1, 1);
        [self.layer insertSublayer:_gradientLayer atIndex:0];

        UILabel *titleLabel = [[UILabel alloc] init];
        titleLabel.text = @"Демо-приложение";
        titleLabel.font = [UIFont systemFontOfSize:22 weight:UIFontWeightBold];
        titleLabel.textColor = UIColor.whiteColor;

        UILabel *subtitleLabel = [[UILabel alloc] init];
        subtitleLabel.text = @"Пять интерактивных экранов на Objective-C и UIKit.";
        subtitleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];
        subtitleLabel.textColor = [UIColor.whiteColor colorWithAlphaComponent:0.85];
        subtitleLabel.numberOfLines = 2;

        UIStackView *textStack = [[UIStackView alloc] initWithArrangedSubviews:@[titleLabel, subtitleLabel]];
        textStack.translatesAutoresizingMaskIntoConstraints = NO;
        textStack.axis = UILayoutConstraintAxisVertical;
        textStack.spacing = 6;
        [self addSubview:textStack];

        UIImageView *iconView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"square.stack.3d.up.fill"]];
        iconView.translatesAutoresizingMaskIntoConstraints = NO;
        iconView.tintColor = [UIColor.whiteColor colorWithAlphaComponent:0.30];
        iconView.contentMode = UIViewContentModeScaleAspectFit;
        [self addSubview:iconView];

        [NSLayoutConstraint activateConstraints:@[
            [textStack.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:20],
            [textStack.topAnchor constraintGreaterThanOrEqualToAnchor:self.topAnchor constant:20],
            [textStack.bottomAnchor constraintLessThanOrEqualToAnchor:self.bottomAnchor constant:-20],
            [textStack.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            [textStack.trailingAnchor constraintLessThanOrEqualToAnchor:iconView.leadingAnchor constant:-12],
            [iconView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-20],
            [iconView.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            [iconView.widthAnchor constraintEqualToConstant:44],
            [iconView.heightAnchor constraintEqualToConstant:44]
        ]];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.gradientLayer.frame = self.bounds;
}

@end

#pragma mark - Animations

@interface AnimationDemoViewController : UIViewController
@property (nonatomic, strong) UIView *ballView;
@property (nonatomic, strong) UIView *pulseView;
@property (nonatomic, strong) UIView *spinView;
@property (nonatomic, strong) UIButton *pulseButton;
@property (nonatomic, assign) BOOL pulsing;
@end

@implementation AnimationDemoViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemGroupedBackgroundColor;

    UIScrollView *scrollView = [[UIScrollView alloc] init];
    scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    scrollView.alwaysBounceVertical = YES;
    [self.view addSubview:scrollView];

    UIStackView *stack = [[UIStackView alloc] init];
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 16;
    [scrollView addSubview:stack];

    [NSLayoutConstraint activateConstraints:@[
        [scrollView.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [scrollView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [scrollView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [scrollView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [stack.topAnchor constraintEqualToAnchor:scrollView.contentLayoutGuide.topAnchor constant:16],
        [stack.leadingAnchor constraintEqualToAnchor:scrollView.contentLayoutGuide.leadingAnchor constant:20],
        [stack.trailingAnchor constraintEqualToAnchor:scrollView.contentLayoutGuide.trailingAnchor constant:-20],
        [stack.bottomAnchor constraintEqualToAnchor:scrollView.contentLayoutGuide.bottomAnchor constant:-24],
        [stack.widthAnchor constraintEqualToAnchor:scrollView.frameLayoutGuide.widthAnchor constant:-40]
    ]];

    UIView *ballStage = [self stageView];
    self.ballView = [[UIView alloc] init];
    self.ballView.translatesAutoresizingMaskIntoConstraints = NO;
    self.ballView.backgroundColor = UIColor.systemBlueColor;
    self.ballView.layer.cornerRadius = 28;
    self.ballView.layer.cornerCurve = kCACornerCurveContinuous;
    [ballStage addSubview:self.ballView];
    [NSLayoutConstraint activateConstraints:@[
        [self.ballView.centerXAnchor constraintEqualToAnchor:ballStage.centerXAnchor],
        [self.ballView.centerYAnchor constraintEqualToAnchor:ballStage.centerYAnchor],
        [self.ballView.widthAnchor constraintEqualToConstant:56],
        [self.ballView.heightAnchor constraintEqualToConstant:56]
    ]];
    [stack addArrangedSubview:[self cardWithTitle:@"Отскок" stage:ballStage actionTitle:@"Запустить" action:@selector(bounceBall)]];

    UIView *pulseStage = [self stageView];
    self.pulseView = [[UIView alloc] init];
    self.pulseView.translatesAutoresizingMaskIntoConstraints = NO;
    self.pulseView.backgroundColor = [UIColor.systemPinkColor colorWithAlphaComponent:0.15];
    self.pulseView.layer.cornerRadius = 32;
    self.pulseView.layer.borderWidth = 4;
    self.pulseView.layer.borderColor = UIColor.systemPinkColor.CGColor;
    [pulseStage addSubview:self.pulseView];
    [NSLayoutConstraint activateConstraints:@[
        [self.pulseView.centerXAnchor constraintEqualToAnchor:pulseStage.centerXAnchor],
        [self.pulseView.centerYAnchor constraintEqualToAnchor:pulseStage.centerYAnchor],
        [self.pulseView.widthAnchor constraintEqualToConstant:64],
        [self.pulseView.heightAnchor constraintEqualToConstant:64]
    ]];
    self.pulseButton = DemoActionButton(@"Пульсировать");
    [self.pulseButton addTarget:self action:@selector(togglePulse:) forControlEvents:UIControlEventTouchUpInside];
    [stack addArrangedSubview:[self cardWithTitle:@"Пульс" stage:pulseStage button:self.pulseButton]];

    UIView *spinStage = [self stageView];
    self.spinView = [[UIView alloc] init];
    self.spinView.translatesAutoresizingMaskIntoConstraints = NO;
    self.spinView.backgroundColor = UIColor.systemOrangeColor;
    self.spinView.layer.cornerRadius = 14;
    self.spinView.layer.cornerCurve = kCACornerCurveContinuous;
    [spinStage addSubview:self.spinView];
    [NSLayoutConstraint activateConstraints:@[
        [self.spinView.centerXAnchor constraintEqualToAnchor:spinStage.centerXAnchor],
        [self.spinView.centerYAnchor constraintEqualToAnchor:spinStage.centerYAnchor],
        [self.spinView.widthAnchor constraintEqualToConstant:56],
        [self.spinView.heightAnchor constraintEqualToConstant:56]
    ]];
    [stack addArrangedSubview:[self cardWithTitle:@"Вращение" stage:spinStage actionTitle:@"Повернуть" action:@selector(spinSquare)]];
}

- (UIView *)stageView {
    UIView *stage = [[UIView alloc] init];
    stage.backgroundColor = UIColor.tertiarySystemFillColor;
    stage.layer.cornerRadius = 14;
    stage.layer.cornerCurve = kCACornerCurveContinuous;
    return stage;
}

- (UIView *)cardWithTitle:(NSString *)title stage:(UIView *)stage actionTitle:(NSString *)actionTitle action:(SEL)action {
    UIButton *button = DemoActionButton(actionTitle);
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return [self cardWithTitle:title stage:stage button:button];
}

- (UIView *)cardWithTitle:(NSString *)title stage:(UIView *)stage button:(UIButton *)button {
    UIView *card = DemoMakeCard();

    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = title;
    titleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];

    UIStackView *content = [[UIStackView alloc] initWithArrangedSubviews:@[titleLabel, stage, button]];
    content.translatesAutoresizingMaskIntoConstraints = NO;
    content.axis = UILayoutConstraintAxisVertical;
    content.spacing = 14;
    [card addSubview:content];

    [NSLayoutConstraint activateConstraints:@[
        [content.topAnchor constraintEqualToAnchor:card.topAnchor constant:20],
        [content.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:20],
        [content.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-20],
        [content.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-20],
        [stage.heightAnchor constraintEqualToConstant:150],
        [button.heightAnchor constraintGreaterThanOrEqualToConstant:44]
    ]];
    return card;
}

- (void)bounceBall {
    [self.ballView.layer removeAllAnimations];
    self.ballView.transform = CGAffineTransformIdentity;
    __weak typeof(self) weakSelf = self;
    [UIView animateWithDuration:0.45 delay:0 options:UIViewAnimationOptionCurveEaseOut animations:^{
        weakSelf.ballView.transform = CGAffineTransformMakeTranslation(0, -45);
    } completion:^(BOOL finished) {
        [UIView animateWithDuration:0.65 delay:0 usingSpringWithDamping:0.45 initialSpringVelocity:0.1 options:UIViewAnimationOptionAllowUserInteraction animations:^{
            weakSelf.ballView.transform = CGAffineTransformIdentity;
        } completion:nil];
    }];
}

- (void)togglePulse:(UIButton *)sender {
    self.pulsing = !self.pulsing;
    UIButtonConfiguration *configuration = sender.configuration;
    configuration.title = self.pulsing ? @"Остановить" : @"Пульсировать";
    sender.configuration = configuration;

    if (self.pulsing) {
        self.pulseView.transform = CGAffineTransformIdentity;
        self.pulseView.alpha = 1.0;
        [UIView animateWithDuration:0.9 delay:0 options:UIViewAnimationOptionRepeat | UIViewAnimationOptionAutoreverse | UIViewAnimationOptionAllowUserInteraction animations:^{
            self.pulseView.transform = CGAffineTransformMakeScale(1.3, 1.3);
            self.pulseView.alpha = 0.4;
        } completion:nil];
    } else {
        [self.pulseView.layer removeAllAnimations];
        [UIView performWithoutAnimation:^{
            self.pulseView.transform = CGAffineTransformIdentity;
            self.pulseView.alpha = 1.0;
        }];
    }
}

- (void)spinSquare {
    [UIView animateWithDuration:0.7 delay:0 usingSpringWithDamping:0.7 initialSpringVelocity:0.4 options:UIViewAnimationOptionAllowUserInteraction animations:^{
        self.spinView.transform = CGAffineTransformRotate(self.spinView.transform, M_PI_2);
    } completion:nil];
}

@end

#pragma mark - Counter

@interface CounterDemoViewController : UIViewController
@property (nonatomic, assign) NSInteger count;
@property (nonatomic, strong) UILabel *countLabel;
@end

@implementation CounterDemoViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemGroupedBackgroundColor;

    UIView *card = DemoMakeCard();
    [self.view addSubview:card];

    UILabel *captionLabel = [[UILabel alloc] init];
    captionLabel.text = @"Текущее значение";
    captionLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];
    captionLabel.textColor = UIColor.secondaryLabelColor;
    captionLabel.textAlignment = NSTextAlignmentCenter;

    self.countLabel = [[UILabel alloc] init];
    self.countLabel.text = @"0";
    self.countLabel.textAlignment = NSTextAlignmentCenter;
    UIFont *baseFont = [UIFont systemFontOfSize:72 weight:UIFontWeightBold];
    UIFontDescriptor *roundedDescriptor = [baseFont.fontDescriptor fontDescriptorWithDesign:UIFontDescriptorSystemDesignRounded];
    self.countLabel.font = roundedDescriptor ? [UIFont fontWithDescriptor:roundedDescriptor size:72] : baseFont;

    UIButton *minusButton = [self roundButtonWithSymbol:@"minus" background:UIColor.tertiarySystemFillColor foreground:UIColor.labelColor];
    [minusButton addTarget:self action:@selector(decrement) forControlEvents:UIControlEventTouchUpInside];

    UIButton *plusButton = [self roundButtonWithSymbol:@"plus" background:UIColor.systemBlueColor foreground:UIColor.whiteColor];
    [plusButton addTarget:self action:@selector(increment) forControlEvents:UIControlEventTouchUpInside];

    UIStackView *buttonRow = [[UIStackView alloc] initWithArrangedSubviews:@[minusButton, plusButton]];
    buttonRow.axis = UILayoutConstraintAxisHorizontal;
    buttonRow.spacing = 28;
    buttonRow.alignment = UIStackViewAlignmentCenter;

    UIButton *resetButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [resetButton setTitle:@"Сбросить" forState:UIControlStateNormal];
    resetButton.titleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    [resetButton addTarget:self action:@selector(resetCount) forControlEvents:UIControlEventTouchUpInside];

    UIStackView *content = [[UIStackView alloc] initWithArrangedSubviews:@[captionLabel, self.countLabel, buttonRow, resetButton]];
    content.translatesAutoresizingMaskIntoConstraints = NO;
    content.axis = UILayoutConstraintAxisVertical;
    content.spacing = 16;
    content.alignment = UIStackViewAlignmentCenter;
    [card addSubview:content];

    [NSLayoutConstraint activateConstraints:@[
        [card.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [card.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],
        [card.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        [content.topAnchor constraintEqualToAnchor:card.topAnchor constant:24],
        [content.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:24],
        [content.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-24],
        [content.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-24]
    ]];
}

- (UIButton *)roundButtonWithSymbol:(NSString *)symbol background:(UIColor *)background foreground:(UIColor *)foreground {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButtonConfiguration *configuration = [UIButtonConfiguration filledButtonConfiguration];
    configuration.image = [UIImage systemImageNamed:symbol];
    configuration.baseBackgroundColor = background;
    configuration.baseForegroundColor = foreground;
    configuration.cornerStyle = UIButtonConfigurationCornerStyleCapsule;
    configuration.contentInsets = NSDirectionalEdgeInsetsMake(0, 0, 0, 0);
    button.configuration = configuration;
    [NSLayoutConstraint activateConstraints:@[
        [button.widthAnchor constraintEqualToConstant:64],
        [button.heightAnchor constraintEqualToConstant:64]
    ]];
    return button;
}

- (void)increment {
    [self changeCountBy:1];
}

- (void)decrement {
    [self changeCountBy:-1];
}

- (void)resetCount {
    self.count = 0;
    [self updateCountLabel];
}

- (void)changeCountBy:(NSInteger)delta {
    self.count = MAX(0, self.count + delta);
    [self updateCountLabel];
    UIImpactFeedbackGenerator *feedback = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [feedback impactOccurred];
}

- (void)updateCountLabel {
    self.countLabel.text = [NSString stringWithFormat:@"%ld", (long)self.count];
    self.countLabel.transform = CGAffineTransformMakeScale(0.85, 0.85);
    self.countLabel.alpha = 0.5;
    [UIView animateWithDuration:0.45 delay:0 usingSpringWithDamping:0.45 initialSpringVelocity:0.8 options:UIViewAnimationOptionAllowUserInteraction animations:^{
        self.countLabel.transform = CGAffineTransformIdentity;
        self.countLabel.alpha = 1.0;
    } completion:nil];
}

@end

#pragma mark - Tasks

@interface TasksDemoViewController : UIViewController <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) UILabel *progressLabel;
@property (nonatomic, strong) NSMutableArray<DemoTask *> *tasks;
@end

@implementation TasksDemoViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemGroupedBackgroundColor;

    self.tasks = [NSMutableArray arrayWithArray:@[
        [DemoTask taskWithTitle:@"Проверить сборку проекта" done:YES],
        [DemoTask taskWithTitle:@"Написать UI-тесты" done:NO],
        [DemoTask taskWithTitle:@"Обновить документацию" done:NO],
        [DemoTask taskWithTitle:@"Отправить демо заказчику" done:YES]
    ]];

    self.progressLabel = [[UILabel alloc] init];
    self.progressLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.progressLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleFootnote];
    self.progressLabel.textColor = UIColor.secondaryLabelColor;
    [self.view addSubview:self.progressLabel];

    self.tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleInsetGrouped];
    self.tableView.translatesAutoresizingMaskIntoConstraints = NO;
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 60;
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"TaskCell"];
    [self.view addSubview:self.tableView];

    [NSLayoutConstraint activateConstraints:@[
        [self.progressLabel.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:8],
        [self.progressLabel.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:36],
        [self.progressLabel.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-36],
        [self.tableView.topAnchor constraintEqualToAnchor:self.progressLabel.bottomAnchor constant:4],
        [self.tableView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.tableView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.tableView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];

    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:self action:@selector(addTask)];
    [self updateProgress];
    [self updateEmptyState];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.tasks.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"TaskCell" forIndexPath:indexPath];
    DemoTask *task = self.tasks[indexPath.row];

    NSMutableAttributedString *text = [[NSMutableAttributedString alloc] initWithString:task.title attributes:@{
        NSFontAttributeName: [UIFont preferredFontForTextStyle:UIFontTextStyleBody],
        NSForegroundColorAttributeName: task.isDone ? UIColor.secondaryLabelColor : UIColor.labelColor
    }];
    if (task.isDone) {
        [text addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlineStyleSingle) range:NSMakeRange(0, text.length)];
    }

    UIListContentConfiguration *content = [UIListContentConfiguration cellConfiguration];
    content.attributedText = text;
    cell.contentConfiguration = content;
    cell.accessoryType = task.isDone ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    cell.tintColor = UIColor.systemGreenColor;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    DemoTask *task = self.tasks[indexPath.row];
    task.done = !task.isDone;
    [tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
    [self updateProgress];
}

- (UISwipeActionsConfiguration *)tableView:(UITableView *)tableView trailingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)indexPath {
    __weak typeof(self) weakSelf = self;
    UIContextualAction *deleteAction = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleDestructive title:@"Удалить" handler:^(UIContextualAction *action, UIView *sourceView, void (^completionHandler)(BOOL)) {
        [weakSelf.tasks removeObjectAtIndex:indexPath.row];
        [weakSelf.tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
        [weakSelf updateProgress];
        [weakSelf updateEmptyState];
        completionHandler(YES);
    }];
    deleteAction.image = [UIImage systemImageNamed:@"trash"];
    return [UISwipeActionsConfiguration configurationWithActions:@[deleteAction]];
}

- (void)addTask {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Новая задача" message:nil preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = @"Что нужно сделать?";
    }];
    __weak typeof(self) weakSelf = self;
    __weak UIAlertController *weakAlert = alert;
    [alert addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Добавить" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        NSString *text = [weakAlert.textFields.firstObject.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (text.length == 0) {
            return;
        }
        [weakSelf.tasks insertObject:[DemoTask taskWithTitle:text done:NO] atIndex:0];
        [weakSelf.tableView insertRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:0 inSection:0]] withRowAnimation:UITableViewRowAnimationAutomatic];
        [weakSelf updateProgress];
        [weakSelf updateEmptyState];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)updateProgress {
    NSUInteger doneCount = 0;
    for (DemoTask *task in self.tasks) {
        if (task.isDone) {
            doneCount++;
        }
    }
    self.progressLabel.text = [NSString stringWithFormat:@"Выполнено %lu из %lu", (unsigned long)doneCount, (unsigned long)self.tasks.count];
}

- (void)updateEmptyState {
    if (self.tasks.count > 0) {
        self.tableView.backgroundView = nil;
        return;
    }

    UIView *container = [[UIView alloc] init];
    UILabel *label = [[UILabel alloc] init];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = @"Пока нет задач.\nДобавьте первую кнопкой «+».";
    label.numberOfLines = 0;
    label.textAlignment = NSTextAlignmentCenter;
    label.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    label.textColor = UIColor.secondaryLabelColor;
    [container addSubview:label];
    [NSLayoutConstraint activateConstraints:@[
        [label.centerXAnchor constraintEqualToAnchor:container.centerXAnchor],
        [label.centerYAnchor constraintEqualToAnchor:container.centerYAnchor],
        [label.leadingAnchor constraintGreaterThanOrEqualToAnchor:container.leadingAnchor constant:24],
        [label.trailingAnchor constraintLessThanOrEqualToAnchor:container.trailingAnchor constant:-24]
    ]];
    self.tableView.backgroundView = container;
}

@end

#pragma mark - Charts

@interface DemoBarChartView : UIView
@property (nonatomic, copy) NSArray<NSNumber *> *values;
@property (nonatomic, copy) NSArray<NSString *> *labels;
@property (nonatomic, strong) NSMutableArray<UIView *> *bars;
@property (nonatomic, strong) NSMutableArray<UILabel *> *axisLabels;
- (void)setData:(NSArray<NSNumber *> *)values labels:(NSArray<NSString *> *)labels animated:(BOOL)animated;
@end

@implementation DemoBarChartView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _bars = [NSMutableArray array];
        _axisLabels = [NSMutableArray array];
        self.backgroundColor = UIColor.clearColor;
    }
    return self;
}

- (void)setData:(NSArray<NSNumber *> *)values labels:(NSArray<NSString *> *)labels animated:(BOOL)animated {
    self.values = values;
    self.labels = labels;

    for (UIView *bar in self.bars) {
        [bar removeFromSuperview];
    }
    for (UILabel *label in self.axisLabels) {
        [label removeFromSuperview];
    }
    [self.bars removeAllObjects];
    [self.axisLabels removeAllObjects];

    for (NSUInteger index = 0; index < values.count; index++) {
        UIView *bar = [[UIView alloc] init];
        bar.backgroundColor = UIColor.systemIndigoColor;
        bar.layer.cornerRadius = 7;
        bar.layer.cornerCurve = kCACornerCurveContinuous;
        bar.layer.maskedCorners = kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner;
        [self addSubview:bar];
        [self.bars addObject:bar];

        UILabel *label = [[UILabel alloc] init];
        label.font = [UIFont preferredFontForTextStyle:UIFontTextStyleCaption2];
        label.textColor = UIColor.secondaryLabelColor;
        label.textAlignment = NSTextAlignmentCenter;
        label.text = index < labels.count ? labels[index] : @"";
        [self addSubview:label];
        [self.axisLabels addObject:label];
    }

    [self setNeedsLayout];
    [self layoutIfNeeded];

    if (animated) {
        for (UIView *bar in self.bars) {
            CGRect frame = bar.frame;
            frame.origin.y += frame.size.height;
            frame.size.height = 0;
            bar.frame = frame;
        }
        [UIView animateWithDuration:0.6 delay:0 usingSpringWithDamping:0.8 initialSpringVelocity:0 options:UIViewAnimationOptionAllowUserInteraction animations:^{
            [self layoutBars];
        } completion:nil];
    }
}

- (void)layoutSubviews {
    [super layoutSubviews];
    [self layoutBars];
}

- (void)layoutBars {
    NSUInteger count = self.bars.count;
    if (count == 0) {
        return;
    }

    CGFloat labelHeight = 18;
    CGFloat spacing = 12;
    CGFloat availableWidth = CGRectGetWidth(self.bounds);
    CGFloat barAreaHeight = CGRectGetHeight(self.bounds) - labelHeight - 8;
    CGFloat columnWidth = (availableWidth - spacing * (CGFloat)(count - 1)) / (CGFloat)count;
    CGFloat barWidth = MIN(28, columnWidth * 0.6);

    NSNumber *maxValue = [self.values valueForKeyPath:@"@max.doubleValue"];
    double maximum = MAX(1.0, maxValue.doubleValue);

    for (NSUInteger index = 0; index < count; index++) {
        CGFloat x = index * (columnWidth + spacing);
        CGFloat ratio = self.values[index].doubleValue / maximum;
        CGFloat height = MAX(6, barAreaHeight * ratio);

        UIView *bar = self.bars[index];
        bar.frame = CGRectMake(x + (columnWidth - barWidth) / 2.0, barAreaHeight - height, barWidth, height);

        UILabel *label = self.axisLabels[index];
        label.frame = CGRectMake(x, barAreaHeight + 8, columnWidth, labelHeight);
    }
}

@end

@interface ChartsDemoViewController : UIViewController
@property (nonatomic, strong) UISegmentedControl *segmentedControl;
@property (nonatomic, strong) DemoBarChartView *chartView;
@property (nonatomic, strong) UILabel *averageLabel;
@end

@implementation ChartsDemoViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemGroupedBackgroundColor;

    self.segmentedControl = [[UISegmentedControl alloc] initWithItems:@[@"Неделя", @"Месяц"]];
    self.segmentedControl.translatesAutoresizingMaskIntoConstraints = NO;
    self.segmentedControl.selectedSegmentIndex = 0;
    [self.segmentedControl addTarget:self action:@selector(segmentChanged:) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:self.segmentedControl];

    UIView *card = DemoMakeCard();
    [self.view addSubview:card];

    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = @"Посещения";
    titleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];

    self.averageLabel = [[UILabel alloc] init];
    self.averageLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];
    self.averageLabel.textColor = UIColor.secondaryLabelColor;

    self.chartView = [[DemoBarChartView alloc] init];
    self.chartView.translatesAutoresizingMaskIntoConstraints = NO;

    UIStackView *content = [[UIStackView alloc] initWithArrangedSubviews:@[titleLabel, self.averageLabel, self.chartView]];
    content.translatesAutoresizingMaskIntoConstraints = NO;
    content.axis = UILayoutConstraintAxisVertical;
    content.spacing = 8;
    [card addSubview:content];

    UILabel *noteLabel = [[UILabel alloc] init];
    noteLabel.translatesAutoresizingMaskIntoConstraints = NO;
    noteLabel.text = @"Данные демонстрационные.";
    noteLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleFootnote];
    noteLabel.textColor = UIColor.tertiaryLabelColor;
    [self.view addSubview:noteLabel];

    [NSLayoutConstraint activateConstraints:@[
        [self.segmentedControl.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:12],
        [self.segmentedControl.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [self.segmentedControl.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],
        [card.topAnchor constraintEqualToAnchor:self.segmentedControl.bottomAnchor constant:16],
        [card.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [card.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],
        [content.topAnchor constraintEqualToAnchor:card.topAnchor constant:20],
        [content.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:20],
        [content.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-20],
        [content.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-20],
        [self.chartView.heightAnchor constraintEqualToConstant:220],
        [noteLabel.topAnchor constraintEqualToAnchor:card.bottomAnchor constant:12],
        [noteLabel.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor]
    ]];

    [self loadDataForSegment:0 animated:NO];
}

- (void)segmentChanged:(UISegmentedControl *)sender {
    [self loadDataForSegment:sender.selectedSegmentIndex animated:YES];
}

- (void)loadDataForSegment:(NSInteger)segment animated:(BOOL)animated {
    NSArray<NSNumber *> *values;
    NSArray<NSString *> *labels;
    if (segment == 0) {
        values = @[@42, @68, @35, @84, @58, @92, @74];
        labels = @[@"Пн", @"Вт", @"Ср", @"Чт", @"Пт", @"Сб", @"Вс"];
    } else {
        values = @[@65, @48, @78, @56];
        labels = @[@"Нед 1", @"Нед 2", @"Нед 3", @"Нед 4"];
    }

    [self.chartView setData:values labels:labels animated:animated];

    double sum = 0;
    for (NSNumber *value in values) {
        sum += value.doubleValue;
    }
    self.averageLabel.text = [NSString stringWithFormat:@"Среднее: %.0f посещений", sum / (double)values.count];
}

@end

#pragma mark - Settings

@interface AccentSettingsCell : UITableViewCell
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UISegmentedControl *segments;
@end

@implementation AccentSettingsCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;

        _titleLabel = [[UILabel alloc] init];
        _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _titleLabel.text = @"Акцент";
        _titleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
        [self.contentView addSubview:_titleLabel];

        _segments = [[UISegmentedControl alloc] initWithItems:@[@"Синий", @"Зелёный", @"Оранжевый"]];
        _segments.translatesAutoresizingMaskIntoConstraints = NO;
        [self.contentView addSubview:_segments];

        [NSLayoutConstraint activateConstraints:@[
            [_titleLabel.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:12],
            [_titleLabel.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:20],
            [_titleLabel.trailingAnchor constraintLessThanOrEqualToAnchor:self.contentView.trailingAnchor constant:-20],
            [_segments.topAnchor constraintEqualToAnchor:_titleLabel.bottomAnchor constant:8],
            [_segments.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
            [_segments.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],
            [_segments.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-12]
        ]];
    }
    return self;
}

@end

@interface SettingsDemoViewController : UIViewController <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, assign) BOOL notificationsEnabled;
@property (nonatomic, assign) BOOL soundEnabled;
@end

@implementation SettingsDemoViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemGroupedBackgroundColor;
    self.notificationsEnabled = YES;
    self.soundEnabled = YES;

    self.tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleInsetGrouped];
    self.tableView.translatesAutoresizingMaskIntoConstraints = NO;
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 52;
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"SettingsCell"];
    [self.tableView registerClass:[AccentSettingsCell class] forCellReuseIdentifier:@"AccentCell"];
    [self.view addSubview:self.tableView];

    [NSLayoutConstraint activateConstraints:@[
        [self.tableView.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [self.tableView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.tableView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.tableView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.tableView reloadData];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 3;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 2;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    switch (section) {
        case 0: return @"Оформление";
        case 1: return @"Уведомления";
        default: return @"О приложении";
    }
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    switch (section) {
        case 0: return @"Тёмная тема и акцент применяются ко всему приложению.";
        case 1: return @"Демонстрационные переключатели.";
        default: return @"Учебный проект.";
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"SettingsCell" forIndexPath:indexPath];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.accessoryView = nil;
    cell.accessoryType = UITableViewCellAccessoryNone;

    if (indexPath.section == 0 && indexPath.row == 0) {
        UIListContentConfiguration *content = [UIListContentConfiguration cellConfiguration];
        content.text = @"Тёмная тема";
        cell.contentConfiguration = content;

        UISwitch *toggle = [[UISwitch alloc] init];
        toggle.on = self.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark;
        [toggle addTarget:self action:@selector(darkModeChanged:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = toggle;
        return cell;
    }

    if (indexPath.section == 0 && indexPath.row == 1) {
        AccentSettingsCell *accentCell = [tableView dequeueReusableCellWithIdentifier:@"AccentCell" forIndexPath:indexPath];
        accentCell.segments.selectedSegmentIndex = DemoAccentIndex;
        [accentCell.segments removeTarget:nil action:NULL forControlEvents:UIControlEventAllEvents];
        [accentCell.segments addTarget:self action:@selector(accentChanged:) forControlEvents:UIControlEventValueChanged];
        return accentCell;
    }

    if (indexPath.section == 1) {
        UIListContentConfiguration *content = [UIListContentConfiguration cellConfiguration];
        content.text = indexPath.row == 0 ? @"Push-уведомления" : @"Звук";
        cell.contentConfiguration = content;

        UISwitch *toggle = [[UISwitch alloc] init];
        toggle.on = indexPath.row == 0 ? self.notificationsEnabled : self.soundEnabled;
        [toggle addTarget:self action:indexPath.row == 0 ? @selector(notificationsChanged:) : @selector(soundChanged:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = toggle;
        return cell;
    }

    UIListContentConfiguration *content = [UIListContentConfiguration valueCellConfiguration];
    content.text = indexPath.row == 0 ? @"Версия" : @"Технологии";
    content.secondaryText = indexPath.row == 0 ? @"1.0" : @"Objective-C";
    cell.contentConfiguration = content;
    return cell;
}

- (void)darkModeChanged:(UISwitch *)sender {
    self.view.window.overrideUserInterfaceStyle = sender.isOn ? UIUserInterfaceStyleDark : UIUserInterfaceStyleLight;
}

- (void)accentChanged:(UISegmentedControl *)sender {
    DemoAccentIndex = sender.selectedSegmentIndex;
    NSArray<UIColor *> *colors = @[UIColor.systemBlueColor, UIColor.systemGreenColor, UIColor.systemOrangeColor];
    self.view.window.tintColor = colors[sender.selectedSegmentIndex];
}

- (void)notificationsChanged:(UISwitch *)sender {
    self.notificationsEnabled = sender.isOn;
}

- (void)soundChanged:(UISwitch *)sender {
    self.soundEnabled = sender.isOn;
}

@end

#pragma mark - Menu

@interface DemoMenuViewController : UIViewController <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) NSArray<DemoItem *> *items;
@end

@implementation DemoMenuViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Демо";
    self.view.backgroundColor = UIColor.systemGroupedBackgroundColor;

    self.items = @[
        [DemoItem itemWithTitle:@"Анимации" subtitle:@"Пружины, пульс и вращение" symbolName:@"sparkles" tintColor:UIColor.systemOrangeColor viewControllerClass:[AnimationDemoViewController class]],
        [DemoItem itemWithTitle:@"Счётчик" subtitle:@"Интерактивный счётчик с анимацией" symbolName:@"plus.forwardslash.minus" tintColor:UIColor.systemBlueColor viewControllerClass:[CounterDemoViewController class]],
        [DemoItem itemWithTitle:@"Задачи" subtitle:@"Список задач со свайпами" symbolName:@"checkmark.circle" tintColor:UIColor.systemGreenColor viewControllerClass:[TasksDemoViewController class]],
        [DemoItem itemWithTitle:@"Графики" subtitle:@"Столбчатая диаграмма с анимацией" symbolName:@"chart.bar.fill" tintColor:UIColor.systemPurpleColor viewControllerClass:[ChartsDemoViewController class]],
        [DemoItem itemWithTitle:@"Настройки" subtitle:@"Тёмная тема и акцентный цвет" symbolName:@"gearshape.fill" tintColor:UIColor.systemGrayColor viewControllerClass:[SettingsDemoViewController class]]
    ];

    self.tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleInsetGrouped];
    self.tableView.translatesAutoresizingMaskIntoConstraints = NO;
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 68;
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"DemoCell"];
    [self.view addSubview:self.tableView];

    UIView *headerContainer = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 172)];
    DemoBannerView *banner = [[DemoBannerView alloc] init];
    [headerContainer addSubview:banner];
    [NSLayoutConstraint activateConstraints:@[
        [banner.topAnchor constraintEqualToAnchor:headerContainer.topAnchor constant:8],
        [banner.leadingAnchor constraintEqualToAnchor:headerContainer.leadingAnchor constant:20],
        [banner.trailingAnchor constraintEqualToAnchor:headerContainer.trailingAnchor constant:-20],
        [banner.bottomAnchor constraintEqualToAnchor:headerContainer.bottomAnchor constant:-16]
    ]];
    self.tableView.tableHeaderView = headerContainer;

    [NSLayoutConstraint activateConstraints:@[
        [self.tableView.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [self.tableView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.tableView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.tableView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    DemoResizeTableHeader(self.tableView);
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.items.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return @"Нажмите на экран, чтобы открыть демонстрацию.";
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"DemoCell" forIndexPath:indexPath];
    DemoItem *item = self.items[indexPath.row];

    UIListContentConfiguration *content = [UIListContentConfiguration subtitleCellConfiguration];
    content.text = item.title;
    content.secondaryText = item.subtitle;
    content.image = DemoIconImage(item.symbolName, item.tintColor);
    content.textProperties.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    content.secondaryTextProperties.color = UIColor.secondaryLabelColor;
    cell.contentConfiguration = content;
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    DemoItem *item = self.items[indexPath.row];
    UIViewController *viewController = [[item.viewControllerClass alloc] init];
    viewController.title = item.title;
    [self.navigationController pushViewController:viewController animated:YES];
}

@end

#pragma mark - Root

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    DemoMenuViewController *menuViewController = [[DemoMenuViewController alloc] init];
    UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:menuViewController];
    navigationController.navigationBar.prefersLargeTitles = YES;
    navigationController.view.translatesAutoresizingMaskIntoConstraints = NO;

    [self addChildViewController:navigationController];
    [self.view addSubview:navigationController.view];
    [NSLayoutConstraint activateConstraints:@[
        [navigationController.view.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [navigationController.view.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [navigationController.view.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [navigationController.view.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
    [navigationController didMoveToParentViewController:self];
}

@end
