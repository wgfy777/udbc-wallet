
import '../models/moment.dart';

typedef MomentsListener = void Function(Moment? moment);

class MomentsService{

  static List<MomentsListener?> _momentsListeners = [];


  static void addMomentListener(MomentsListener? momentsListener){
    if(_momentsListeners.contains(momentsListener)){
      return;
    }
    _momentsListeners.add(momentsListener);
  }

  static void removeMomentListener(MomentsListener? momentsListener){
    _momentsListeners.remove(momentsListener);
  }

  static void sendMomentNotification(Moment? moment){
    _momentsListeners.forEach((element) {
      if(element != null){
        element(moment);
      }
    });
  }


}