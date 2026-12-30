import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../models/gov_service.dart';
import '../repositories/service_repository.dart';
import '../widgets/service_card.dart';
import 'service_detail_screen.dart';

class ServiceSearchScreen extends StatefulWidget {
  const ServiceSearchScreen({super.key});

  @override
  State<ServiceSearchScreen> createState() => _ServiceSearchScreenState();
}

class _ServiceSearchScreenState extends State<ServiceSearchScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<GovService> _filterServices() {
    if (_query.isEmpty) return ServiceRepository.services;
    return ServiceRepository.services.where((service) {
      return service.title.toLowerCase().contains(_query) ||
          service.department.toLowerCase().contains(_query) ||
          service.description.toLowerCase().contains(_query) ||
          service.categoryId.toLowerCase().contains(_query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final results = _filterServices();

    return Scaffold(
      appBar: AppBar(title: const Text('Search Services')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (value) {
                  setState(() => _query = value.trim().toLowerCase());
                },
                decoration: const InputDecoration(
                  labelText: 'Search all services',
                  hintText: 'Aadhaar, PAN, certificate, pension...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: results.isEmpty
                    ? Center(
                        child: Text(
                          'No services found for "$_query".',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: results.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm + 4),
                        itemBuilder: (context, index) {
                          final service = results[index];
                          return ServiceCard(
                            service: service,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      ServiceDetailScreen(service: service),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
