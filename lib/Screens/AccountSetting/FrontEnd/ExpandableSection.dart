import 'package:flutter/material.dart';

class ExpandableSection extends StatefulWidget {
  final String title;
  final IconData icon;
  final List<SubItem> items;

  const ExpandableSection({
    required this.title,
    required this.icon,
    required this.items,
    super.key,
  });

  @override
  State<ExpandableSection> createState() => ExpandableSectionState();
}

class ExpandableSectionState extends State<ExpandableSection> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header row
        InkWell(
          onTap: () => setState(() => expanded = !expanded),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFFE5E5E5)),
                bottom: BorderSide(color: Color(0xFFE5E5E5)),
              ),
              color: Colors.white,
            ),
            child: Row(
              children: [
                Icon(widget.icon, color: Colors.grey[700]),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(
                  expanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.grey[600],
                ),
              ],
            ),
          ),
        ),

        // Expandable items
        if (expanded)
          Column(
            children: widget.items
                .map((it) => InkWell(
                      onTap: it.onTap, // ✅ callback trigger
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(it.icon, color: Colors.grey[700]),
                            const SizedBox(width: 12),
                            Text(
                              it.title,
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ))
                .toList(),
          ),
      ],
    );
  }
}

/* ---------------- Data Models ---------------- */

class SubItem {
  final String title;
  final IconData icon;
  final VoidCallback? onTap; // ✅ add callback
  const SubItem(this.title, this.icon, {this.onTap});
}
