// event_bus.dart
import 'package:event_bus/event_bus.dart';

EventBus eventBus = EventBus();

class updateHomeFollowList {
  String message;
  updateHomeFollowList(this.message);
}

class updateHomelikeList {
  String message;
  updateHomelikeList(this.message);
}

class updateNewDapps {
  String message;
  updateNewDapps(this.message);
}

class updateSwitchWalletChat {
  String message;
  updateSwitchWalletChat(this.message);
}

class showChatMeau {
  String message;
  showChatMeau(this.message);
}

class chatUpdateSession {
  String message;
  chatUpdateSession(this.message);
}