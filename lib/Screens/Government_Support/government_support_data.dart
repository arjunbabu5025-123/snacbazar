import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class GovernmentScheme {
  final IconData? icon;
  final String title;
  final String heading;
  final String description;
  final List<String> funding;
  final List<String> eligibility;
  final List<String> documents;

  GovernmentScheme({
     this.icon,
    required this.title,
    required this.heading,
    required this.description,
    required this.funding,
    required this.eligibility,
    required this.documents,
  });
}

List<GovernmentScheme> startupSchemes = [

  GovernmentScheme(
    icon: Icons.star,
    title: "1. Startup India Seed Fund Scheme (SISFS)",

    heading:
    "Providing Financial Assistance for Early-Stage Startups",

    description:
    "The Startup India Seed Fund Scheme provides financial assistance to DPIIT-recognized startups for prototype development, product testing, and market entry. It's one of the most accessible funding options for early-stage startups looking to validate their business ideas and scale operations.",

    funding: [
      "Up to ₹20 Lakh Grant for Proof of Concept, Prototype Development, Product Testing",
      "Up to ₹50 Lakh for Market Entry, Commercialization, Scaling (via debt/convertible instruments)",
    ],

    eligibility: [
      "Must be a DPIIT-recognized Startup",
      "Incorporated within 2 years",
      "Technology-driven business model",
      "Not received more than ₹10 lakh from other government schemes",
    ],

    documents: [
      "Certificate of Incorporation",
      "PAN Card and Founder Aadhaar",
      "Pitch Deck and Business Plan with Financial Projections",
      "Startup Introduction Video",
      "Bank Account Details",
    ],
  ),

  GovernmentScheme(
    icon: Icons.show_chart,
    title: "2. Startup India Fund of Funds (FFS 2.0)",

    heading:
    "Government-Backed Venture Capital Fund for Growth-Stage Startups",

    description:
    "A ₹10,000 crore government-backed fund that invests in startups indirectly through SEBI-registered Venture Capital Funds. It focuses on high-growth and innovation-driven startups across priority technology sectors.",

    funding: [
      "₹10,000 Crore corpus approved by the Government of India",
      "₹50 Lakh - ₹50 Crore Growth capital through VC Funds",
    ],

    eligibility: [
      "Artificial Intelligence & Machine Learning",
      "Deep Tech & Advanced Technologies",
      "Advanced Manufacturing and Semiconductors",
      "Robotics & Automation",
      "Climate Tech and Emerging Technologies",
    ],

    documents: [
      "Visit Official Portal",
    ],
  ),

  GovernmentScheme(
    icon: Icons.receipt,
    title: "3. Credit Guarantee Scheme for Startups (CGSS)",

    heading:
    "Collateral-Free Bank Financing with Government Guarantee Support",

    description:
    "The Credit Guarantee Scheme enables startups to obtain collateral-free loans from banks and financial institutions. The government provides guarantee coverage to reduce lending risk and improve access to finance for startups.",

    funding: [
      "Collateral-free startup loans without pledging assets",
      "Government-backed guarantee support up to 80-85%",
      "Easier access to bank finance with simplified documentation",
      "Reduced risk for lending institutions",
      "Flexible repayment terms and tenure",
    ],

    eligibility: [
      "Startups requiring working capital",
      "Business expansion and infrastructure funding",
      "New product launch and commercialization",
      "Market penetration and geographic expansion",
    ],

    documents: [
      "Visit Official Portal",
    ],
  ),

  GovernmentScheme(
    icon: Icons.receipt,

    title: "4. Startup India Tax Benefits & Incentives",

    heading:
    "Tax Exemptions and Compliance Incentives for Recognized Startups",

    description:
    "Eligible DPIIT-recognized startups can avail comprehensive income tax exemptions, angel tax benefits, and patent filing incentives to significantly reduce operational and compliance costs.",

    funding: [
      "Income Tax Exemption under Section 80-IAC for 3 consecutive assessment years",
      "Angel Tax Exemption on investment - no tax on funds raised from angel investors",
      "Fast-track Patent Filing & Processing - priority examination",
      "Patent Fee Rebate - 80% reduction in patent filing fees",
      "Trademark Registration Benefits - expedited processing",
      "GST Benefits for eligible startups on registration and compliance",
    ],

    eligibility: [
      "DPIIT-recognized startups",
      "Eligible businesses under Startup India",
    ],

    documents: [
      "Visit Official Portal",
    ],
  ),

  GovernmentScheme(
    icon: Icons.laptop,

    title: "5. MeitY SAMRIDH Scheme for Tech Startups",

    heading:
    "Funding and Mentorship for IT, SaaS and Digital Innovation Startups",

    description:
    "The Ministry of Electronics and IT supports IT, SaaS, AI, and digital startups through funding, mentorship, and accelerator programs. It aims to nurture technology-driven entrepreneurs in India's digital ecosystem.",

    funding: [
      "Up to ₹40 Lakh support through approved accelerators",
      "Mentorship from industry experts and technical advisors",
      "Investor Connect programs and networking opportunities",
    ],

    eligibility: [
      "IT & Software Development Startups",
      "SaaS and Cloud-Based Companies",
      "AI & Machine Learning Startups",
      "Mobile App and Web Development Companies",
      "Digital Solutions and EdTech Providers",
    ],

    documents: [
      "Visit Official Portal",
    ],
  ),

  GovernmentScheme(
    icon: Icons.hourglass_full,

    title: "6. BIRAC Funding - Biotechnology & Life Sciences Grants",

    heading:
    "Government Support for Biotech Innovation and Commercialization",

    description:
    "BIRAC (Biotechnology Industry Research Assistance Council) offers grants and seed funding to startups in biotechnology, healthcare, agriculture, and life sciences. The scheme helps transform research ideas into commercially viable products.",

    funding: [
      "BIG Grant - Bio-Innovation Grant up to ₹50 Lakh",
      "Seed Capital - Early-stage funding support",
      "Commercialization Support - Market entry assistance",
    ],

    eligibility: [
      "Healthcare and Pharmaceutical Innovation",
      "Agricultural Biotechnology Solutions",
      "Industrial Biotechnology Applications",
      "Environmental and Sustainability Solutions",
    ],

    documents: [
      "Visit Official Portal",
    ],
  ),

  GovernmentScheme(
    icon: Icons.lightbulb,
    title: "7. Atal Innovation Mission (AIM) - National Innovation Ecosystem",

    heading:
    "Incubation, Acceleration and Innovation Support Across India",

    description:
    "Atal Innovation Mission supports innovation and entrepreneurship through a network of incubators, accelerators, and innovation centers across India. It provides mentorship, networking, and ecosystem support to innovators and startups.",

    funding: [
      "₹10 Lakh - ₹10+ Crore through Atal Incubation Centres",
    ],

    eligibility: [
      "Access to incubation centers and co-working spaces",
      "Mentorship from successful entrepreneurs and industry experts",
      "Investor networking and funding opportunities",
      "Business development and marketing support",
      "Legal, IP, and compliance assistance",
    ],

    documents: [
      "Visit Official Portal",
    ],
  ),

  GovernmentScheme(
    icon: Iconsax.crown,
    title: "8. Prime Minister Special Sector Support Programs",

    heading:
    "Financial and Business Support for Artisans and Specialized Entrepreneurs",

    description:
    "Various Prime Minister schemes provide financial assistance, skill development, and business support for traditional artisans, sector-specific innovators, and self-employed individuals to encourage entrepreneurship and income generation.",

    funding: [
      "PM Vishwakarma Scheme",
      "Up to ₹3 Lakh Collateral-free loans (₹1L + ₹2L tranches)",
      "Support for traditional artisans and craftspeople",
      "Skill upgrade and tool kit assistance",
      "Digital marketing support",
      "Low interest rates on loans",
    ],

    eligibility: [
      "Sector-specific support based on region and industry",
      "Women entrepreneur special schemes",
      "SC/ST business development programs",
      "Minority community enterprise support",
    ],

    documents: [
      "Visit Official Portal",
    ],
  ),
];

List<GovernmentScheme> msmeSchemes = [

  GovernmentScheme(
    title: "PMEGP - Prime Minister Employment Generation Programme",

    heading:
    "Provides financial assistance for setting up new manufacturing and service enterprises with government subsidy to support employment generation and business development.",

    description:
    "Government subsidy support for new enterprises and business expansion.",

    funding: [
      "₹50 Lakh Manufacturing",
      "₹20 Lakh Service Sector",
      "15%-35% Government Subsidy",
    ],

    eligibility: [
      "New enterprise setup",
      "Employment creation",
      "Business expansion",
    ],

    documents: [],
  ),

  GovernmentScheme(
    title: "CGTMSE - Credit Guarantee Fund Trust for MSEs",

    heading:
    "Facilitates collateral-free loans to Micro and Small Enterprises through government-backed guarantees.",

    description:
    "Removes collateral requirements and simplifies bank financing.",

    funding: [
      "Collateral-free bank loans without pledging assets",
      "Government-backed guarantee coverage",
      "No third-party guarantee requirement",
      "Quick loan processing and approval",
    ],

    eligibility: [],

    documents: [
      "Visit Official Portal",
    ],
  ),

  GovernmentScheme(
    title: "RAMP - Raising and Accelerating MSME Performance",

    heading:
    "Comprehensive government program to improve MSME competitiveness.",

    description:
    "Enhances access to finance, technology and market linkages.",

    funding: [
      "₹6,062 Crore National Program Corpus",
    ],

    eligibility: [
      "Technology adoption",
      "Market access",
      "Skill development",
      "Cluster development",
    ],

    documents: [],
  ),

  GovernmentScheme(
    title: "MSE-CDP - Cluster Development Programme",

    heading:
    "Financial assistance for industrial cluster development.",

    description:
    "Supports infrastructure enhancement and productivity improvement.",

    funding: [
      "Infrastructure development",
      "Common facilities",
      "Quality testing",
      "Pollution control systems",
    ],

    eligibility: [],

    documents: [
      "Visit Official Portal",
    ],
  ),

  GovernmentScheme(
    title: "NSIC Credit & Marketing Support Schemes",

    heading:
    "Helps MSMEs access bank credit and market opportunities.",

    description:
    "Supports trade fairs, export promotion and raw material supply.",

    funding: [
      "Credit facilitation",
      "Raw material supply support",
      "Trade fair participation",
      "Export promotion",
    ],

    eligibility: [],

    documents: [],
  ),

  GovernmentScheme(
    title: "Technology Upgradation & Quality Certification Support",

    heading:
    "Supports technology modernization and quality certifications.",

    description:
    "Improves product quality and market competitiveness.",

    funding: [
      "Equipment modernization",
      "Technology adoption",
      "ISO certification support",
      "Technical training",
    ],

    eligibility: [],

    documents: [],
  ),

  GovernmentScheme(
    title: "MSE GIFT Scheme - Green Technologies for Sustainable MSMEs",

    heading:
    "Promotes environmentally sustainable technologies.",

    description:
    "Provides support for green production practices.",

    funding: [
      "Solar energy adoption",
      "Waste management systems",
      "Energy efficiency improvements",
      "Pollution control",
    ],

    eligibility: [],

    documents: [
      "Visit Official Portal",
    ],
  ),

  GovernmentScheme(
    title: "MSE SPICE Scheme - Circular Economy & Resource Efficiency",

    heading:
    "Encourages resource-efficient and sustainable business practices.",

    description:
    "Helps MSMEs adopt circular economy principles.",

    funding: [
      "Circular business model transition",
      "Waste reduction systems",
      "Resource efficiency optimization",
      "Sustainability consulting",
    ],

    eligibility: [],

    documents: [
      "Visit Official Portal",
    ],
  ),

];

