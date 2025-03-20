
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class Recorder{

  final record = AudioRecorder();

  Future<bool?> start() async{
    if (await record.hasPermission()) {
      var dir = await getTemporaryDirectory();
      var targetPath = dir.absolute.path +"/"+DateTime.now().millisecondsSinceEpoch.toString()+".m4a";
      await record.start(const RecordConfig(), path: targetPath);
    }
    return await record.isRecording();
  }

  Future<String?> stop() async{
    return await record.stop();
  }

  void dispose() async{
    record.dispose();
  }




}