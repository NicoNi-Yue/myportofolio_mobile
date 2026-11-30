
import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:provider/provider.dart';

class EducationDetailScreen extends StatelessWidget {
  final Education education;

  const EducationDetailScreen({
    super.key,
    required this.education,
  });

  @override
  Widget build(BuildContext context) {
    if (education.id == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Education Detail')),
        body: const Center(
          child: Text('Education ID is unavailable.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Education Detail'),
      ),
      body: FutureBuilder<Education>(
        future: context.read<ApiClient>().getEducation(education.id!),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Failed to load education details.'),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EducationDetailScreen(
                            education: education,
                          ),
                        ),
                      );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final data = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (data.logo != null && data.logo!.isNotEmpty)
                  Center(
                    child: Image.network(
                      data.logo!,
                      height: 200,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) =>
                          const Icon(Icons.school, size: 80),
                    ),
                  ),
                const SizedBox(height: 20),
                Text(
                  data.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text(
                  data.categoryDisplay ?? data.category,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                Text(
                  'Period: ${data.startedAt.year} - '
                  '${data.endedAt?.year ?? "Present"}',
                ),
                const SizedBox(height: 20),
                const Text(
                  'Description',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                Text(data.description),
              ],
            ),
          );
        },
      ),
    );
  }
}
