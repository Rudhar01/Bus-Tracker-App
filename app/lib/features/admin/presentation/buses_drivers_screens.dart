import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/core/widgets/status_views.dart';
import 'package:bustrack/features/admin/presentation/admin_providers.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';

class AdminBusesAndDriversView extends ConsumerStatefulWidget {
  const AdminBusesAndDriversView({super.key});

  @override
  ConsumerState<AdminBusesAndDriversView> createState() =>
      _AdminBusesAndDriversViewState();
}

class _AdminBusesAndDriversViewState
    extends ConsumerState<AdminBusesAndDriversView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: Theme.of(context).colorScheme.surface,
          child: TabBar(
            controller: _tabs,
            tabs: const [
              Tab(icon: Icon(Icons.directions_bus_rounded), text: 'Buses'),
              Tab(icon: Icon(Icons.badge_rounded), text: 'Drivers'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: const [_BusesTab(), _DriversTab()],
          ),
        ),
      ],
    );
  }
}

class _BusesTab extends ConsumerWidget {
  const _BusesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busesAsync = ref.watch(busesStreamProvider);
    final drivers =
        ref.watch(driversStreamProvider).value ?? const <DriverItem>[];
    final routes = ref.watch(routesStreamProvider).value ?? const <RouteItem>[];

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            _openBusDialog(context, ref, drivers: drivers, routes: routes),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Bus'),
      ),
      body: busesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => AppErrorState(message: extractApiError(err)),
        data: (buses) {
          if (buses.isEmpty) {
            return const AppEmptyState(
              icon: Icons.directions_bus_outlined,
              title: 'No buses yet',
              subtitle: 'Tap "Add Bus" to register your first transit vehicle.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: buses.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, idx) {
              final bus = buses[idx];
              final driverName =
                  drivers
                      .where((d) => d.userId == bus.assignedDriverId)
                      .map((d) => d.name)
                      .firstOrNull ??
                  'Unassigned';
              final routeName =
                  routes
                      .where((r) => r.id == bus.currentRouteId)
                      .map((r) => 'Route ${r.code} · ${r.name}')
                      .firstOrNull ??
                  'No route';

              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.busAmber.withValues(alpha: 0.2),
                    backgroundImage:
                        (bus.imageUrl != null && bus.imageUrl!.isNotEmpty)
                        ? NetworkImage(bus.imageUrl!)
                        : null,
                    child: (bus.imageUrl == null || bus.imageUrl!.isEmpty)
                        ? Text(
                            bus.busCode,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: Color(0xFF0F172A),
                            ),
                          )
                        : null,
                  ),
                  title: Row(
                    children: [
                      Text(
                        'Bus ${bus.busCode}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text(bus.status),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  subtitle: Text(
                    '${bus.plateNumber} · ${bus.model} (${bus.capacity} seats)\n'
                    'Driver: $driverName · $routeName',
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) async {
                      if (action == 'edit') {
                        await _openBusDialog(
                          context,
                          ref,
                          existing: bus,
                          drivers: drivers,
                          routes: routes,
                        );
                      } else if (action == 'delete') {
                        await ref
                            .read(transitRepositoryProvider)
                            .deleteBus(bus.id);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openBusDialog(
    BuildContext context,
    WidgetRef ref, {
    BusItem? existing,
    required List<DriverItem> drivers,
    required List<RouteItem> routes,
  }) async {
    final codeCtrl = TextEditingController(text: existing?.busCode ?? '');
    final plateCtrl = TextEditingController(text: existing?.plateNumber ?? '');
    final modelCtrl = TextEditingController(
      text: existing?.model ?? 'Tata Starbus Electric',
    );
    final capCtrl = TextEditingController(
      text: (existing?.capacity ?? 45).toString(),
    );
    final imgCtrl = TextEditingController(text: existing?.imageUrl ?? '');
    String status = existing?.status ?? 'active';
    String? driverId = existing?.assignedDriverId;
    String? routeId = existing?.currentRouteId;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(
            existing == null ? 'Add Bus' : 'Edit Bus ${existing.busCode}',
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: codeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Bus Code (e.g. 1207)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: plateCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Plate Number',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: modelCtrl,
                          decoration: const InputDecoration(labelText: 'Model'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 100,
                        child: TextField(
                          controller: capCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Capacity',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(value: 'active', child: Text('Active')),
                      DropdownMenuItem(
                        value: 'maintenance',
                        child: Text('Maintenance'),
                      ),
                      DropdownMenuItem(
                        value: 'inactive',
                        child: Text('Inactive'),
                      ),
                    ],
                    onChanged: (v) => setLocal(() => status = v ?? 'active'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String?>(
                    initialValue: drivers.any((d) => d.userId == driverId)
                        ? driverId
                        : null,
                    decoration: const InputDecoration(
                      labelText: 'Assigned Driver',
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Unassigned'),
                      ),
                      ...drivers.map(
                        (d) => DropdownMenuItem<String?>(
                          value: d.userId,
                          child: Text(d.name),
                        ),
                      ),
                    ],
                    onChanged: (v) => setLocal(() => driverId = v),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String?>(
                    initialValue: routes.any((r) => r.id == routeId)
                        ? routeId
                        : null,
                    decoration: const InputDecoration(
                      labelText: 'Current Route',
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('None'),
                      ),
                      ...routes.map(
                        (r) => DropdownMenuItem<String?>(
                          value: r.id,
                          child: Text('Route ${r.code} · ${r.name}'),
                        ),
                      ),
                    ],
                    onChanged: (v) => setLocal(() => routeId = v),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: imgCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Bus Image URL (optional)',
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Upload Photo',
                        onPressed: () async {
                          final picker = ImagePicker();
                          final file = await picker.pickImage(
                            source: ImageSource.gallery,
                            maxWidth: 1024,
                          );
                          if (file == null) return;
                          final bytes = await file.readAsBytes();
                          final storageRef = FirebaseStorage.instance.ref(
                            'buses/${existing?.id ?? codeCtrl.text.trim()}/${DateTime.now().millisecondsSinceEpoch}.jpg',
                          );
                          await storageRef.putData(bytes);
                          imgCtrl.text = await storageRef.getDownloadURL();
                          setLocal(() {});
                        },
                        icon: const Icon(Icons.photo_camera_outlined),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      setLocal(() => saving = true);
                      try {
                        final payload = {
                          'bus_code': codeCtrl.text.trim(),
                          'plate_number': plateCtrl.text.trim(),
                          'model': modelCtrl.text.trim(),
                          'capacity': int.tryParse(capCtrl.text.trim()) ?? 45,
                          'status': status,
                          'assigned_driver_id': driverId,
                          'current_route_id': routeId,
                          'image_url': imgCtrl.text.trim().isEmpty
                              ? null
                              : imgCtrl.text.trim(),
                        };
                        final repo = ref.read(transitRepositoryProvider);
                        if (existing == null) {
                          await repo.createBus(payload);
                        } else {
                          await repo.updateBus(existing.id, payload);
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                      } catch (e) {
                        setLocal(() => saving = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(extractApiError(e))),
                          );
                        }
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DriversTab extends ConsumerWidget {
  const _DriversTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final driversAsync = ref.watch(driversStreamProvider);
    final buses = ref.watch(busesStreamProvider).value ?? const <BusItem>[];

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateDriverDialog(context, ref, buses),
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Create Driver'),
      ),
      body: driversAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => AppErrorState(message: extractApiError(err)),
        data: (drivers) {
          if (drivers.isEmpty) {
            return const AppEmptyState(
              icon: Icons.badge_outlined,
              title: 'No drivers created',
              subtitle: 'Driver accounts are provisioned by Admin with custom role claims.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: drivers.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, idx) {
              final d = drivers[idx];
              final busCode =
                  buses
                      .where((b) => b.id == d.assignedBusId)
                      .map((b) => 'Bus ${b.busCode}')
                      .firstOrNull ??
                  'No bus assigned';

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.secondaryLight.withValues(
                      alpha: 0.16,
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppColors.secondaryLight,
                    ),
                  ),
                  title: Text(
                    d.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${d.email ?? ''} · ${d.phone ?? ''}\n'
                    'License: ${d.licenseNo} · $busCode',
                  ),
                  isThreeLine: true,
                  trailing: Switch(
                    value: d.isActive,
                    onChanged: (val) async {
                      await ref.read(transitRepositoryProvider).updateDriver(
                        d.id,
                        {'is_active': val},
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openCreateDriverDialog(
    BuildContext context,
    WidgetRef ref,
    List<BusItem> buses,
  ) async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController(text: 'Driver@12345');
    final phoneCtrl = TextEditingController(text: '+91');
    final licenseCtrl = TextEditingController();
    String? assignedBusId;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Provision Driver Account'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: passCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Initial Password',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: phoneCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Phone (+country code)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: licenseCtrl,
                    decoration: const InputDecoration(
                      labelText: 'License Number',
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String?>(
                    initialValue: assignedBusId,
                    decoration: const InputDecoration(labelText: 'Assign Bus'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('None'),
                      ),
                      ...buses.map(
                        (b) => DropdownMenuItem<String?>(
                          value: b.id,
                          child: Text('Bus ${b.busCode} (${b.plateNumber})'),
                        ),
                      ),
                    ],
                    onChanged: (v) => setLocal(() => assignedBusId = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      setLocal(() => saving = true);
                      try {
                        await ref.read(transitRepositoryProvider).createDriver({
                          'name': nameCtrl.text.trim(),
                          'email': emailCtrl.text.trim(),
                          'password': passCtrl.text,
                          'phone': phoneCtrl.text.trim(),
                          'license_no': licenseCtrl.text.trim(),
                          'assigned_bus_id': assignedBusId,
                          'is_active': true,
                        });
                        if (ctx.mounted) Navigator.pop(ctx);
                      } catch (e) {
                        setLocal(() => saving = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(extractApiError(e))),
                          );
                        }
                      }
                    },
              child: Text(saving ? 'Creating...' : 'Create Driver'),
            ),
          ],
        ),
      ),
    );
  }
}
