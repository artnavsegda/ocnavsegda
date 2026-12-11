//
//  AppDelegate.m
//  demodesk
//
//  Created by Art Navsegda on 11.12.2026.
//

#import "AppDelegate.h"
#import "DMDTask.h"
#import "DMDTaskStore.h"

@interface AppDelegate () <NSTableViewDataSource, NSTableViewDelegate, NSTextViewDelegate>

@property (strong) IBOutlet NSWindow *window;

@property (weak) IBOutlet NSTableView *taskTableView;
@property (weak) IBOutlet NSTextField *taskInputField;
@property (weak) IBOutlet NSTextField *taskCountLabel;
@property (weak) IBOutlet NSTextField *clockLabel;
@property (weak) IBOutlet NSTextField *dateLabel;
@property (weak) IBOutlet NSTextView *notesTextView;
@property (weak) IBOutlet NSTextField *notesStatusLabel;

@property (nonatomic, strong) DMDTaskStore *store;
@property (nonatomic, strong) NSTimer *clockTimer;
@property (nonatomic, strong) NSTimer *notesSaveTimer;
@property (nonatomic, strong) NSDateFormatter *timeFormatter;
@property (nonatomic, strong) NSDateFormatter *dateFormatter;

@end

@implementation AppDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
    self.store = [[DMDTaskStore alloc] init];
    if (!self.store.hasSavedState) {
        [self seedFirstLaunchContent];
    }

    [self configureInterface];
    [self.taskTableView reloadData];
    [self updateTaskCount];
    self.notesTextView.string = self.store.notes;
    [self startClock];
}

- (void)applicationWillTerminate:(NSNotification *)aNotification {
    [self.notesSaveTimer invalidate];
    self.store.notes = self.notesTextView.string;
    [self.store save];
}

- (BOOL)applicationSupportsSecureRestorableState:(NSApplication *)app {
    return YES;
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender {
    return YES;
}

#pragma mark - Setup

- (void)seedFirstLaunchContent {
    NSArray<NSString *> *welcomeTasks = @[
        @"Click the checkbox to complete a task",
        @"Press Return in the field below to add a task",
        @"Your notes on the right are saved automatically",
    ];
    for (NSString *title in welcomeTasks) {
        [self.store addTask:[[DMDTask alloc] initWithTitle:title]];
    }

    self.store.notes = @"Welcome to Demodesk.\n\nThis scratchpad saves automatically. Your tasks are stored in Application Support.";
    [self.store save];
}

- (void)configureInterface {
    self.window.title = @"Demodesk";
    self.window.contentMinSize = NSMakeSize(680, 460);

    self.clockLabel.font = [NSFont monospacedDigitSystemFontOfSize:24 weight:NSFontWeightLight];
    self.dateLabel.font = [NSFont systemFontOfSize:11];
    self.dateLabel.textColor = [NSColor secondaryLabelColor];
    self.taskCountLabel.font = [NSFont systemFontOfSize:11];
    self.taskCountLabel.textColor = [NSColor secondaryLabelColor];
    self.notesStatusLabel.font = [NSFont systemFontOfSize:11];
    self.notesStatusLabel.textColor = [NSColor secondaryLabelColor];

    self.taskTableView.target = self;
    self.taskTableView.doubleAction = @selector(toggleSelectedTask:);

    self.notesTextView.font = [NSFont systemFontOfSize:13];
    self.notesTextView.textContainerInset = NSMakeSize(8, 8);
}

- (void)startClock {
    [self updateClock:nil];

    __weak typeof(self) weakSelf = self;
    self.clockTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer *timer) {
        [weakSelf updateClock:timer];
    }];
}

- (void)updateClock:(NSTimer *)timer {
    NSDate *now = [NSDate date];
    self.clockLabel.stringValue = [self.timeFormatter stringFromDate:now];
    self.dateLabel.stringValue = [self.dateFormatter stringFromDate:now];
}

- (NSDateFormatter *)timeFormatter {
    if (!_timeFormatter) {
        _timeFormatter = [[NSDateFormatter alloc] init];
        _timeFormatter.dateStyle = NSDateFormatterNoStyle;
        _timeFormatter.timeStyle = NSDateFormatterMediumStyle;
    }
    return _timeFormatter;
}

- (NSDateFormatter *)dateFormatter {
    if (!_dateFormatter) {
        _dateFormatter = [[NSDateFormatter alloc] init];
        _dateFormatter.dateStyle = NSDateFormatterMediumStyle;
        _dateFormatter.timeStyle = NSDateFormatterNoStyle;
    }
    return _dateFormatter;
}

#pragma mark - Tasks

- (IBAction)addTask:(id)sender {
    NSString *title = [self.taskInputField.stringValue stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (title.length == 0) {
        NSBeep();
        return;
    }

    [self.store addTask:[[DMDTask alloc] initWithTitle:title]];
    self.taskInputField.stringValue = @"";

    [self.taskTableView reloadData];
    NSInteger lastRow = (NSInteger)self.store.tasks.count - 1;
    [self.taskTableView selectRowIndexes:[NSIndexSet indexSetWithIndex:lastRow] byExtendingSelection:NO];
    [self.taskTableView scrollRowToVisible:lastRow];

    [self updateTaskCount];
    [self.window makeFirstResponder:self.taskInputField];
}

- (IBAction)removeTask:(id)sender {
    NSInteger row = self.taskTableView.selectedRow;
    if (row < 0) {
        NSBeep();
        return;
    }

    [self.store removeTaskAtIndex:row];
    [self.taskTableView reloadData];
    [self updateTaskCount];
}

- (IBAction)newTask:(id)sender {
    [self.window makeFirstResponder:self.taskInputField];
}

- (void)taskCheckboxClicked:(NSButton *)sender {
    NSInteger row = [self.taskTableView rowForView:sender];
    if (row < 0) {
        return;
    }

    DMDTask *task = self.store.tasks[row];
    task.completed = sender.state == NSControlStateValueOn;
    [self.store save];

    [self.taskTableView reloadData];
    [self updateTaskCount];
}

- (void)toggleSelectedTask:(id)sender {
    NSInteger row = self.taskTableView.clickedRow >= 0 ? self.taskTableView.clickedRow : self.taskTableView.selectedRow;
    if (row < 0) {
        return;
    }

    DMDTask *task = self.store.tasks[row];
    task.completed = !task.completed;
    [self.store save];

    [self.taskTableView reloadData];
    [self updateTaskCount];
}

- (void)updateTaskCount {
    NSInteger total = (NSInteger)self.store.tasks.count;
    NSInteger done = 0;
    for (DMDTask *task in self.store.tasks) {
        if (task.completed) {
            done++;
        }
    }

    if (total == 0) {
        self.taskCountLabel.stringValue = @"No tasks";
    } else {
        self.taskCountLabel.stringValue = [NSString stringWithFormat:@"%ld open, %ld done", (long)(total - done), (long)done];
    }
}

#pragma mark - NSTableViewDataSource

- (NSInteger)numberOfRowsInTableView:(NSTableView *)tableView {
    return (NSInteger)self.store.tasks.count;
}

#pragma mark - NSTableViewDelegate

- (NSView *)tableView:(NSTableView *)tableView viewForTableColumn:(NSTableColumn *)tableColumn row:(NSInteger)row {
    static NSUserInterfaceItemIdentifier const TaskCellIdentifier = @"TaskCell";
    static NSInteger const CheckboxTag = 1;
    static NSInteger const TitleTag = 2;

    NSTableCellView *cellView = [tableView makeViewWithIdentifier:TaskCellIdentifier owner:self];
    if (!cellView) {
        cellView = [[NSTableCellView alloc] initWithFrame:NSMakeRect(0, 0, tableView.bounds.size.width, tableView.rowHeight)];
        cellView.identifier = TaskCellIdentifier;

        NSButton *checkbox = [NSButton checkboxWithTitle:@"" target:self action:@selector(taskCheckboxClicked:)];
        checkbox.frame = NSMakeRect(6, 6, 20, 20);
        checkbox.autoresizingMask = NSViewMaxXMargin;
        checkbox.tag = CheckboxTag;
        [cellView addSubview:checkbox];

        NSTextField *titleField = [NSTextField labelWithString:@""];
        titleField.frame = NSMakeRect(34, 5, cellView.bounds.size.width - 42, 20);
        titleField.autoresizingMask = NSViewWidthSizable;
        titleField.tag = TitleTag;
        [cellView addSubview:titleField];
        cellView.textField = titleField;
    }

    DMDTask *task = self.store.tasks[row];
    NSButton *checkbox = (NSButton *)[cellView viewWithTag:CheckboxTag];
    checkbox.state = task.completed ? NSControlStateValueOn : NSControlStateValueOff;

    NSTextField *titleField = (NSTextField *)cellView.textField;
    titleField.attributedStringValue = [self attributedTitleForTask:task];

    return cellView;
}

- (NSAttributedString *)attributedTitleForTask:(DMDTask *)task {
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.lineBreakMode = NSLineBreakByTruncatingTail;

    NSDictionary<NSAttributedStringKey, id> *attributes = @{
        NSFontAttributeName: [NSFont systemFontOfSize:13],
        NSForegroundColorAttributeName: task.completed ? [NSColor secondaryLabelColor] : [NSColor labelColor],
        NSStrikethroughStyleAttributeName: task.completed ? @(NSUnderlineStyleSingle) : @(0),
        NSParagraphStyleAttributeName: paragraphStyle,
    };
    return [[NSAttributedString alloc] initWithString:task.title attributes:attributes];
}

#pragma mark - NSTextViewDelegate

- (void)textDidChange:(NSNotification *)notification {
    if (notification.object != self.notesTextView) {
        return;
    }

    self.notesStatusLabel.stringValue = @"Saving…";
    [self.notesSaveTimer invalidate];

    __weak typeof(self) weakSelf = self;
    self.notesSaveTimer = [NSTimer scheduledTimerWithTimeInterval:0.5 repeats:NO block:^(NSTimer *timer) {
        [weakSelf saveNotes];
    }];
}

- (void)saveNotes {
    [self.notesSaveTimer invalidate];
    self.notesSaveTimer = nil;

    self.store.notes = self.notesTextView.string;
    [self.store save];

    self.notesStatusLabel.stringValue = [NSString stringWithFormat:@"Saved at %@", [self.timeFormatter stringFromDate:[NSDate date]]];
}

@end
