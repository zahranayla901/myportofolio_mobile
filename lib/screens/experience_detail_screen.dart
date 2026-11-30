import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({required this.experience, super.key});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final hasThumbnail = experience.thumbnail.isNotEmpty;
    final categoryLabel =
        experienceCategoryLabels[experience.category] ?? experience.category;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          experience.title,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF33415C),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasThumbnail) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  experience.thumbnail,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const SizedBox(
                    height: 200,
                    child: Center(child: Icon(Icons.broken_image, size: 48)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              experience.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text('ID: ${experience.id ?? '-'}'),
            Text('Jenis: $categoryLabel'),
            Text('Periode: ${experiencePeriod(experience)}'),
            Text('Status: ${experience.isOngoing ? 'Ongoing' : 'Selesai'}'),
            Text('Bintang: ${experience.starCount}'),
            if (hasThumbnail) Text('Gambar: ${experience.thumbnail}'),
            const SizedBox(height: 16),
            Text(experience.description),
          ],
        ),
      ),
    );
  }
}