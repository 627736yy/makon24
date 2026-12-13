import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../models/inquiry.dart';
import '../../models/property.dart';
import '../../services/api_service.dart';
import '../../services/app_state.dart';
import '../../widgets/common.dart';
import '../properties/property_details_screen.dart';

/// Murojaatlar: kelganlar (mening e'lonlarimga) va yuborilganlar.
class InquiriesScreen extends StatelessWidget {
  final int initialTab;

  const InquiriesScreen({super.key, this.initialTab = 0});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Murojaatlar'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.move_to_inbox_outlined), text: 'Kelganlar'),
              Tab(icon: Icon(Icons.outbox_outlined), text: 'Yuborilganlar'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _InquiryList(received: true),
            _InquiryList(received: false),
          ],
        ),
      ),
    );
  }
}

class _InquiryList extends StatefulWidget {
  final bool received;

  const _InquiryList({required this.received});

  @override
  State<_InquiryList> createState() => _InquiryListState();
}

class _InquiryListState extends State<_InquiryList> with AutomaticKeepAliveClientMixin {
  List<Inquiry> items = [];
  bool loading = true;
  String? error;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = widget.received
          ? await ApiService.getReceivedInquiries()
          : await ApiService.getSentInquiries();
      if (!mounted) return;
      setState(() => items = result);
      if (widget.received) InquiryBadgeController.instance.refresh();
    } on ApiException catch (e) {
      if (mounted) setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _updateStatus(Inquiry inquiry) async {
    final updated = await showModalBottomSheet<Inquiry>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _StatusSheet(inquiry: inquiry),
    );
    if (updated == null || !mounted) return;
    setState(() {
      final index = items.indexWhere((e) => e.id == updated.id);
      if (index >= 0) items[index] = updated;
    });
    InquiryBadgeController.instance.refresh();
    showMessage(context, 'Murojaat holati: ${updated.statusLabel}');
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (loading && items.isEmpty) return const LoadingView();
    if (error != null && items.isEmpty) return ErrorView(message: error!, onRetry: load);
    if (items.isEmpty) {
      return EmptyView(
        icon: widget.received ? Icons.move_to_inbox_outlined : Icons.outbox_outlined,
        title: widget.received ? 'Hozircha murojaatlar kelmagan' : 'Siz hali murojaat yubormagansiz',
        subtitle: widget.received
            ? 'Eʼlonlaringizga mijozlar yozganda shu yerda koʻrinadi.'
            : 'Eʼlon sahifasidagi “Murojaat yuborish” tugmasi orqali egasiga yozing.',
      );
    }
    return RefreshIndicator(
      onRefresh: load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: _InquiryCard(
              inquiry: items[index],
              received: widget.received,
              onUpdateStatus: () => _updateStatus(items[index]),
            ),
          ),
        ),
      ),
    );
  }
}

class _InquiryCard extends StatelessWidget {
  final Inquiry inquiry;
  final bool received;
  final VoidCallback onUpdateStatus;

  const _InquiryCard({required this.inquiry, required this.received, required this.onUpdateStatus});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => openPropertyDetails(
                context,
                Property(id: inquiry.propertyId, title: inquiry.propertyTitle, imageUrl: inquiry.propertyImageUrl),
              ),
              child: Row(
                children: [
                  NetworkImageBox(
                    url: inquiry.propertyImageUrl,
                    width: 56,
                    height: 56,
                    iconSize: 22,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(inquiry.propertyTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text(
                          received ? 'Kimdan: ${inquiry.senderName}' : 'Kimga: ${inquiry.ownerName}',
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  StatusChip.inquiry(inquiry.status, inquiry.statusLabel),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SelectableText(inquiry.message, style: const TextStyle(height: 1.4)),
            if (received && inquiry.contactPhone.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.phone_outlined, size: 18, color: AppColors.primary),
                  const SizedBox(width: 6),
                  SelectableText(Formatters.phone(inquiry.contactPhone),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  IconButton(
                    tooltip: 'Nusxa olish',
                    iconSize: 18,
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: '+${inquiry.contactPhone}'));
                      if (context.mounted) showMessage(context, 'Telefon raqam nusxalandi');
                    },
                    icon: const Icon(Icons.copy),
                  ),
                ],
              ),
            ],
            if (inquiry.reply != null) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(received ? 'Sizning javobingiz' : 'Eʼlon egasining javobi',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 12)),
                    const SizedBox(height: 4),
                    SelectableText(inquiry.reply!),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(Formatters.date(inquiry.createdAt),
                      style: const TextStyle(color: AppColors.textSubtle, fontSize: 12)),
                ),
                if (received)
                  TextButton.icon(
                    onPressed: onUpdateStatus,
                    icon: const Icon(Icons.edit_note, size: 20),
                    label: const Text('Holat / javob'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusSheet extends StatefulWidget {
  final Inquiry inquiry;

  const _StatusSheet({required this.inquiry});

  @override
  State<_StatusSheet> createState() => _StatusSheetState();
}

class _StatusSheetState extends State<_StatusSheet> {
  late String status = widget.inquiry.status == 'NEW' ? 'IN_PROGRESS' : widget.inquiry.status;
  late final reply = TextEditingController(text: widget.inquiry.reply ?? '');
  bool saving = false;

  @override
  void dispose() {
    reply.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (reply.text.trim().length > 1000) {
      showMessage(context, 'Javob 1000 belgidan oshmasin');
      return;
    }
    setState(() => saving = true);
    try {
      final updated = await ApiService.updateInquiryStatus(widget.inquiry.id, status, reply: reply.text.trim());
      if (mounted) Navigator.pop(context, updated);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => saving = false);
        showMessage(context, e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          const Text('Murojaat holati', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final entry in Labels.inquiryStatuses.entries)
                ChoiceChip(
                  label: Text(entry.value),
                  selected: status == entry.key,
                  onSelected: saving ? null : (_) => setState(() => status = entry.key),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: reply,
            maxLines: 4,
            maxLength: 1000,
            decoration: const InputDecoration(
              labelText: 'Mijozga javob (ixtiyoriy)',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: saving ? null : _save,
              child: saving
                  ? const SizedBox(
                      width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Saqlash'),
            ),
          ),
        ],
      ),
    );
  }
}
