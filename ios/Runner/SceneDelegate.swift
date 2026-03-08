import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
    
    override func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        print(connectionOptions)
    }
    
    override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        if let fvc = self.window?.rootViewController as? FlutterViewController,
           let data = URLContexts.first?.url.absoluteString {
            let eventChannel = FlutterEventChannel(name: "com.example.landrop.file_share", binaryMessenger: fvc.binaryMessenger)
            let streamHandler = StreamHandler(eventSink: { events in
                
            }, onCancel: { _ in
                
            })
            eventChannel.setStreamHandler(streamHandler)
            streamHandler.sendEvent(data)
        }
    }

}

class StreamHandler: NSObject, FlutterStreamHandler {
    
    private var eventSink: FlutterEventSink?
    
    init(eventSink: @escaping FlutterEventSink, onCancel: @escaping FlutterReply) {
        self.eventSink = eventSink
        super.init()
    }
    
    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = events
        return nil
    }
    
    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        self.eventSink = nil
        return nil
    }
    
    // 提供一个方法让外部代码可以触发发送事件
    func sendEvent(_ data: String) {
        eventSink?(data)
    }
    
}
