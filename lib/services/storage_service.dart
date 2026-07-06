import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String waterKey = "water_tracker";
  static const String waterDateKey = "water_date";
  static const String medicineKey = "medicine_tracker";
  static const String yogaKey = "yoga_tracker";
  static const String walkKey = "walk_tracker";
  static const String almondsKey = "almonds_tracker";
  static const String cashewsKey = "cashews_tracker";
  static const String resetDateKey = "last_reset_date";
  static const String dietDateKey = "diet_date";
  static const String medicineTimeKey = "medicine_times";
  
  static Future<void> saveWater(List<bool> water) async {
    final prefs = await SharedPreferences.getInstance();

    List<String> data =
        water.map((e) => e.toString()).toList();

    await prefs.setStringList(waterKey, data);

    String today =
        DateTime.now().toIso8601String().split('T')[0];

    await prefs.setString(waterDateKey, today);
  }

  static Future<List<bool>> loadWater() async {
    final prefs = await SharedPreferences.getInstance();

    String today =
        DateTime.now().toIso8601String().split('T')[0];

    String? savedDate =
        prefs.getString(waterDateKey);

    if (savedDate != today) {
      List<bool> resetWater =
          List.generate(6, (_) => false);

      await saveWater(resetWater);

      return resetWater;
    }

    List<String>? data =
        prefs.getStringList(waterKey);

    if (data == null) {
      return List.generate(6, (_) => false);
    }

    return data.map((e) => e == "true").toList();
  }

  static Future<void> saveMedicine(
    List<List<bool>> medicineData) async {
      final prefs = await SharedPreferences.getInstance();
      
      List<String> data = medicineData
      .expand((row) => row)
      .map((e) => e.toString())
      .toList();
      await prefs.setStringList(medicineKey, data);
    }
    
    static Future<List<List<bool>>> loadMedicine() async {
      final prefs = await SharedPreferences.getInstance();
      List<String>? data = prefs.getStringList(medicineKey);
      if (data == null) {
        return List.generate(
          3,
          (_) => List.generate(3, (_) => false),
        );
      }
      
      List<bool> flat = data.map((e) => e == "true").toList();
      return [
        flat.sublist(0, 3),
        flat.sublist(3, 6),
        flat.sublist(6, 9),
      ];
    }
  
  static Future<void> saveWellness(
    List<bool> yogaDays,
    List<bool> walkDays,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      yogaKey,
      yogaDays.map((e) => e.toString()).toList(),
    );

    await prefs.setStringList(
      walkKey,
      walkDays.map((e) => e.toString()).toList(),
    );
  }

  static Future<Map<String, List<bool>>> loadWellness() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? yogaData = prefs.getStringList(yogaKey);
    List<String>? walkData = prefs.getStringList(walkKey);
    return {
      "yoga": yogaData == null
      ? List.generate(7, (_) => false)
      : yogaData.map((e) => e == "true").toList(),
      
      "walk": walkData == null
      ? List.generate(7, (_) => false)
      : walkData.map((e) => e == "true").toList(),
    };
  }

  static Future<void> saveDiet(
    int almonds,
    int cashews,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(almondsKey, almonds);
    await prefs.setInt(cashewsKey, cashews);

    String today = DateTime.now().toIso8601String().split('T')[0];

    await prefs.setString(
      dietDateKey,
      today,
    );
  }

  static Future<Map<String, int>> loadDiet() async {
    final prefs = await SharedPreferences.getInstance();
    
    String today = DateTime.now().toIso8601String().split('T')[0];

    String? savedDate = prefs.getString(dietDateKey);

    if (savedDate != today) {
      await saveDiet(0, 0);
      return {
        "almonds": 0,
        "cashews": 0,
      };
    }
    
    return {
      "almonds": prefs.getInt(almondsKey) ?? 0,
      "cashews": prefs.getInt(cashewsKey) ?? 0,
    };
  }

  static Future<void> checkDailyReset() async {
    final prefs = await SharedPreferences.getInstance();
    String today = DateTime.now().toIso8601String().split('T')[0];
    String? savedDate = prefs.getString(resetDateKey);
    if (savedDate == today) {
      return;
    }
    
    await prefs.setStringList(
      waterKey,
      List.generate(6, (_) => "false"),
    );
    
    await prefs.setStringList(
      medicineKey,
      List.generate(9, (_) => "false"),
    );

    await prefs.setInt(almondsKey, 0);
    await prefs.setInt(cashewsKey, 0);
    
    await prefs.setString(
      resetDateKey,
      today,
    );
  }

  static Future<void> saveMedicineForToday(
    List<List<bool>> medicineData,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    String today = DateTime.now().toIso8601String().split('T')[0];
    List<String> flat = medicineData
      .expand((row) => row)
      .map((e) => e.toString())
      .toList();
    await prefs.setStringList(
      "medicine_$today",
      flat,
    );
    } 

  static Future<List<List<bool>>> loadMedicineForToday() async {
    final prefs = await SharedPreferences.getInstance();
    String today = DateTime.now().toIso8601String().split('T')[0];
    List<String>? data = prefs.getStringList("medicine_$today");
    if (data == null) {
      return List.generate(
        3, 
        (_) => List.generate(3, (_) => false),
      );
    }
    
    List<bool> flat = data.map((e) => e == "true").toList();
    
    return [
      flat.sublist(0, 3),
      flat.sublist(3, 6),
      flat.sublist(6, 9),
    ];
  }

  static Future<Map<String, List<List<bool>>>> getMedicineHistory(
    int days,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      Map<String, List<List<bool>>> history = {};
      for (int i = 0; i < days; i++) {
        DateTime date =
        DateTime.now().subtract(Duration(days: i));
        String dateKey =
        date.toIso8601String().split('T')[0];
        List<String>? data = 
        prefs.getStringList(
          "medicine_$dateKey",
        );
        if (data != null) {
          List<bool>flat = data.map((e) => e == "true").toList();

          history[dateKey] = [
            flat.sublist(0, 3),
            flat.sublist(3, 6),
            flat.sublist(6, 9),
          ];
        }
      }
      
      return history;
    }  

  static Future<void> saveWaterForToday(
    int count,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    String today =
      DateTime.now().toIso8601String().split('T')[0];
    await prefs.setInt(
      "water_$today",
      count,
    );
  }

  static Future<Map<String, int>> getWaterHistory(
    int days,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      Map<String, int> history = {};
      for (int i = 0; i < days; i++) {
        DateTime date = DateTime.now().subtract(Duration(days: i));
        String key = date.toIso8601String().split('T')[0];
        int? count = prefs.getInt("water_$key");
        if (count != null) {
          history[key] = count;
        }
      }
    return history;
  }

  static Future<void> saveMedicineTimes(
    List<String> times,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        medicineTimeKey,
        times,
      );
      final today = DateTime.now().toIso8601String().split('T')[0];

      await prefs.setStringList(
        getMedicineTimeHistoryKey(today),
        times,
      );

    print("Saving medicine times: $times");
    }

  static Future<List<String>> loadMedicineTimes()
  async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? data = prefs.getStringList(medicineTimeKey);
    if (data == null) {
      return List.generate(3, (_) => "");
    }
    print("Loaded medicine times: $data");
    return data;
  }

  static String getMedicineTimeHistoryKey(String date) {
    return "medicineTimes_$date";
  }

  static Future<void> saveMedicineTimesForDate(
  List<String> medicineTimes,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    
    final today =
      DateTime.now().toString().split(' ')[0];
      
      await prefs.setStringList(
        getMedicineTimeHistoryKey(today),
        medicineTimes,
      );
  }

  static Future<List<String>> getMedicineTimesForDate(
  String date,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    
    return prefs.getStringList(
      getMedicineTimeHistoryKey(date),
      ) ??
      [
        "",
        "",
        "",
      ];
    }
}





