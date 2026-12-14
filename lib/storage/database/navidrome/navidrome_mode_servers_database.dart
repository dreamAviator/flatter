import 'package:flatter/main.dart';
import 'package:sqlite3/sqlite3.dart';

class ServersDatabase {
  late Database db;

  Future<void> initialize() async {
    await openDatabase();
    return;
  }

  Future<void> openDatabase() async {
    String path = pathProvider.dataDirectory;//passwort später irgendwie sicher speichern
    path = "$path/navidrome_mode/flatter_navidrome_mode_servers.sqlite";
    db = sqlite3.open(path);
    createTables();
    return;
  }

  void closeDatabase() {
    db.close();
  }

  void createTables() {
    db.execute('''
      CREATE TABLE IF NOT EXISTS servers (
        id INTEGER NOT NULL UNIQUE,
        url TEXT NOT NULL,
        name TEXT NOT NULL,
        username TEXT NOT NULL,
        password TEXT NOT NULL,
        PRIMARY KEY (id AUTOINCREMENT)
      )
    ''');
  }

  void addServer(String name,String url,String username,String password) {
    if (settingsControl.loadSetting('securePasswordStorage') == false) {
      db.execute('''
        INSERT INTO servers (url,name,username,password)
        VALUES
        ('$url','$name','$username','$password')
      ''');
      return;
    }
    db.execute('''
      INSERT INTO servers (url,name,username,password)
      VALUES
      ('$url','$name','$username','password')
    ''');//TODO:password only used if key storage isn't available
    int id = getServers().first['id'];
    cachedSimpleSecureStorage.write("opensubsonic_server_$id", password);
  }

  void deleteServer(int id) {
    db.execute('''
      DELETE FROM servers WHERE id = $id
    ''');
    if (settingsControl.loadSetting('securePasswordStorage') == true) {
      cachedSimpleSecureStorage.delete("opensubsonic_server_$id");
    }
  }

  List<Map> getServers() {
    ResultSet serverInfosMap = db.select('''
      SELECT id,name,url FROM servers ORDER BY id DESC
    ''');//TODO:das macht ein problem
    print(serverInfosMap);
    List<Map> returnList = [];
    for (Map server in serverInfosMap) {
      returnList.add(server);
    }
    return returnList;
  }

  Map getServerInfo(int id) {
    ResultSet result = db.select('''
      SELECT url,username,password,name FROM servers WHERE id = $id
    ''');
    Map resultMap = {};
    for (Map serverMap in result) {
      resultMap.addAll(serverMap);
    }
    if (settingsControl.loadSetting('securePasswordStorage') == true) {
      resultMap['password'] = cachedSimpleSecureStorage.read("opensubsonic_server_$id");
    }
    return resultMap;
  }
}