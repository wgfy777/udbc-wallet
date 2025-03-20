import UIKit
import Flutter
import Firebase
// import flutter_background_service_ios
//import BraintreeDropIn
//import Braintree

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterStreamHandler {
    
    private var eventSink: FlutterEventSink?
    private var imageResult: FlutterResult?
    
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
//        GMSServices.provideAPIKey("AIzaSyC2yYp_mvA5S-aoJn_Q8D88LNwavRjlE6c")
//         SwiftFlutterBackgroundServicePlugin.taskIdentifier = "com.aet.hdwallet"
      

//        window = UIWindow.init(frame: UIScreen.main.bounds)
//        window.backgroundColor = .white
//        let vc = FViewController()
//        window.rootViewController = vc
        
        if #available(iOS 10.0, *) {
          UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
        }
        
        GeneratedPluginRegistrant.register(with: self)


        let rootController : FlutterViewController = window?.rootViewController as! FlutterViewController;
        


        
        // braintree
        let imageChannel = FlutterMethodChannel.init(name: "image_flutter", binaryMessenger: rootController as! FlutterBinaryMessenger);
        imageChannel.setMethodCallHandler({
            (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
            self.imageResult = result
            if (call.method == "createAvatar") {
                let params = call.arguments as! NSDictionary;
                let address = params["address"] as! String;
                let blockies = Blockies(seed:  address, size: 8, scale: 8)
                let image = blockies.createImageString()
                self.imageResult!(image!)
               
            }
        });
//        let braintreeEventChannel = FlutterEventChannel(name: "braintree_event_flutter", binaryMessenger: rootController.binaryMessenger)
//        braintreeEventChannel.setStreamHandler(self)

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    
    
    
    
    
    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        // TODO
        self.eventSink = events;
        return nil;
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        // TODO
        return nil;
    }
   
    
    
}

class FViewController: FlutterViewController{
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let v = view
        v?.backgroundColor = .white
        v?.frame = .zero
        view = makeSecureView()
        view.addSubview(v!)
    }
    ///防截图view
    private func makeSecureView() -> UIView?{
        let tf = UITextField()
        tf.isSecureTextEntry = true
        let fv = tf.subviews.first
        fv?.subviews.forEach{$0.removeFromSuperview()}
        fv?.isUserInteractionEnabled = true
        return fv
    }
}
