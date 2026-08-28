import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class AdminBannerModel {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String deepLinkType; // 'restaurant', 'category', 'url'
  final String deepLinkTarget;
  final int priority;
  final DateTime validFrom;
  final DateTime validUntil;
  final bool isActive;

  const AdminBannerModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.deepLinkType,
    required this.deepLinkTarget,
    this.priority = 1,
    required this.validFrom,
    required this.validUntil,
    this.isActive = true,
  });
}

class BannerFormModal extends StatefulWidget {
  final AdminBannerModel? banner;
  final Function(AdminBannerModel saved) onSave;

  const BannerFormModal({
    super.key,
    this.banner,
    required this.onSave,
  });

  static void show(
    BuildContext context, {
    AdminBannerModel? banner,
    required Function(AdminBannerModel saved) onSave,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => BannerFormModal(banner: banner, onSave: onSave),
    );
  }

  @override
  State<BannerFormModal> createState() => _BannerFormModalState();
}

class _BannerFormModalState extends State<BannerFormModal> {
  late TextEditingController _titleCtrl;
  late TextEditingController _subtitleCtrl;
  late TextEditingController _imageCtrl;
  late TextEditingController _targetCtrl;
  late TextEditingController _priorityCtrl;

  String _deepLinkType = 'restaurant';
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    final b = widget.banner;
    _titleCtrl = TextEditingController(text: b?.title ?? 'Royal Biryani Feast');
    _subtitleCtrl = TextEditingController(text: b?.subtitle ?? 'Up to 50% OFF on Top Handi Biryanis');
    _imageCtrl = TextEditingController(text: b?.imageUrl ?? 'https://images.unsplash.com/photo-1589302168068-964664d93dc0?w=600');
    _targetCtrl = TextEditingController(text: b?.deepLinkTarget ?? 'rest_01');
    _priorityCtrl = TextEditingController(text: b != null ? '${b.priority}' : '1');

    if (b != null) {
      _deepLinkType = b.deepLinkType;
      _isActive = b.isActive;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subtitleCtrl.dispose();
    _imageCtrl.dispose();
    _targetCtrl.dispose();
    _priorityCtrl.dispose();
    super.dispose();
  }

  void _handleSave() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;

    final priority = int.tryParse(_priorityCtrl.text.trim()) ?? 1;

    final saved = AdminBannerModel(
      id: widget.banner?.id ?? 'banner_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      subtitle: _subtitleCtrl.text.trim(),
      imageUrl: _imageCtrl.text.trim(),
      deepLinkType: _deepLinkType,
      deepLinkTarget: _targetCtrl.text.trim(),
      priority: priority,
      validFrom: widget.banner?.validFrom ?? DateTime.now(),
      validUntil: widget.banner?.validUntil ?? DateTime.now().add(const Duration(days: 30)),
      isActive: _isActive,
    );

    widget.onSave(saved);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 580,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
                          child: const Icon(Icons.view_carousel, color: AppColors.primary, size: 22),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.banner == null ? 'Create Homepage Banner Campaign' : 'Edit Banner Campaign',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const Divider(height: 20),

              // Title & Subtitle
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('CAMPAIGN TITLE *', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(hintText: 'e.g. Royal Biryani Feast 50% OFF', isDense: true),
                  ),
                  const SizedBox(height: 12),
                  const Text('SUBTITLE / TAGLINE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _subtitleCtrl,
                    decoration: const InputDecoration(hintText: 'e.g. Authentic Dum Biryani with Free Delivery', isDense: true),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Image URL
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('BANNER IMAGE URL / ASSET *', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _imageCtrl,
                    decoration: const InputDecoration(hintText: 'https://images.unsplash.com/...', isDense: true),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Deep-Link Type & Target
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('DEEP-LINK ACTION *', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        DropdownButtonFormField<String>(
                          value: _deepLinkType,
                          isExpanded: true,
                          isDense: true,
                          decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                          items: const [
                            DropdownMenuItem(value: 'restaurant', child: Text('Restaurant Screen', style: TextStyle(fontSize: 11))),
                            DropdownMenuItem(value: 'category', child: Text('Food Category', style: TextStyle(fontSize: 11))),
                            DropdownMenuItem(value: 'url', child: Text('Web Landing URL', style: TextStyle(fontSize: 11))),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _deepLinkType = val);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('TARGET ID / URL *', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _targetCtrl,
                          decoration: const InputDecoration(hintText: 'e.g. rest_01 or biryani', isDense: true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('SORT PRIORITY', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _priorityCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(hintText: '1', isDense: true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Active Switch
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Banner Status (Active / Live in App Carousel)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                subtitle: const Text('When active, this banner slide displays prominently on the customer app home screen.', style: TextStyle(fontSize: 11)),
                value: _isActive,
                activeColor: AppColors.vegGreen,
                onChanged: (val) => setState(() => _isActive = val),
              ),
              const SizedBox(height: 16),

              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.check, size: 16, color: Colors.white),
                    label: const Text('SAVE BANNER ➔', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
                    onPressed: _handleSave,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
