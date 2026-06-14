import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('Query students schema', () async {
    final client = SupabaseClient(
      'https://vyzbntdpjxvscsofcghg.supabase.co',
      'sb_publishable_w2hEqt2YbtytO7hZuPzIGA_SpIxUrn9',
    );

    try {
      print('Querying students table...');
      final response = await client.from('students').select('*').limit(1);
      if (response.isNotEmpty) {
        print('First row of students:');
        print(response.first);
        print('Keys and Types:');
        response.first.forEach((key, value) {
          print('$key: ${value?.runtimeType} = $value');
        });
      } else {
        print('Students table is empty.');
      }
    } catch (e) {
      print('Error: $e');
    }
  });
}
