
import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:provider/provider.dart';

class ExperienceDetailScreen extends StatelessWidget {
  final Experience experience;

  const ExperienceDetailScreen({
    super.key,
    required this.experience,
  });

  @override
  Widget build(BuildContext context) {
    if (experience.id == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Experience Detail')),
        body: const Center(
          child: Text('Experience ID is unavailable.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Experience Detail'),
      ),
      body: FutureBuilder<Experience>(
        future: context.read<ApiClient>().getExperience(experience.id!),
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
                  const Text('Failed to load experience details.'),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ExperienceDetailScreen(
                            experience: experience,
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
                if (data.thumbnail != null &&
                    data.thumbnail!.isNotEmpty)
                  Center(
                    child: Image.network(
                      data.thumbnail!,
                      height: 200,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) =>
                          const Icon(Icons.work, size: 80),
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
