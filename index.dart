// main.dart
import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(ClassroomCloneApp());
}

class ClassroomCloneApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Classroom Clone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      home: AuthScreen(),
    );
  }
}

/* -------------------------
   Models (in-memory storage)
   ------------------------- */

class AppUser {
  String username; // ใช้เป็น key / login
  String password;
  String displayName;
  String role; // "teacher" or "student"
  String? avatarUrl;

  AppUser({
    required this.username,
    required this.password,
    required this.displayName,
    required this.role,
    this.avatarUrl,
  });
}

class Assignment {
  String id;
  String title;
  DateTime deadline;
  Assignment({required this.id, required this.title, required this.deadline});
}

class ClassroomModel {
  String code;
  String name;
  String teacherUsername;
  List<String> students = [];
  List<Assignment> assignments = [];

  ClassroomModel({
    required this.code,
    required this.name,
    required this.teacherUsername,
  });
}

// Global in-memory DB
final Map<String, AppUser> users = {}; // username -> user
final Map<String, ClassroomModel> classrooms = {}; // classCode -> class

/* -------------------------
   AUTH SCREEN (signup/login)
   ------------------------- */

class AuthScreen extends StatefulWidget {
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _displayNameCtrl = TextEditingController();
  String _role = 'student';
  bool _isLogin = true;

  void _toggleMode() {
    setState(() {
      _isLogin = !_isLogin;
      _usernameCtrl.clear();
      _passwordCtrl.clear();
    });
  }

  void _submit() {
    final u = _usernameCtrl.text.trim();
    final p = _passwordCtrl.text;
    final d = _displayNameCtrl.text.trim();

    if (u.isEmpty || p.isEmpty || (!_isLogin && d.isEmpty)) {
      _showSnack('กรุณากรอกข้อมูลให้ครบ');
      return;
    }

    if (_isLogin) {
      if (users.containsKey(u) && users[u]!.password == p) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen(currentUser: users[u]!)),
        );
      } else {
        _showSnack('ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง');
      }
    } else {
      if (users.containsKey(u)) {
        _showSnack('มีชื่อผู้ใช้นี้แล้ว');
        return;
      }
      // สร้าง user ใหม่
      final newUser = AppUser(
        username: u,
        password: p,
        displayName: d,
        role: _role,
        avatarUrl: null, // ยังไม่มีรูป
      );
      users[u] = newUser;
      _showSnack('สมัครสมาชิกสำเร็จ! โปรดเข้าสู่ระบบ');
      setState(() {
        _isLogin = true;
      });
    }
  }

  void _showSnack(String msg) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isLogin ? 'เข้าสู่ระบบ' : 'สมัครสมาชิก'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: ListView(
          children: [
            SizedBox(height: 6),
            Icon(Icons.school, size: 84, color: Theme.of(context).colorScheme.primary),
            SizedBox(height: 12),
            Text(
              _isLogin ? 'ยินดีต้อนรับกลับ' : 'สร้างบัญชีใหม่',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 18),
            TextField(
              controller: _usernameCtrl,
              decoration: InputDecoration(labelText: 'ชื่อผู้ใช้ (username)'),
            ),
            SizedBox(height: 12),
            TextField(
              controller: _passwordCtrl,
              obscureText: true,
              decoration: InputDecoration(labelText: 'รหัสผ่าน'),
            ),
            if (!_isLogin) ...[
              SizedBox(height: 12),
              TextField(
                controller: _displayNameCtrl,
                decoration: InputDecoration(labelText: 'ชื่อที่แสดง (Display name)'),
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Text('บทบาท: ', style: TextStyle(fontWeight: FontWeight.w600)),
                  SizedBox(width: 8),
                  ChoiceChip(
                    label: Text('นักเรียน'),
                    selected: _role == 'student',
                    onSelected: (_) => setState(() => _role = 'student'),
                  ),
                  SizedBox(width: 8),
                  ChoiceChip(
                    label: Text('ครู'),
                    selected: _role == 'teacher',
                    onSelected: (_) => setState(() => _role = 'teacher'),
                  ),
                ],
              )
            ],
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(_isLogin ? 'เข้าสู่ระบบ' : 'สมัครสมาชิก', style: TextStyle(fontSize: 16)),
              ),
            ),
            TextButton(
              onPressed: _toggleMode,
              child: Text(_isLogin ? 'ยังไม่มีบัญชี? สมัครสมาชิก' : 'มีบัญชีแล้ว? เข้าสู่ระบบ'),
            )
          ],
        ),
      ),
    );
  }
}

/* -------------------------
   HOME SCREEN (Bottom Nav)
   ------------------------- */

class HomeScreen extends StatefulWidget {
  final AppUser currentUser;
  HomeScreen({required this.currentUser});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      ClassesPage(user: widget.currentUser, onUpdate: () => setState(() {})),
      ProfilePage(user: widget.currentUser, onLogout: _logout, onUpdate: () => setState(() {})),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(icon: Icon(Icons.class_), label: 'ห้องเรียน'),
          NavigationDestination(icon: Icon(Icons.person), label: 'โปรไฟล์'),
        ],
      ),
    );
  }

  void _logout() {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AuthScreen()));
  }
}

/* -------------------------
   CLASSES PAGE
   ------------------------- */

class ClassesPage extends StatefulWidget {
  final AppUser user;
  final VoidCallback onUpdate;
  ClassesPage({required this.user, required this.onUpdate});

  @override
  State<ClassesPage> createState() => _ClassesPageState();
}

class _ClassesPageState extends State<ClassesPage> {
  final _classNameCtrl = TextEditingController();
  final _joinCodeCtrl = TextEditingController();

  void _createClass() {
    if (widget.user.role != 'teacher') {
      _showSnack('เฉพาะครูเท่านั้นที่สร้างห้องได้');
      return;
    }
    final name = _classNameCtrl.text.trim();
    if (name.isEmpty) {
      _showSnack('กรุณากรอกชื่อห้องเรียน');
      return;
    }
    final code = (100000 + Random().nextInt(899999)).toString();
    classrooms[code] = ClassroomModel(code: code, name: name, teacherUsername: widget.user.username);
    _classNameCtrl.clear();
    setState(() {});
    widget.onUpdate();
  }

  void _joinClass() {
    final code = _joinCodeCtrl.text.trim();
    if (code.isEmpty) return;
    if (!classrooms.containsKey(code)) {
      _showSnack('ไม่พบรหัสห้อง');
      return;
    }
    final cls = classrooms[code]!;
    if (!cls.students.contains(widget.user.username) && cls.teacherUsername != widget.user.username) {
      cls.students.add(widget.user.username);
      _joinCodeCtrl.clear();
      setState(() {});
      widget.onUpdate();
    } else {
      _showSnack('คุณเป็นสมาชิกของห้องนี้แล้ว');
    }
  }

  List<ClassroomModel> _myClasses() {
    return classrooms.values.where((c) => c.teacherUsername == widget.user.username || c.students.contains(widget.user.username)).toList();
  }

  void _showSnack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final my = _myClasses();
    return Scaffold(
      appBar: AppBar(title: Text('ห้องเรียน')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListView(
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: widget.user.role == 'teacher'
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('สร้างห้องใหม่', style: TextStyle(fontWeight: FontWeight.w600)),
                          SizedBox(height: 8),
                          TextField(controller: _classNameCtrl, decoration: InputDecoration(labelText: 'ชื่อห้องเรียน')),
                          SizedBox(height: 8),
                          ElevatedButton.icon(onPressed: _createClass, icon: Icon(Icons.add), label: Text('สร้างห้อง')),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('เข้าร่วมห้อง', style: TextStyle(fontWeight: FontWeight.w600)),
                          SizedBox(height: 8),
                          TextField(controller: _joinCodeCtrl, decoration: InputDecoration(labelText: 'รหัสห้องเรียน')),
                          SizedBox(height: 8),
                          ElevatedButton.icon(onPressed: _joinClass, icon: Icon(Icons.login), label: Text('เข้าห้อง')),
                          SizedBox(height: 6),
                          Text('หรือขอโค้ดจากครูเพื่อเข้าร่วม'),
                        ],
                      ),
              ),
            ),
            SizedBox(height: 12),
            Text('ห้องของฉัน', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            SizedBox(height: 8),
            if (my.isEmpty)
              Center(child: Padding(padding: const EdgeInsets.all(24.0), child: Text('ยังไม่มีห้องเรียน'))),
            ...my.map((c) {
              final isTeacher = c.teacherUsername == widget.user.username;
              return Card(
                margin: EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo.shade100,
                    child: Text(c.name.isNotEmpty ? c.name[0].toUpperCase() : 'C'),
                  ),
                  title: Text(c.name, style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('โค้ด: ${c.code}  |  ครู: ${c.teacherUsername}'),
                  trailing: isTeacher ? Icon(Icons.manage_accounts) : Icon(Icons.meeting_room),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ClassDetailScreen(classroom: c, currentUser: widget.user)),
                  ).then((_) => setState(() {})),
                ),
              );
            }).toList(),
            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

/* -------------------------
   CLASS DETAIL (Assignments)
   ------------------------- */

class ClassDetailScreen extends StatefulWidget {
  final ClassroomModel classroom;
  final AppUser currentUser;
  ClassDetailScreen({required this.classroom, required this.currentUser});

  @override
  State<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends State<ClassDetailScreen> {
  final _taskTitleCtrl = TextEditingController();

  Future<void> _addAssignment() async {
    if (widget.currentUser.role != 'teacher') {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('เฉพาะครูเท่านั้นที่เพิ่มงานได้')));
      return;
    }
    final title = _taskTitleCtrl.text.trim();
    if (title.isEmpty) {
      _showSnack('กรุณากรอกชื่องาน');
      return;
    }
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(Duration(days: 1)),
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (date == null) return;
    TimeOfDay? time = await showTimePicker(context: context, initialTime: TimeOfDay(hour: 23, minute: 59));
    if (time == null) return;
    final deadline = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    final newAssign = Assignment(id: UniqueKey().toString(), title: title, deadline: deadline);
    setState(() {
      widget.classroom.assignments.add(newAssign);
      _taskTitleCtrl.clear();
    });
  }

  void _deleteAssignment(String id) {
    setState(() {
      widget.classroom.assignments.removeWhere((a) => a.id == id);
    });
  }

  String _fmtDeadline(DateTime d) {
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${d.day}/${d.month}/${d.year} ${hh}:${mm}';
  }

  void _showSnack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final isTeacher = widget.classroom.teacherUsername == widget.currentUser.username;
    return Scaffold(
      appBar: AppBar(title: Text(widget.classroom.name)),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                title: Text('ข้อมูลห้อง'),
                subtitle: Text('ครู: ${widget.classroom.teacherUsername}\nจำนวนนักเรียน: ${widget.classroom.students.length}'),
                trailing: Text('โค้ด: ${widget.classroom.code}', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
            SizedBox(height: 8),
            if (isTeacher)
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(child: TextField(controller: _taskTitleCtrl, decoration: InputDecoration(labelText: 'เพิ่มงานใหม่'))),
                      IconButton(onPressed: _addAssignment, icon: Icon(Icons.add_circle, color: Colors.indigo, size: 30)),
                    ],
                  ),
                ),
              ),
            SizedBox(height: 8),
            Align(alignment: Alignment.centerLeft, child: Text('งานที่มอบหมาย', style: TextStyle(fontWeight: FontWeight.w700))),
            SizedBox(height: 8),
            Expanded(
              child: widget.classroom.assignments.isEmpty
                  ? Center(child: Text('ยังไม่มีงาน'))
                  : ListView.builder(
                      itemCount: widget.classroom.assignments.length,
                      itemBuilder: (ctx, i) {
                        final a = widget.classroom.assignments[i];
                        return Card(
                          child: ListTile(
                            title: Text(a.title, style: TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('ส่งภายใน: ${_fmtDeadline(a.deadline)}'),
                            trailing: isTeacher
                                ? IconButton(
                                    icon: Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteAssignment(a.id),
                                  )
                                : null,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/* -------------------------
   PROFILE PAGE
   ------------------------- */

class ProfilePage extends StatefulWidget {
  final AppUser user;
  final VoidCallback onLogout;
  final VoidCallback onUpdate;
  ProfilePage({required this.user, required this.onLogout, required this.onUpdate});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _nameCtrl = TextEditingController();

  // ตัวอย่าง avatar ที่เลือกได้ (ไม่ใช้ plugin) — ใช้รูปจาก picsum (ต้องเชื่อมอินเทอร์เน็ต)
  final List<String> sampleAvatars = List.generate(8, (i) => 'https://picsum.photos/seed/avatar${i + 1}/200');

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = widget.user.displayName;
  }

  void _changeName() async {
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('เปลี่ยนชื่อ'),
        content: TextField(controller: _nameCtrl, decoration: InputDecoration(labelText: 'ชื่อใหม่')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('ยกเลิก')),
          TextButton(onPressed: () => Navigator.pop(ctx, _nameCtrl.text.trim()), child: Text('บันทึก')),
        ],
      ),
    );
    if (newName != null && newName.isNotEmpty) {
      setState(() {
        widget.user.displayName = newName;
      });
      widget.onUpdate();
    }
  }

  void _chooseAvatar() async {
    final selected = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('เลือกรูปโปรไฟล์'),
        children: sampleAvatars
            .map((url) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, url),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: Row(children: [
                      CircleAvatar(backgroundImage: NetworkImage(url)),
                      SizedBox(width: 12),
                      Text('Avatar ${sampleAvatars.indexOf(url) + 1}'),
                    ]),
                  ),
                ))
            .toList()
              ..add(SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, null),
                child: Text('ยกเลิก', style: TextStyle(color: Colors.red)),
              )),
      ),
    );

    if (selected != null) {
      setState(() {
        widget.user.avatarUrl = selected;
      });
      widget.onUpdate();
    }
  }

  void _logout() {
    widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('โปรไฟล์'),
        actions: [
          IconButton(icon: Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 54,
              backgroundColor: Colors.indigo.shade50,
              backgroundImage: widget.user.avatarUrl != null ? NetworkImage(widget.user.avatarUrl!) : null,
              child: widget.user.avatarUrl == null
                  ? Text(widget.user.displayName.isNotEmpty ? widget.user.displayName[0].toUpperCase() : 'U', style: TextStyle(fontSize: 36))
                  : null,
            ),
            SizedBox(height: 12),
            Text(widget.user.displayName, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            SizedBox(height: 6),
            Text('บัญชี: ${widget.user.username}  •  บทบาท: ${widget.user.role == 'teacher' ? 'ครู' : 'นักเรียน'}'),
            SizedBox(height: 18),
            ElevatedButton.icon(onPressed: _changeName, icon: Icon(Icons.edit), label: Text('เปลี่ยนชื่อ')),
            SizedBox(height: 10),
            ElevatedButton.icon(onPressed: _chooseAvatar, icon: Icon(Icons.image), label: Text('เปลี่ยนรูปโปรไฟล์')),
            SizedBox(height: 20),
            Divider(),
            SizedBox(height: 6),
            Text('ห้องเรียนที่เข้าร่วม', style: TextStyle(fontWeight: FontWeight.w700)),
            SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: classrooms.values
                    .where((c) => c.teacherUsername == widget.user.username || c.students.contains(widget.user.username))
                    .map((c) => ListTile(
                          leading: CircleAvatar(child: Text(c.name.isNotEmpty ? c.name[0].toUpperCase() : 'C')),
                          title: Text(c.name),
                          subtitle: Text('โค้ด: ${c.code}'),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ClassDetailScreen(classroom: c, currentUser: widget.user)),
                          ),
                        ))
                    .toList(),
              ),
            )
          ],
        ),
      ),
    );
  }
}
