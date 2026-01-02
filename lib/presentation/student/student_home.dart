import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studentm/providers/auth_provider.dart';
import 'package:intl/intl.dart';

class StudentHomePage extends ConsumerWidget {
  const StudentHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('My School'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // Navigate to settings
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Header
            Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xFFEADDFF),
                  child: Icon(Icons.person, size: 35, color: Color(0xFF21005D)),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '안녕하세요,',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    Text(
                      '${profile?['name'] ?? '학생'} 님',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Attendance Section
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Consumer(
                builder: (context, ref, child) {
                  final todayAttendance = ref.watch(todayAttendanceProvider);
                  final checkInState = ref.watch(checkInControllerProvider);

                  return Column(
                    children: [
                      Text(
                        DateFormat('yyyy년 MM월 dd일').format(DateTime.now()),
                        style: TextStyle(color: Colors.grey[600], fontSize: 16),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '오늘의 출석 상태',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 24),
                      
                      todayAttendance.when(
                        data: (attendance) {
                          final isCheckedIn = attendance != null;
                          return Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                height: 80,
                                child: ElevatedButton(
                                  onPressed: isCheckedIn || checkInState.isLoading
                                      ? null
                                      : () => ref.read(checkInControllerProvider.notifier).checkIn(),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isCheckedIn ? Colors.green : const Color(0xFF6750A4),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  child: checkInState.isLoading
                                      ? const CircularProgressIndicator(color: Colors.white)
                                      : Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(isCheckedIn ? Icons.check_circle : Icons.touch_app, size: 28),
                                            const SizedBox(height: 4),
                                            Text(
                                              isCheckedIn ? '출석 완료' : '지금 출석체크하기',
                                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                isCheckedIn 
                                  ? '출석 완료 (${DateFormat('HH:mm:ss').format(DateTime.parse(attendance['check_in_time']).toLocal())})'
                                  : '아직 출석체크를 하지 않았습니다',
                                style: TextStyle(color: isCheckedIn ? Colors.green : Colors.redAccent),
                              ),
                            ],
                          );
                        },
                        loading: () => const CircularProgressIndicator(),
                        error: (e, _) => Text('에러 발생: $e'),
                      ),
                    ],
                  );
                },
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Recent Notice
            Text(
              '최근 공지사항',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              itemBuilder: (context, index) {
                return Card(
                  elevation: 0,
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.campaign, color: Colors.blue),
                    ),
                    title: Text('학교 공지사항 제목 #$index'),
                    subtitle: const Text('2026-01-02'),
                    onTap: () {},
                  ),
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: const Color(0xFF6750A4),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: '홈'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: '출결'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: '채팅'),
        ],
      ),
    );
  }
}
