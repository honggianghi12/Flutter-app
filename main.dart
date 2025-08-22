
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:fl_chart/fl_chart.dart';
// import 'dart:io';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(MaterialApp(
    home: app11(),
    debugShowCheckedModeBanner: false,
  ));
}
// Khai báo cây
class Plant {
  final String key; // thêm dòng này
  final String tenCay;
  final String loaiCay;
  final String ngayTrong;
  final double? doAm;

  Plant({
    required this.key,
    required this.tenCay,
    required this.loaiCay,
    required this.ngayTrong,
    this.doAm,
  });
}

class app11 extends StatefulWidget {
   @override
  State<StatefulWidget> createState() {
    return app11State();
  }
}

class app11State extends State<app11> {
final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child('plants');

  
String _searchTrees = '';

List<Plant> _plants = []; // Danh sách các cây

  // Hàm hiển thị dialog thêm cây
void _showAddPlantDialog(BuildContext context) {
  final tenCayController = TextEditingController();
  final loaiCayController = TextEditingController();
  final ngayTrongController = TextEditingController();

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('🌱 Thêm Khu Vực Cây', style: TextStyle(fontWeight: FontWeight.bold)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCustomTextField(
              controller: tenCayController,
              label: 'Tên cây',
              icon: Icons.local_florist,
            ),
            const SizedBox(height: 10),
            _buildCustomTextField(
              controller: loaiCayController,
              label: 'Loại cây',
              icon: Icons.category,
            ),
            const SizedBox(height: 10),
            _buildCustomTextField(
              controller: ngayTrongController,
              label: 'Ngày trồng',
              icon: Icons.date_range,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(); // Đóng dialog
          },
          child: const Text('Huỷ', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: () {
              // Thêm vào Firebase
            final newRef = _dbRef.push();
            newRef.set({
              'tenCay': tenCayController.text,
              'loaiCay': loaiCayController.text,
              'ngayTrong': ngayTrongController.text,

            });
            setState(() {
            _plants.add(Plant(
            key: newRef.key!,
            tenCay: tenCayController.text,
            loaiCay: loaiCayController.text,
            ngayTrong: ngayTrongController.text,

    ));
  });

            Navigator.of(context).pop(); // Đóng dialog
          },
          child: const Text('Lưu'),
        ),
      ],
    ),
  );
}
Widget _buildCustomTextField({
  required TextEditingController controller,
  required String label,
  required IconData icon,
}) {
  return TextField(
    controller: controller,
    decoration: InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon),
    border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}

// hàm chỉnh sửa cây
void _editPlant(Plant plant) {
  final tenCayController = TextEditingController(text: plant.tenCay);
  final loaiCayController = TextEditingController(text: plant.loaiCay);
  final ngayTrongController = TextEditingController(text: plant.ngayTrong);

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('📝 Chỉnh Sửa Cây', style: TextStyle(fontWeight: FontWeight.bold)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCustomTextField(controller: tenCayController, label: 'Tên cây', icon: Icons.local_florist),
            const SizedBox(height: 10),
            _buildCustomTextField(controller: loaiCayController, label: 'Loại cây', icon: Icons.category),
            const SizedBox(height: 10),
            _buildCustomTextField(controller: ngayTrongController, label: 'Ngày trồng', icon: Icons.date_range),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Huỷ', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          onPressed: () {
            _dbRef.child(plant.key).set({
              'tenCay': tenCayController.text,
              'loaiCay': loaiCayController.text,
              'ngayTrong': ngayTrongController.text,
            });
            setState(() {
              int index = _plants.indexOf(plant);
              
              _plants[index] = Plant(
                key: plant.key,
                tenCay: tenCayController.text,
                loaiCay: loaiCayController.text,
                ngayTrong: ngayTrongController.text,
              );
            });
            
            Navigator.of(context).pop();
          },
          child: const Text('Lưu'),
        ),
      ],
    ),
  );
}


// Hàm xoá cây
void _deletePlant(Plant plant) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Xác nhận"),
      content: Text("Bạn có chắc muốn xoá cây '${plant.tenCay}' không?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text("Huỷ"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () {
            setState(() {
              _plants.remove(plant);
            });
            Navigator.of(context).pop();
            _dbRef.child(plant.key).remove();
          },
          child: Text("Xoá"),
        ),
      ],
    ),
  );
}

  @override

  void initState() {
  super.initState();
  // Lắng nghe sự thay đổi trên node 'plants'
  _dbRef.onValue.listen((event) {
    final data = event.snapshot.value;
    final List<Plant> loadedPlants = [];

    if (data != null && data is Map) {
      data.forEach((key, value) {
        if (value is Map) {
          loadedPlants.add(Plant(
            key: key,
            tenCay: value['tenCay'] ?? '',
            loaiCay: value['loaiCay'] ?? '',
            ngayTrong: value['ngayTrong'] ?? '',
            doAm: value['doAm']?.toDouble(),
          ));
        }
      });
    }

    setState(() {
      _plants = loadedPlants;
    });
  });
}

  Widget build(BuildContext context) {
  final filteredPlants = _plants.where((plant) {
  final ten = plant.tenCay.toLowerCase();
  final loai = plant.loaiCay.toLowerCase();
  final ngay = plant.ngayTrong.toLowerCase();
  return ten.contains(_searchTrees) || loai.contains(_searchTrees) || ngay.contains(_searchTrees);
    }).toList();
    
  return
  SafeArea(child: Scaffold(
    body: Stack(children: [
      Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/1.jpg'),
            fit: BoxFit.cover,
          ),
        ),
      ),

      Padding(
        padding: EdgeInsets.all(10),
        child: SingleChildScrollView(
          child: Column(
            children: [ Container(
              width: 400,
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [const Color.fromARGB(71, 248, 182, 120), const Color.fromARGB(115, 134, 4, 185)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                    ClipOval(
                      child: Image.asset("assets/avatar.jpg",
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                      ),
                    ),
                    SizedBox(width: 80,),
                    Text("LIST TREES", style: TextStyle(fontSize: 20, color: const Color.fromARGB(255, 11, 157, 255), fontWeight: FontWeight.bold, fontFamily: 'Times New Roman'),),
                    SizedBox(width: 80,),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.green, Colors.blue],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: TextButton(onPressed: () {
                        print("THONG BAO");
                      }, child: Center(
                        child: Icon(Icons.notifications, color: Colors.white,),)
                      ),)
                  ]
              ),
            ),
            SizedBox(height: 20),
            Container(
              width: 400,
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [const Color.fromARGB(166, 178, 235, 243), const Color.fromARGB(160, 201, 238, 255)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextField(
                onChanged: (value) => setState(() {
                  _searchTrees = value;
                }),
                decoration: InputDecoration(
                  hintText: "Tìm kiếm",
                  prefixIcon: Icon(Icons.search),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
            SizedBox(height: 20),
            CardTrees(
              plants: filteredPlants,
              onEdit: _editPlant,
              onDelete: _deletePlant,),
            SizedBox(height: 20),
            ]
          ),
        ),
      ),
      
      
    ],),
    
    floatingActionButton: FloatingActionButton(
      onPressed: (){
        _showAddPlantDialog(context);
      },
        backgroundColor: const Color.fromARGB(255, 13, 235, 131),
        shape: const CircleBorder(), 
        child: Icon(Icons.add, color: Colors.white, size: 40), 
    ),
  ));
  }
}



// Card cây
// Widget hiển thị thông tin cây
class CardTrees extends StatefulWidget {
  final List<Plant> plants;
  final Function(Plant) onEdit;
  final Function(Plant) onDelete;

  const CardTrees({
    super.key,
    required this.plants,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<CardTrees> createState() => _CardTreesState();
}
  
class _CardTreesState extends State<CardTrees> {

  @override
      
  Widget build(BuildContext context) {
    return Column(
      children: widget.plants.map((plant) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PlantDetailPage(
                    plantKey: plant.key,
                    tenCay: plant.tenCay,
                    ngayTrong: plant.ngayTrong,
                  ),
                ),
              );
            },
            onLongPress: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: Icon(Icons.edit, color: Colors.blue),
                        title: Text("Chỉnh sửa"),
                        onTap: () {
                          Navigator.pop(context);
                          widget.onEdit(plant);
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.delete, color: Colors.red),
                        title: Text("Xoá"),
                        onTap: () {
                          Navigator.pop(context);
                          widget.onDelete(plant);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
            child: Container(
              width: 400,
              height: 90,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFD2FFF1), Color(0xFFD0F1FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  children: [
                    Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("🌱 Khu vực cây: ${plant.tenCay}",
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      Text("🧬 Loại cây: ${plant.loaiCay}", style: TextStyle(fontSize: 15)),
                      Text("📅 Ngày trồng: ${plant.ngayTrong}", style: TextStyle(fontSize: 15)),
                    ],
                  ),
                  SizedBox(width: 30),
                  Text("Độ ẩm: ${plant.doAm?.toStringAsFixed(1) ?? '---'}%", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  ]
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class PlantDetailPage extends StatefulWidget {
  final String plantKey;
  final String tenCay;
  final String ngayTrong;

  const PlantDetailPage({
    Key? key,
    required this.plantKey,
    required this.tenCay,
    required this.ngayTrong,
  }) : super(key: key);

  @override
  _PlantDetailPageState createState() => _PlantDetailPageState();
}

class _PlantDetailPageState extends State<PlantDetailPage> {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  String? textcompare;
  double? compare;
  double? doAm;
  bool? pump; // độ ẩm hiện tại
  String? statuspump; // ngưỡng độ ẩm
  List<FlSpot> _humidityData = []; // dữ liệu biểu đồ (theo thời gian)
  bool isScheduleEnabled = false;
  String? timeset;

  TimeOfDay? selectedTime;

  void _pickTime(BuildContext context) {
    showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    ).then((time) {
      if (time != null) {
        setState(() {
          selectedTime = time;
        });

        // Gửi thời gian lên Firebase
        _db.child('plants/${widget.plantKey}/schedule').set({
          'enabled': true,
          'hour': time.hour,
          'minute': time.minute,
          'repeat': 'daily',
        });
      }
    });
  }


  @override
  void initState() {
    super.initState();

    // Lắng nghe độ ẩm hiện tại từ Firebase
    _db.child('plants/${widget.plantKey}/doAm').onValue.listen((event) {
      if (event.snapshot.value != null) {
        setState(() {
          doAm = double.tryParse(event.snapshot.value.toString()) ?? 0.0;
        });
      }
    });
    // Lắng nghe trạng thái máy bơm từ Firebase
    _db.child('plants/${widget.plantKey}/pump').onValue.listen((event) {
      if (event.snapshot.value != null) {
        setState(() {
          pump = event.snapshot.value as bool;
          statuspump = pump == true ? "ON" : "OFF";
        });
      }
    });

    _db.child('plants/${widget.plantKey}/timeSet').onValue.listen((event) {
      if (event.snapshot.value != null) {
        setState(() {
          timeset = event.snapshot.value.toString();
        });
      }
    });
    // Lắng nghe thời gian tưới từ Firebase
    _db.child('plants/${widget.plantKey}/schedule').onValue.listen((event) {
      if (event.snapshot.value != null) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        final int hour = data['hour'] ?? 0;
        final int minute = data['minute'] ?? 0;
        setState(() {
          selectedTime = TimeOfDay(hour: hour, minute: minute);
        });
      }
    });
    // Lắng nghe trạng thái bật/tắt lịch tưới từ Firebase
    _db.child('plants/${widget.plantKey}/schedule/enabled').onValue.listen((event) {
      if (event.snapshot.value != null) {
        setState(() {
          isScheduleEnabled = event.snapshot.value as bool;

        });
      }
    });


    // Lắng nghe ngưỡng độ ẩm từ Firebase
    _db.child('plants/${widget.plantKey}/compare').onValue.listen((event) {
      if (event.snapshot.value != null) {
        setState(() {
          compare = double.tryParse(event.snapshot.value.toString()) ?? 0.0;
        });
      }
    });

    // Lấy dữ liệu biểu đồ từ lịch sử độ ẩm (ví dụ: node 'plants/{plantKey}/history')
    _db.child('plants/${widget.plantKey}/history').onValue.listen((event) {
      final data = event.snapshot.value;
      List<FlSpot> tempList = [];
      if (data != null && data is Map) {
        int index = 0;
        data.forEach((key, value) {
          if (value is Map && value.containsKey('doAm')) {
            double x = index.toDouble();
            double y = double.tryParse(value['doAm'].toString()) ?? 0;
            tempList.add(FlSpot(x, y));
            index++;
          }
        });
      }
      setState(() {
        _humidityData = tempList;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text('Chi tiết cây 🌱',
          style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: const Color.fromARGB(255, 255, 255, 255))),
      backgroundColor: const Color.fromARGB(255, 59, 238, 97),
      elevation: 4,
      centerTitle: true,
    ),
    body: Padding(
      padding: const EdgeInsets.all(10),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thông tin cây
            Container(
              width: double.infinity,
              margin: EdgeInsets.only(bottom: 16),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Thông tin cây",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[800],
                    ),
                  ),
                  SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 230,
                        child: Text(
                          "🌿 Khu vực cây: ${widget.tenCay}",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 230,
                        child: Text(
                          "📅 Ngày trồng: ${widget.ngayTrong}",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      
                    ],
                  ),
                ],
              ),
            ),
            
            // Thông số độ ẩm
            Container(
              width: double.infinity,
              margin: EdgeInsets.only(bottom: 16),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Thông số môi trường",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[800],
                    ),
                  ),
                  SizedBox(height: 16),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color.fromARGB(255, 187, 222, 251),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.opacity, color: Colors.blue[700], size: 28),
                        SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Độ ẩm hiện tại",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                              ),
                            ),
                            Text(
                              doAm != null 
                                  ? "${doAm!.toStringAsFixed(1)}%" 
                                  : "Đang tải...",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[900],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(width: 10),
                        Column(
                          children: [Text(
                                "Trạng thái máy bơm: ${statuspump}",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                ),
                              ),
                              Text(
                                "Ngưỡng độ ẩm: ${compare}",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                ),
                              ),
                              ]
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Biểu đồ
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "📊 Biểu đồ độ ẩm",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[800],
                    ),
                  ),

                  SizedBox(height: 16),
                  SizedBox(
                    height: 250,
                    child: LineChart(
                      LineChartData(
                        minX: 0,
                        maxX: 24,
                        minY: 0,
                        maxY: 100,
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: true,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: const Color.fromARGB(255, 224, 224, 224),
                            strokeWidth: 1,
                          ),
                          getDrawingVerticalLine: (value) => FlLine(
                            color: const Color.fromARGB(255, 224, 224, 224),
                            strokeWidth: 1,
                          ),
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          rightTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 22,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  '${value.toInt()}h',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[700],
                                  ),
                                );
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  '${value.toInt()}%',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[700],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border: Border.all(
                            color: const Color.fromARGB(255, 190, 190, 190),
                            width: 1,
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: _humidityData,
                            isCurved: true,
                            color: Colors.blue,
                            barWidth: 3,
                            belowBarData: BarAreaData(
                              show: true,
                              color: Colors.blue.withOpacity(0.1),
                            ),
                            dotData: FlDotData(show: false),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),
            Container(
              height: 80,
              width: double.infinity,
              child: Row(
                children: [
                  Column(
                    children: [Container(
                      width: 180,
                      height: 40,
                      decoration: BoxDecoration(
                      color: const Color.fromARGB(125, 37, 216, 162),
                      borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            spreadRadius: 2,
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                          ],
                        ),
                      child: TextButton(
                          onPressed: () => _pickTime(context),
                          child: Text(
                            selectedTime != null
                                ? '🕒 Giờ đã đặt: ${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')}'
                                : '🕒 Đặt giờ tưới',
                          ),
                        ),
                    ),
                    SizedBox(height: 5,),
                    Row(
                      children: [
                        Container(
                          width: 85,
                          height: 35,
                          child: Switch(
                              value: isScheduleEnabled,
                              onChanged: (bool value) {
                                setState(() {
                                  isScheduleEnabled = value;
                                });
                                // Cập nhật lên Firebase
                                _db.child('plants/${widget.plantKey}/schedule').update({
                                  'enabled': value,
                                });
                              },
                            ),
                        ),
                        Container(
                          width: 85,
                          height: 35,
                          child: TextButton(onPressed: (){
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text("Cài đặt thời gian tưới"),
                                actions: [
                                  TextField(
                                    onChanged: (value) => setState(() {
                                      timeset = value;
                                      _db.child('plants/${widget.plantKey}/').update({
                                        'timeSet': timeset,
                                      });
                                    }),
                                    decoration: InputDecoration(
                                    hintText: "Nhập thời gian tưới",
                                    prefixIcon: Icon(Icons.access_time),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(vertical: 20),
                                  ),
                                  ),
                                  TextButton(onPressed: ()=> Navigator.pop(context), child: Text("Lưu")),
                                ],
                              ),
                              );
                          }, child: Text("Set: ${timeset} phut")),
                        )
                      ],
                    )
                    ]
                  ),
                  SizedBox(width: 10),
                  Container(
                    width: 180,
                    height: 80,
                    decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 255, 255, 255),
                    borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          spreadRadius: 2,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                        ],
                      ),
                    child: Row(
                      children: [
                        SizedBox(width: 3),
                        Container(
                          width: 100,
                          height: 80,
                            decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 255, 255, 255),
                            borderRadius: BorderRadius.circular(12),
                                ),
                          child: TextField(
                            onChanged: (value) {
                              textcompare = value;
                              _db.child('plants/${widget.plantKey}/').update({
                                'compare': textcompare,
                              });
                            },
                            decoration: InputDecoration(
                              hintText: "Nhập Ngưỡng",
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 20),
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: 35,
                            child: TextButton(onPressed: (){
                              _db.child('plants/${widget.plantKey}/').update({
                                'emergency': 1,
                              });
                            }, 
                              child: Text("ON"),
                              style: TextButton.styleFrom(
                                backgroundColor: const Color.fromARGB(151, 127, 253, 201),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 10),
                          Container(
                            height: 35,
                            child: TextButton(onPressed: (){
                              _db.child('plants/${widget.plantKey}/').update({
                                'emergency': 0,
                              });
                            }, 
                              child: Text("OFF"),
                              style: TextButton.styleFrom(
                                backgroundColor: const Color.fromARGB(151, 127, 253, 201),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          )
                      ],
                      ),]
                    ),
                  ),
                ],
              ),
          ),
          ],
        ),
      ),
    ),
  );
}
}
