// Campus seed data: public `projects` and `events` catalogues.
//
// Every date is computed relative to seed time so the catalogue is always
// "live": application deadlines and event dates sit in the future, and the
// community lunches land on the next three Wednesdays. Re-running the seed
// updates the same stable ids.

const { DAY_MS, daysFromNow, today } = require('./util');

/** The next `count` occurrences of a weekday (0 = Sunday ... 6 = Saturday), starting tomorrow. */
function nextWeekdays(weekday, count, hour, minute) {
  const out = [];
  const base = today();
  let offset = ((weekday - base.getDay() + 7) % 7) || 7;
  while (out.length < count) {
    const d = new Date(base.getTime() + offset * DAY_MS);
    d.setHours(hour, minute, 0, 0);
    out.push(d);
    offset += 7;
  }
  return out;
}

function eligibility(minYear, maxYear, departments, description) {
  return { minYear, maxYear, departments, description };
}

const NO_STIPEND = { amount: 0, type: 'none' };
const monthly = (amount) => ({ amount, type: 'monthly' });
const oneTime = (amount) => ({ amount, type: 'oneTime' });

const createdAt = daysFromNow(-3, 10);

const projects = [
  {
    id: 'project_campus_navigation',
    title: 'Campus Navigation App',
    description:
      'Build an indoor and outdoor wayfinding app for the Central Campus in Flutter. ' +
      'The team maps every block, lab and cafeteria, and ships a beta for freshers by the end of the semester.',
    department: 'Computer Science',
    category: 'technical',
    requiredSkills: ['Flutter', 'Firebase', 'UI Design'],
    eligibility: eligibility(2, 4, ['Computer Science', 'Data Science', 'Engineering'],
      'Second year and above from computing or engineering departments.'),
    teamSize: 6,
    currentMembers: 2,
    startDate: daysFromNow(21, 9),
    endDate: daysFromNow(120, 17),
    applicationDeadline: daysFromNow(14, 23, 59),
    status: 'open',
    selectionMode: 'review',
    stipend: monthly(3000),
    coordinatorName: 'Dr. Meera Nair',
    coordinatorEmail: 'meera.nair@christuniversity.in',
    createdAt,
  },
  {
    id: 'project_library_assistant',
    title: 'Library Student Assistant',
    description:
      'Help the Knowledge Centre with shelving, issue desk support and the weekend reading room. ' +
      'Flexible shifts of 8 hours a week that fit around classes.',
    department: 'Other',
    category: 'campusJob',
    requiredSkills: ['Communication', 'Time management'],
    eligibility: eligibility(1, null, [], 'Open to every enrolled student.'),
    teamSize: 10,
    currentMembers: 6,
    startDate: daysFromNow(7, 9),
    endDate: daysFromNow(150, 17),
    applicationDeadline: daysFromNow(20, 23, 59),
    status: 'open',
    selectionMode: 'instant',
    stipend: monthly(2500),
    coordinatorName: 'Ms. Anitha Joseph',
    coordinatorEmail: 'library@christuniversity.in',
    createdAt,
  },
  {
    id: 'project_placement_analytics',
    title: 'Placement Data Analytics',
    description:
      'Work with the placement cell to clean five years of placement data, build dashboards in Python and ' +
      'present insights to department heads. Ideal for students exploring data careers.',
    department: 'Data Science',
    category: 'research',
    requiredSkills: ['Python', 'Pandas', 'Data Visualisation'],
    eligibility: eligibility(3, 5, ['Data Science', 'Computer Science', 'Economics'],
      'Final year students and postgraduates with a statistics background.'),
    teamSize: 4,
    currentMembers: 1,
    startDate: daysFromNow(18, 9),
    endDate: daysFromNow(90, 17),
    applicationDeadline: daysFromNow(10, 23, 59),
    status: 'open',
    selectionMode: 'review',
    stipend: oneTime(8000),
    coordinatorName: 'Prof. Sanjay Rao',
    coordinatorEmail: 'sanjay.rao@christuniversity.in',
    createdAt,
  },
  {
    id: 'project_fest_media_crew',
    title: 'Blossoms Fest Media Crew',
    description:
      'Photograph, film and edit content for the annual cultural fest. Crew members get press access ' +
      'to every stage and credit on the official aftermovie.',
    department: 'Media Studies',
    category: 'cultural',
    requiredSkills: ['Photography', 'Video editing', 'Social media'],
    eligibility: eligibility(1, null, [], 'Any student with a portfolio, however small.'),
    teamSize: 12,
    currentMembers: 9,
    startDate: daysFromNow(12, 9),
    endDate: daysFromNow(40, 17),
    applicationDeadline: daysFromNow(9, 23, 59),
    status: 'open',
    selectionMode: 'instant',
    stipend: NO_STIPEND,
    coordinatorName: 'Mr. Rohan Dsouza',
    coordinatorEmail: 'media.cell@christuniversity.in',
    createdAt,
  },
  {
    id: 'project_peer_tutoring',
    title: 'Peer Tutoring Programme',
    description:
      'Tutor first-year students in mathematics, statistics and programming for two evenings a week. ' +
      'Tutors receive training from the Centre for Academic Excellence.',
    department: 'Science',
    category: 'academic',
    requiredSkills: ['Mathematics', 'Teaching', 'Patience'],
    eligibility: eligibility(2, null, [], 'Second year and above with a CGPA of 8 or higher.'),
    teamSize: 15,
    currentMembers: 4,
    startDate: daysFromNow(10, 9),
    endDate: daysFromNow(100, 17),
    applicationDeadline: daysFromNow(25, 23, 59),
    status: 'open',
    selectionMode: 'review',
    stipend: monthly(2000),
    coordinatorName: 'Dr. Priya Menon',
    coordinatorEmail: 'cae@christuniversity.in',
    createdAt,
  },
  {
    id: 'project_green_campus',
    title: 'Green Campus Audit',
    description:
      'Survey waste, water and energy use across hostels and academic blocks, then draft the ' +
      'sustainability report submitted to the university council.',
    department: 'Science',
    category: 'social',
    requiredSkills: ['Field work', 'Report writing', 'Excel'],
    eligibility: eligibility(1, 3, [], 'Undergraduate students in years one to three.'),
    teamSize: 8,
    currentMembers: 8,
    startDate: daysFromNow(5, 9),
    endDate: daysFromNow(60, 17),
    applicationDeadline: daysFromNow(15, 23, 59),
    status: 'open',
    selectionMode: 'instant',
    stipend: NO_STIPEND,
    coordinatorName: 'Dr. Kavitha Iyer',
    coordinatorEmail: 'green.campus@christuniversity.in',
    createdAt,
  },
  {
    id: 'project_moot_court_research',
    title: 'Moot Court Research Assistants',
    description:
      'Support the national moot court team with case research, memorial drafting and citation checks ' +
      'ahead of the regional rounds.',
    department: 'Law',
    category: 'research',
    requiredSkills: ['Legal research', 'Drafting', 'Citation'],
    eligibility: eligibility(2, 5, ['Law'], 'Law students from the second year onwards.'),
    teamSize: 5,
    currentMembers: 2,
    startDate: daysFromNow(8, 9),
    endDate: daysFromNow(75, 17),
    applicationDeadline: daysFromNow(6, 23, 59),
    status: 'open',
    selectionMode: 'review',
    stipend: oneTime(5000),
    coordinatorName: 'Prof. Arjun Bhat',
    coordinatorEmail: 'mootcourt@christuniversity.in',
    createdAt,
  },
  {
    id: 'project_startup_incubator_interns',
    title: 'Incubation Centre Interns',
    description:
      'Join the campus incubator to run founder office hours, maintain the mentor directory and help ' +
      'student startups prepare pitch decks.',
    department: 'Management',
    category: 'campusJob',
    requiredSkills: ['Business writing', 'Canva', 'Networking'],
    eligibility: eligibility(2, null, ['Management', 'Commerce', 'Economics'],
      'Second year and above from business departments.'),
    teamSize: 4,
    currentMembers: 1,
    startDate: daysFromNow(14, 9),
    endDate: daysFromNow(110, 17),
    applicationDeadline: daysFromNow(12, 23, 59),
    status: 'open',
    selectionMode: 'review',
    stipend: monthly(4000),
    coordinatorName: 'Ms. Divya Krishnan',
    coordinatorEmail: 'incubator@christuniversity.in',
    createdAt,
  },
  {
    id: 'project_wellness_ambassadors',
    title: 'Student Wellness Ambassadors',
    description:
      'Run peer listening circles and mental health awareness weeks with the Centre for Counselling. ' +
      'Ambassadors complete a certified 12-hour training first.',
    department: 'Psychology',
    category: 'social',
    requiredSkills: ['Empathy', 'Facilitation', 'Event planning'],
    eligibility: eligibility(1, null, [], 'Open to all; psychology students are especially welcome.'),
    teamSize: 20,
    currentMembers: 11,
    startDate: daysFromNow(9, 9),
    endDate: null,
    applicationDeadline: daysFromNow(30, 23, 59),
    status: 'open',
    selectionMode: 'instant',
    stipend: NO_STIPEND,
    coordinatorName: 'Dr. Shalini Thomas',
    coordinatorEmail: 'counselling@christuniversity.in',
    createdAt,
  },
  {
    id: 'project_iot_smart_classroom',
    title: 'IoT Smart Classroom Pilot',
    description:
      'Prototype occupancy-based lighting and air-quality sensors for two classrooms in Block IV, ' +
      'with a live dashboard for the facilities team.',
    department: 'Engineering',
    category: 'technical',
    requiredSkills: ['Arduino', 'MQTT', 'Python'],
    eligibility: eligibility(3, 4, ['Engineering', 'Computer Science'],
      'Third and fourth year engineering or computer science students.'),
    teamSize: 5,
    currentMembers: 5,
    startDate: daysFromNow(-20, 9),
    endDate: daysFromNow(70, 17),
    applicationDeadline: daysFromNow(-25, 23, 59),
    status: 'inProgress',
    selectionMode: 'review',
    stipend: oneTime(10000),
    coordinatorName: 'Dr. Vikram Shetty',
    coordinatorEmail: 'vikram.shetty@christuniversity.in',
    createdAt: daysFromNow(-45, 10),
  },
  {
    id: 'project_alumni_oral_history',
    title: 'Alumni Oral History Archive',
    description:
      'Record and transcribe interviews with alumni from the first graduating batches for the ' +
      'university archives. Completed in the previous semester.',
    department: 'Arts',
    category: 'academic',
    requiredSkills: ['Interviewing', 'Transcription', 'Archiving'],
    eligibility: eligibility(1, null, ['Arts', 'Media Studies'], 'Arts and media students.'),
    teamSize: 6,
    currentMembers: 6,
    startDate: daysFromNow(-120, 9),
    endDate: daysFromNow(-10, 17),
    applicationDeadline: daysFromNow(-130, 23, 59),
    status: 'closed',
    selectionMode: 'review',
    stipend: oneTime(3000),
    coordinatorName: 'Dr. Leena Mathew',
    coordinatorEmail: 'archives@christuniversity.in',
    createdAt: daysFromNow(-140, 10),
  },
  {
    id: 'project_commerce_fest_finance',
    title: 'Commerce Fest Finance Desk',
    description:
      'Manage sponsorship invoices, vendor payments and the daily cash reconciliation for the ' +
      'department fest under the faculty treasurer.',
    department: 'Commerce',
    category: 'cultural',
    requiredSkills: ['Tally', 'Excel', 'Attention to detail'],
    eligibility: eligibility(2, 3, ['Commerce', 'Management'], 'Second and third year commerce or management students.'),
    teamSize: 3,
    currentMembers: 0,
    startDate: daysFromNow(16, 9),
    endDate: daysFromNow(35, 17),
    applicationDeadline: daysFromNow(11, 23, 59),
    status: 'open',
    selectionMode: 'instant',
    stipend: oneTime(1500),
    coordinatorName: 'Prof. Nisha Verghese',
    coordinatorEmail: 'commerce.fest@christuniversity.in',
    createdAt,
  },
];

const [lunch1, lunch2, lunch3] = nextWeekdays(3, 3, 12, 30);

function communityLunch(id, date, title, description, venue, campus, maxParticipants) {
  return {
    id,
    title,
    description,
    organizer: 'Centre for Social Action',
    category: 'communityLunch',
    eventDate: date,
    endDate: null,
    timeLabel: '12:30 PM - 1:45 PM',
    venue,
    campus,
    maxParticipants,
    currentParticipants: 0,
    entryFee: 0,
    isRegistrationOpen: true,
    registrationDeadline: new Date(date.getTime() - 2 * 60 * 60 * 1000),
    isCommunityLunch: true,
    imageUrl: null,
    createdAt,
  };
}

const events = [
  {
    id: 'event_flutter_workshop',
    title: 'Flutter for Beginners Workshop',
    description:
      'A hands-on Saturday workshop that takes you from zero to a working expense tracker in Flutter. ' +
      'Bring a laptop with Flutter installed; the setup guide is shared on registration.',
    organizer: 'Department of Computer Science',
    category: 'workshop',
    eventDate: daysFromNow(6, 10),
    endDate: null,
    timeLabel: '10:00 AM - 1:00 PM',
    venue: 'Lab 3, Block II',
    campus: 'Central Campus',
    maxParticipants: 40,
    currentParticipants: 27,
    entryFee: 150,
    isRegistrationOpen: true,
    registrationDeadline: daysFromNow(5, 18),
    isCommunityLunch: false,
    imageUrl: null,
    createdAt,
  },
  {
    id: 'event_ai_ethics_seminar',
    title: 'Seminar: Ethics of Generative AI',
    description:
      'Faculty and industry speakers discuss responsible use of generative AI in academics and the workplace, ' +
      'followed by an open Q&A.',
    organizer: 'Centre for Digital Innovation',
    category: 'seminar',
    eventDate: daysFromNow(9, 14),
    endDate: null,
    timeLabel: '2:00 PM - 4:00 PM',
    venue: 'Auditorium, Block I',
    campus: 'Central Campus',
    maxParticipants: null,
    currentParticipants: 112,
    entryFee: 0,
    isRegistrationOpen: true,
    registrationDeadline: null,
    isCommunityLunch: false,
    imageUrl: null,
    createdAt,
  },
  {
    id: 'event_hackathon_48h',
    title: 'CodeStorm 48-Hour Hackathon',
    description:
      'Teams of up to four build solutions for campus problems over one weekend. Meals, mentors and ' +
      'cloud credits are provided; the top three teams win cash prizes.',
    organizer: 'Developer Student Club',
    category: 'hackathon',
    eventDate: daysFromNow(20, 9),
    endDate: daysFromNow(22, 9),
    timeLabel: 'Fri 9:00 AM - Sun 9:00 AM',
    venue: 'Innovation Hub, Kengeri',
    campus: 'Kengeri Campus',
    maxParticipants: 120,
    currentParticipants: 96,
    entryFee: 300,
    isRegistrationOpen: true,
    registrationDeadline: daysFromNow(17, 23, 59),
    isCommunityLunch: false,
    imageUrl: null,
    createdAt,
  },
  {
    id: 'event_blossoms_cultural_fest',
    title: 'Blossoms Cultural Fest Finale',
    description:
      'The closing night of the annual inter-collegiate fest with the dance, band and fashion finals ' +
      'on the main stage. Entry covers the wristband and the after-party.',
    organizer: 'Student Welfare Office',
    category: 'cultural',
    eventDate: daysFromNow(27, 17),
    endDate: null,
    timeLabel: '5:00 PM - 10:00 PM',
    venue: 'Main Quadrangle',
    campus: 'Central Campus',
    maxParticipants: 800,
    currentParticipants: 412,
    entryFee: 250,
    isRegistrationOpen: true,
    registrationDeadline: daysFromNow(26, 12),
    isCommunityLunch: false,
    imageUrl: null,
    createdAt,
  },
  {
    id: 'event_inter_dept_football',
    title: 'Inter-Department Football Cup',
    description:
      'Seven-a-side knockout tournament between departments. Register as an individual and the sports ' +
      'office assigns you to your department squad.',
    organizer: 'Department of Physical Education',
    category: 'sports',
    eventDate: daysFromNow(13, 7),
    endDate: daysFromNow(14, 18),
    timeLabel: '7:00 AM - 6:00 PM',
    venue: 'Main Football Ground',
    campus: 'Bannerghatta Road Campus',
    maxParticipants: 140,
    currentParticipants: 140,
    entryFee: 100,
    isRegistrationOpen: true,
    registrationDeadline: daysFromNow(11, 18),
    isCommunityLunch: false,
    imageUrl: null,
    createdAt,
  },
  {
    id: 'event_resume_clinic',
    title: 'Resume and LinkedIn Clinic',
    description:
      'Bring a printed resume and get one-to-one feedback from placement officers and alumni recruiters. ' +
      'Slots are fifteen minutes each.',
    organizer: 'Placement Cell',
    category: 'workshop',
    eventDate: daysFromNow(4, 11),
    endDate: null,
    timeLabel: '11:00 AM - 3:00 PM',
    venue: 'Placement Office, Block III',
    campus: 'Central Campus',
    maxParticipants: 60,
    currentParticipants: 58,
    entryFee: 0,
    isRegistrationOpen: true,
    registrationDeadline: daysFromNow(3, 17),
    isCommunityLunch: false,
    imageUrl: null,
    createdAt,
  },
  {
    id: 'event_personal_finance_seminar',
    title: 'Money Matters: Personal Finance for Students',
    description:
      'A chartered accountant walks through budgeting on a stipend, SIPs, credit cards and the tax basics ' +
      'every first-jobber should know.',
    organizer: 'Department of Commerce',
    category: 'seminar',
    eventDate: daysFromNow(16, 15),
    endDate: null,
    timeLabel: '3:00 PM - 4:30 PM',
    venue: 'Seminar Hall, Block II',
    campus: 'Central Campus',
    maxParticipants: 150,
    currentParticipants: 61,
    entryFee: 0,
    isRegistrationOpen: true,
    registrationDeadline: null,
    isCommunityLunch: false,
    imageUrl: null,
    createdAt,
  },
  {
    id: 'event_yeshwanthpur_theatre_night',
    title: 'Open Air Theatre Night',
    description:
      'Student theatre troupes stage three short plays under the stars. Registration is closed as the ' +
      'seating plan has been finalised.',
    organizer: 'Dramatics Club',
    category: 'cultural',
    eventDate: daysFromNow(3, 18, 30),
    endDate: null,
    timeLabel: '6:30 PM - 9:00 PM',
    venue: 'Amphitheatre',
    campus: 'Yeshwanthpur Campus',
    maxParticipants: 200,
    currentParticipants: 187,
    entryFee: 50,
    isRegistrationOpen: false,
    registrationDeadline: daysFromNow(1, 12),
    isCommunityLunch: false,
    imageUrl: null,
    createdAt,
  },
  {
    id: 'event_badminton_open',
    title: 'Campus Badminton Open',
    description:
      'Singles and doubles brackets for beginners and club players. Shuttles are provided; bring your own racquet.',
    organizer: 'Sports Council',
    category: 'sports',
    eventDate: daysFromNow(24, 8),
    endDate: null,
    timeLabel: '8:00 AM - 5:00 PM',
    venue: 'Indoor Stadium',
    campus: 'Kengeri Campus',
    maxParticipants: 64,
    currentParticipants: 22,
    entryFee: 120,
    isRegistrationOpen: true,
    registrationDeadline: daysFromNow(22, 20),
    isCommunityLunch: false,
    imageUrl: null,
    createdAt,
  },
  communityLunch(
    'event_community_lunch_1',
    lunch1,
    'Community Lunch: South Indian Thali',
    'Sit with students and faculty from other departments over a home-style thali. Vegetarian and Jain plates available; just turn up with your registration.',
    'Central Dining Hall, Block II',
    'Central Campus',
    250,
  ),
  communityLunch(
    'event_community_lunch_2',
    lunch2,
    'Community Lunch: Kengeri Kitchen Special',
    'The Kengeri mess opens its doors for a shared lunch with the hostel wardens and research scholars. Come early for the rasam.',
    'Kengeri Mess Hall',
    'Kengeri Campus',
    200,
  ),
  communityLunch(
    'event_community_lunch_3',
    lunch3,
    'Community Lunch: Zero-Waste Wednesday',
    'A plate-clean pledge lunch hosted with the Green Campus team. Register so the kitchen cooks exactly what is needed.',
    'Main Quadrangle Dining',
    'Central Campus',
    null,
  ),
];

module.exports = { collections: { projects, events } };
