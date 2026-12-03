// Business details used across the site and in structured data.
// Update here and every page, the footer and the JSON-LD pick it up.
export const SITE = {
  name: 'CalicoWay',
  legalName: 'CalicoWay LLC',
  url: 'https://www.calicoway.com',
  tagline: 'Custom software, web and mobile development',
  description:
    'CalicoWay is a custom software development and IT consulting company in Diamondhead, Mississippi, building web and mobile apps, AI-powered business tools, cloud solutions, databases and business portals.',
  email: 'info@calicoway.com',
  address: {
    street: '6528 Iolani Court',
    city: 'Diamondhead',
    region: 'MS',
    postalCode: '39525',
    country: 'US',
  },
  hours: { days: 'Monday – Friday', open: '09:00', close: '17:30', label: '9:00 am – 5:30 pm' },
  // Contact form endpoint. Defaults to the C# handler (public/contact.ashx) that runs on the MochaHost IIS server.
  formEndpoint: import.meta.env.PUBLIC_FORM_ENDPOINT ?? '/contact.ashx',
};

export const NAV = [
  { href: '/', label: 'Home' },
  { href: '/about', label: 'About' },
  { href: '/services', label: 'Services' },
  { href: '/technology', label: 'Technology' },
  { href: '/contact', label: 'Contact' },
];

export const SERVICES = [
  {
    id: 'custom-software',
    image: { src: '/images/custom-software-development.webp', width: 300, height: 200, alt: 'Source code on a screen next to a keyboard' },
    icon: 'code',
    title: 'Custom Software Development',
    summary: 'Software designed around how your business actually works.',
    body: [
      'We design and develop custom applications, databases, websites and mobile apps for businesses in a wide range of industries. We start by analyzing your needs, pick the right technology for the job, and build working prototypes so you can see progress early.',
      'Once the prototypes are tested and the requirements are final, we design the complete solution and test it thoroughly so it performs the way your team needs it to.',
    ],
  },
  {
    id: 'ai-integration',
    image: { src: '/images/ai-integration.webp', width: 800, height: 450, alt: 'Circuit board shaped like a brain, representing artificial intelligence' },
    icon: 'sparkle',
    title: 'AI Integration',
    summary: 'Put AI to work inside the software your business already uses.',
    body: [
      'We add practical AI features to custom and existing applications: assistants that answer questions from your own documents and data, automated document and email processing, smart search, and summaries that save your team hours of reading.',
      'We start with a specific business problem, choose the right AI model and approach for it, and build it so your data stays secure and under your control.',
    ],
  },
  {
    id: 'web-development',
    image: { src: '/images/website-development.webp', width: 298, height: 160, alt: 'Illustration of responsive website design across devices' },
    icon: 'globe',
    title: 'Website Development',
    summary: 'Fast, search-friendly websites that make a strong first impression.',
    body: [
      'Your website is often the first impression a potential client has of your company. We build custom websites that load quickly, work on every device, and are structured to be found in search.',
    ],
  },
  {
    id: 'mobile-apps',
    image: { src: '/images/mobile-app-development.webp', width: 300, height: 169, alt: 'Smartphone surrounded by mobile app icons' },
    icon: 'phone',
    title: 'Mobile Application Development',
    summary: 'iOS, Android and cross-platform apps, delivered on time and on budget.',
    body: [
      'We have years of end-to-end mobile development experience. Our senior engineers bring deep back-end and integration experience, so your app connects cleanly to the systems you already run. We build for iOS, Android and the modern web.',
    ],
  },
  {
    id: 'cloud-solutions',
    image: { src: '/images/cloud-solutions.webp', width: 800, height: 450, alt: '3D cloud connected to a computer server, representing cloud computing' },
    icon: 'cloud',
    title: 'Cloud Solutions',
    summary: 'Cloud-native apps and smooth migrations to Microsoft Azure.',
    body: [
      'We build new applications for the cloud and move existing ones there. That includes planning and migrating on-premises applications and SQL Server databases to Microsoft Azure, and designing secure, scalable hosting that grows with your business.',
      'The result is less hardware to maintain, better uptime, and the flexibility to pay only for what you use.',
    ],
  },
  {
    id: 'dba-services',
    image: { src: '/images/database-dba-services.webp', width: 300, height: 177, alt: 'Database servers connected to laptops' },
    icon: 'database',
    title: 'Database (DBA) Services',
    summary: 'Tuning, maintenance plans and performance work for your data.',
    body: [
      'We create custom maintenance plans that maximize database performance and reliability. Our certified SQL Server DBA has years of experience analyzing and optimizing databases, and we make sure your information is safe and available whenever you need it.',
    ],
  },
  {
    id: 'business-portals',
    image: { src: '/images/business-portals.webp', width: 299, height: 178, alt: 'Business portal on a laptop at the center of a meeting table' },
    icon: 'layout',
    title: 'Business Portals & Dashboards',
    summary: 'Secure, web-based portals and dashboards for staff, partners and customers.',
    body: [
      'Portals give each user an individualized view of information, applications and business functions — securely, from anywhere, in real time. They increase productivity, close communication gaps and strengthen customer service.',
      'We have designed and built executive dashboards, B2B portals, and employee, customer and customer-support portals.',
    ],
  },
  {
    id: 'legacy-migration',
    image: { src: '/images/legacy-migration.webp', width: 295, height: 130, alt: 'Leap from old books to a modern laptop' },
    icon: 'refresh',
    title: 'Legacy Integration & Migration',
    summary: 'Connect or modernize older systems without disrupting the business.',
    body: [
      'We integrate legacy and mainframe applications with the rest of your portfolio, and migrate older applications to modern web, desktop and mobile platforms.',
    ],
  },
  {
    id: 'reporting',
    image: { src: '/images/reporting-services.webp', width: 300, height: 129, alt: 'Business report charts and graphs' },
    icon: 'chart',
    title: 'Reporting Services',
    summary: 'Reports and dashboards that turn your data into decisions.',
    body: [
      'We build interactive dashboards and paginated reports with Microsoft Power BI and Power BI Report Server, plus Excel and PDF output for the reports your team already relies on.',
      'Microsoft has replaced SQL Server Reporting Services (SSRS) with Power BI Report Server starting with SQL Server 2025. We migrate existing SSRS and Crystal Reports to Power BI so your reporting stays supported.',
    ],
  },
  {
    id: 'it-consulting',
    image: { src: '/images/it-consulting.webp', width: 300, height: 115, alt: 'Analyze, design, develop and implement planning concept' },
    icon: 'compass',
    title: 'IT Consulting',
    summary: 'Practical technology strategy matched to your business goals.',
    body: [
      'In a fast-changing technology landscape, the right tools and a clear plan are key to success. Our business and technology consultants combine functional and industry experience to guide software, web and database decisions.',
    ],
  },
] as const;
