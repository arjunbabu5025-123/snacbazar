import 'package:flutter/material.dart';
import '../government_support_data.dart';

class SchemeCard extends StatefulWidget {
  final GovernmentScheme scheme;

  const SchemeCard({
    super.key,
    required this.scheme,
  });

  @override
  State<SchemeCard> createState() => _SchemeCardState();
}

class _SchemeCardState extends State<SchemeCard> {
  bool isExpanded = false;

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
                  setState(() {
                    isExpanded = !isExpanded;
                  });
                },
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xff0EA5E9),
                  ),
                  child: Icon(
                    isExpanded ? Icons.remove : Icons.add,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),

              if (isExpanded) ...[
                const SizedBox(height: 25),

                buildSection(
                  "Funding Available",
                  scheme.funding,
                ),

                const SizedBox(height: 20),

                buildSection(
                  "Eligibility Criteria",
                  scheme.eligibility,
                ),

                const SizedBox(height: 20),

                buildSection(
                  "Required Documents",
                  scheme.documents,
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