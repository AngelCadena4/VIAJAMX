import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/destinations.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/ui.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key, this.initialDestination});
  final String? initialDestination;
  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final form = GlobalKey<FormState>();
  final budget = TextEditingController(),
      travelers = TextEditingController(text: '1'),
      notes = TextEditingController();
  String? chosen;
  DateTime? start, end;
  int? editId;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    chosen = widget.initialDestination;
  }

  @override
  void dispose() {
    budget.dispose();
    travelers.dispose();
    notes.dispose();
    super.dispose();
  }

  void clear() {
    setState(() {
      editId = null;
      chosen = null;
      start = null;
      end = null;
      budget.clear();
      travelers.text = '1';
      notes.clear();
    });
  }

  Future<void> pickDate(bool isStart) async {
    final now = DateUtils.dateOnly(DateTime.now());
    final first = isStart ? now : (start ?? now);
    final current = isStart ? start : end;
    final initial =
        current != null && !current.isBefore(first) ? current : first;
    final last = DateTime(now.year + 5, 12, 31);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(last) ? last : initial,
      firstDate: first.isAfter(last) ? last : first,
      lastDate: last,
      helpText: isStart ? 'Fecha de salida' : 'Fecha de regreso',
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        start = picked;
        if (end != null && end!.isBefore(picked)) end = null;
      } else {
        end = picked;
      }
    });
  }

  Future<void> save() async {
    if (busy || !(form.currentState?.validate() ?? false)) return;
    if (start == null || end == null) {
      feedback(context, 'Selecciona las dos fechas del viaje.');
      return;
    }
    if (end!.isBefore(start!)) {
      feedback(context, 'El regreso no puede ser antes de la salida.');
      return;
    }
    final b = double.tryParse(budget.text.trim().replaceAll(',', '.'));
    final t = int.tryParse(travelers.text.trim());
    if (b == null ||
        !b.isFinite ||
        b <= 0 ||
        t == null ||
        t < 1 ||
        chosen == null)
      return;
    FocusScope.of(context).unfocus();
    setState(() => busy = true);
    final app = context.read<AppState>();
    try {
      await app.saveTrip(
        Trip(
          id: editId,
          destinationId: chosen!,
          start: start!,
          end: end!,
          budget: b,
          travelers: t,
          notes: notes.text.trim(),
        ),
      );
      if (mounted) {
        feedback(
          context,
          editId == null ? '¡Viaje guardado!' : 'Viaje actualizado.',
        );
        clear();
      }
    } catch (_) {
      if (mounted) feedback(context, 'No se pudo guardar tu viaje.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void edit(Trip t) {
    setState(() {
      editId = t.id;
      chosen = t.destinationId;
      start = t.start;
      end = t.end;
      budget.text = t.budget.toStringAsFixed(2);
      travelers.text = '${t.travelers}';
      notes.text = t.notes;
    });
    final ctx = form.currentContext;
    if (ctx != null)
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        alignment: .05,
      );
  }

  Future<bool> confirmDelete(Trip t) async {
    final app = context.read<AppState>();
    final yes = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('¿Eliminar viaje?'),
            content: Text(
              'Se eliminará tu plan para ${destinationById(t.destinationId).name}.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  'Eliminar',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );
    if (yes != true || !mounted) return false;
    try {
      await app.deleteTrip(t.id!);
      if (mounted) {
        if (editId == t.id) clear();
        feedback(context, 'Viaje eliminado.');
      }
      return true;
    } catch (_) {
      if (mounted) feedback(context, 'No se pudo eliminar.');
      return false;
    }
  }

  Widget dateField(String label, DateTime? value, bool isStart) => InkWell(
    onTap: () => pickDate(isStart),
    borderRadius: BorderRadius.circular(15),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE0E8E2)),
        borderRadius: BorderRadius.circular(15),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, color: teal, size: 16),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value == null ? 'Seleccionar' : dateText(value),
            style: const TextStyle(
              color: ink,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Content(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Brand(),
          const SizedBox(height: 24),
          Text('Mis viajes', style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 7),
          const Text('Organiza tu próxima aventura a tu ritmo.'),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              color: darkTeal,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: Color(0xFF227C7A),
                  child: Icon(
                    Icons.airplane_ticket_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${app.trips.length} ${app.trips.length == 1 ? 'viaje planeado' : 'viajes planeados'}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Presupuesto total: ${money(app.trips.fold<double>(0, (sum, t) => sum + t.budget))}',
                        style: const TextStyle(
                          color: Color(0xFFD4EDE8),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          SectionTitle(
            editId == null ? 'Planea un viaje' : 'Editar viaje',
            subtitle: 'Completa los datos de tu plan.',
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE2E9E3)),
            ),
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    key: ValueKey(chosen),
                    value: chosen,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Destino',
                      prefixIcon: Icon(Icons.place_outlined),
                    ),
                    items:
                        destinations
                            .map(
                              (d) => DropdownMenuItem(
                                value: d.id,
                                child: Text(
                                  d.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: (v) => setState(() => chosen = v),
                    validator:
                        (v) => v == null ? 'Selecciona un destino.' : null,
                  ),
                  const SizedBox(height: 13),
                  Row(
                    children: [
                      Expanded(child: dateField('Salida', start, true)),
                      const SizedBox(width: 10),
                      Expanded(child: dateField('Regreso', end, false)),
                    ],
                  ),
                  const SizedBox(height: 13),
                  TextFormField(
                    controller: budget,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Presupuesto total (MXN)',
                      prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                      hintText: '5000',
                    ),
                    validator: (v) {
                      final n = double.tryParse(
                        (v ?? '').trim().replaceAll(',', '.'),
                      );
                      return n == null || !n.isFinite || n <= 0 || n > 100000000
                          ? 'Escribe un monto entre 1 y 100,000,000.'
                          : null;
                    },
                  ),
                  const SizedBox(height: 13),
                  TextFormField(
                    controller: travelers,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Número de viajeros',
                      prefixIcon: Icon(Icons.groups_outlined),
                    ),
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      return n == null || n < 1 || n > 100
                          ? 'Escribe entre 1 y 100 personas.'
                          : null;
                    },
                  ),
                  const SizedBox(height: 13),
                  TextFormField(
                    controller: notes,
                    maxLines: 3,
                    maxLength: 250,
                    decoration: const InputDecoration(
                      labelText: 'Notas (opcional)',
                      alignLabelWithHint: true,
                      hintText: 'Actividades, hospedaje, transporte...',
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: busy ? null : save,
                    icon:
                        busy
                            ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                            : const Icon(Icons.check_circle_outline),
                    label: Text(
                      editId == null ? 'Guardar viaje' : 'Guardar cambios',
                    ),
                  ),
                  if (editId != null)
                    TextButton(
                      onPressed: busy ? null : clear,
                      child: const Text('Cancelar edición'),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 25),
          const SectionTitle(
            'Mis planes guardados',
            subtitle: 'Desliza un viaje a la izquierda para eliminarlo.',
          ),
          const SizedBox(height: 12),
          if (app.trips.isEmpty)
            const EmptyState(
              icon: Icons.luggage_outlined,
              title: 'Tu maleta está vacía',
              message: 'Crea tu primer viaje con el formulario de arriba.',
            )
          else
            ...app.trips.map((t) {
              final d = destinationById(t.destinationId);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Dismissible(
                  key: ValueKey(t.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.delete_outline, color: Colors.red),
                  ),
                  confirmDismiss: (_) => confirmDelete(t),
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => edit(t),
                      child: Padding(
                        padding: const EdgeInsets.all(11),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 74,
                              height: 86,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: DestinationPhoto(d),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    d.name,
                                    style: const TextStyle(
                                      color: ink,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${dateText(t.start)} – ${dateText(t.end)}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: muted,
                                    ),
                                  ),
                                  Text(
                                    '${money(t.budget)} · ${t.travelers} ${t.travelers == 1 ? 'viajero' : 'viajeros'}',
                                    style: const TextStyle(
                                      color: teal,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                  if (t.notes.isNotEmpty)
                                    Text(
                                      t.notes,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              tooltip: 'Opciones del viaje',
                              onSelected: (choice) {
                                if (choice == 'edit') {
                                  edit(t);
                                } else {
                                  confirmDelete(t);
                                }
                              },
                              itemBuilder:
                                  (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Editar'),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Eliminar'),
                                    ),
                                  ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
