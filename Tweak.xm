#import <UIKit/UIKit.h>

static NSString * const kWorkerURL = @"https://withered-dust-0ddf.bawagstore.workers.dev";

void showKeyAlert(UIWindow *window);

void verifyKey(NSString *key, UIWindow *window) {
    NSString *hwid = [[[UIDevice currentDevice] identifierForVendor] UUIDString];
    NSString *urlString = [NSString stringWithFormat:@"%@?key=%@&hwid=%@", kWorkerURL, key, hwid];
    NSURL *url = [NSURL URLWithString:urlString];

    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error || !data) {
                showKeyAlert(window);
                return;
            }
            NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            if ([json[@"status"] isEqualToString:@"success"]) {
                [[NSUserDefaults standardUserDefaults] setObject:key forKey:@"SavedLicenseKey"];
                [[NSUserDefaults standardUserDefaults] synchronize];
            } else {
                [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"SavedLicenseKey"];
                showKeyAlert(window);
            }
        });
    }];
    [task resume];
}

void showKeyAlert(UIWindow *window) {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"License Required"
                                                                   message:@"Apni Activation Key enter karein:"
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = @"Bawa-G-Store-XXX";
    }];

    UIAlertAction *submit = [UIAlertAction actionWithTitle:@"Verify" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        NSString *enteredKey = alert.textFields.firstObject.text;
        if (enteredKey.length > 0) {
            verifyKey(enteredKey, window);
        } else {
            showKeyAlert(window);
        }
    }];

    [alert addAction:submit];
    UIViewController *rootVC = window.rootViewController;
    while (rootVC.presentedViewController) {
        rootVC = rootVC.presentedViewController;
    }
    [rootVC presentViewController:alert animated:YES completion:nil];
}

%hook UIWindow
- (void)makeKeyAndVisible {
    %orig;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            NSString *savedKey = [[NSUserDefaults standardUserDefaults] stringForKey:@"SavedLicenseKey"];
            if (savedKey.length > 0) {
                verifyKey(savedKey, self);
            } else {
                showKeyAlert(self);
            }
        });
    });
}
%end
