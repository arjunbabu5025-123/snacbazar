import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../government_support_data.dart';

class SchemeCard extends StatefulWidget {
  final GovernmentScheme scheme;
  final bool isExpanded;
  final ValueChanged<bool> onExpansionChanged;

  const SchemeCard({
    super.key,
    required this.scheme,
    required this.isExpanded,
    required this.onExpansionChanged,
  });

  @override
  State<SchemeCard> createState() => _SchemeCardState();
}

class _SchemeCardState extends State<SchemeCard> {

  Widget buildSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        ...items.map(
              (e) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "• ",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Expanded(
                  child: Text(
                    e,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: Color(0xff475569),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = widget.scheme;
    bool isExpanded = widget.isExpanded;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              scheme.icon,
              color: const Color(0xff0EA5E9),
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                scheme.title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: const Border(
              left: BorderSide(
                color: Color(0xff0EA5E9),
                width: 4,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.05),
                blurRadius: 8,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                scheme.heading,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              Text(
                scheme.description,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.8,
                  color: Color(0xff64748B),
                ),
              ),

              const SizedBox(height: 20),

              InkWell(
                onTap: () {
                  widget.onExpansionChanged(!widget.isExpanded);
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Funding Available",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: const Color(0xff0EA5E9),
                      ),
                      child: Icon(
                        widget.isExpanded ? Icons.remove : Icons.add,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),

              if (widget.isExpanded) ...[
                const SizedBox(height: 15),

                ...scheme.funding.map(
                      (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "• ",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Expanded(
                          child: Text(
                            e,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.6,
                              color: Color(0xff475569),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                if (scheme.eligibility != null && scheme.eligibility!.isNotEmpty)
                buildSection(
                  "Eligibility Criteria",
                  scheme.eligibility!,
                ),
                const SizedBox(height: 20),

                if (scheme.documents != null && scheme.documents!.isNotEmpty)
                  buildSection(
                    "Required Documents",
                    scheme.documents!,
                  ),

                const SizedBox(height: 20),

                if (scheme.portalUrl != null)
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await launchUrl(
                          Uri.parse(scheme.portalUrl!),
                          mode: LaunchMode.externalApplication,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(
                        Icons.open_in_new,
                        color: Colors.white,
                      ),
                      label: const Text(
                        "Visit Official Portal",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ]
            ],
          ),
        ),

        const SizedBox(height: 35),
      ],
    );
  }
}