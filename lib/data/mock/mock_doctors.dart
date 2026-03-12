






















































































































































































import '../../models/doctor_model.dart';

/// Mock doctor data for development and offline demo
const List<DoctorModel> kMockDoctors = [
  DoctorModel(
    id: 'd1',
    name: 'Dr. Priya Sharma',
    specialization: 'General Physician',
    qualification: 'MBBS, MD (Medicine)',
    experienceYears: 8,
    rating: 4.8,
    totalReviews: 312,
    consultationFee: 150,
    isAvailableNow: true,
    hospital: 'Rural Health Centre, Bhilwara',
    location: 'Rajasthan',
    languages: ['Hindi', 'English', 'Rajasthani'],
    about:
        'Dr. Priya Sharma specializes in treating common rural health issues including fever, infections, and chronic disease management. She is passionate about accessible healthcare.',
    specialties: ['Primary Care', 'Preventive Health', 'Diabetes Management'],
  ),
  DoctorModel(
    id: 'd2',
    name: 'Dr. Arjun Patel',
    specialization: 'Pediatrician',
    qualification: 'MBBS, MD (Pediatrics)',
    experienceYears: 12,
    rating: 4.9,
    totalReviews: 589,
    consultationFee: 200,
    isAvailableNow: false,
    hospital: 'District Hospital, Vadodara',
    location: 'Gujarat',
    languages: ['Hindi', 'English', 'Gujarati'],
    about:
        'Dr. Arjun has over 12 years of experience in pediatric care including neonatal, childhood nutrition, and immunization programs.',
    specialties: ['Child Care', 'Neonatal', 'Vaccination', 'Growth & Development'],
  ),
  DoctorModel(
    id: 'd3',
    name: 'Dr. Lakshmi Reddy',
    specialization: 'Gynaecologist',
    qualification: 'MBBS, MS (Gynaecology)',
    experienceYears: 10,
    rating: 4.7,
    totalReviews: 427,
    consultationFee: 300,
    isAvailableNow: true,
    hospital: 'Women & Child Hospital, Hyderabad',
    location: 'Telangana',
    languages: ['Telugu', 'Hindi', 'English'],
    about:
        'Dr. Lakshmi is committed to improving maternal and women\'s health outcomes in rural Telangana, with expertise in high-risk pregnancies.',
    specialties: ['Maternal Health', 'PCOS', 'Pregnancy Care', 'Family Planning'],
  ),
  DoctorModel(
    id: 'd4',
    name: 'Dr. Ramesh Kumar',
    specialization: 'Orthopedic',
    qualification: 'MBBS, MS (Orthopedics)',
    experienceYears: 15,
    rating: 4.6,
    totalReviews: 248,
    consultationFee: 350,
    isAvailableNow: true,
    hospital: 'Bone & Joint Clinic, Patna',
    location: 'Bihar',
    languages: ['Hindi', 'Bhojpuri', 'English'],
    about:
        'Dr. Ramesh specializes in fractures, joint replacements, and occupational bone injuries common among farmers and manual laborers.',
    specialties: ['Fractures', 'Sports Injuries', 'Spine', 'Joint Replacement'],
  ),
  DoctorModel(
    id: 'd5',
    name: 'Dr. Fatima Sheikh',
    specialization: 'Dermatologist',
    qualification: 'MBBS, MD (Dermatology)',
    experienceYears: 6,
    rating: 4.5,
    totalReviews: 196,
    consultationFee: 250,
    isAvailableNow: false,
    hospital: 'Skin Care Clinic, Lucknow',
    location: 'Uttar Pradesh',
    languages: ['Hindi', 'Urdu', 'English'],
    about:
        'Dr. Fatima treats skin conditions prevalent in rural India including fungal infections, scabies, psoriasis, and sun-induced damage.',
    specialties: ['Fungal Infections', 'Psoriasis', 'Acne', 'Allergy Testing'],
  ),
  DoctorModel(
    id: 'd6',
    name: 'Dr. Suresh Nair',
    specialization: 'Cardiologist',
    qualification: 'MBBS, DM (Cardiology)',
    experienceYears: 18,
    rating: 4.9,
    totalReviews: 671,
    consultationFee: 500,
    isAvailableNow: true,
    hospital: 'Heart Care Centre, Kochi',
    location: 'Kerala',
    languages: ['Malayalam', 'Hindi', 'English', 'Tamil'],
    about:
        'Dr. Suresh is a senior cardiologist with 18 years of experience managing heart disease, hypertension, and cardiac rehab in underserved populations.',
    specialties: ['Heart Disease', 'Hypertension', 'ECG Interpretation', 'Cardiac Rehab'],
  ),
  DoctorModel(
    id: 'd7',
    name: 'Dr. Anita Verma',
    specialization: 'Psychiatrist',
    qualification: 'MBBS, MD (Psychiatry)',
    experienceYears: 9,
    rating: 4.8,
    totalReviews: 302,
    consultationFee: 400,
    isAvailableNow: true,
    hospital: 'Mind & Wellness Centre, Bhopal',
    location: 'Madhya Pradesh',
    languages: ['Hindi', 'English'],
    about:
        'Dr. Anita focuses on rural mental health, treating anxiety, depression, farmer distress, and addiction with compassionate tele-psychiatry.',
    specialties: ['Depression', 'Anxiety', 'Addiction', 'Farmer Mental Health'],
  ),
  DoctorModel(
    id: 'd8',
    name: 'Dr. Govind Das',
    specialization: 'Ayurvedic Physician',
    qualification: 'BAMS, MD (Ayurveda)',
    experienceYears: 20,
    rating: 4.7,
    totalReviews: 534,
    consultationFee: 100,
    isAvailableNow: true,
    hospital: 'Ayur Swaasthya Kendra, Varanasi',
    location: 'Uttar Pradesh',
    languages: ['Hindi', 'Sanskrit', 'English'],
    about:
        'Dr. Govind combines traditional Ayurvedic wisdom with modern diagnostics to treat chronic conditions, especially digestive disorders and immunity.',
    specialties: ['Chronic Illness', 'Digestive Health', 'Panchakarma', 'Immunity'],
  ),
];

/// Doctor specialization categories for filter chips
const List<String> kSpecializations = [
  'All',
  'General',
  'Pediatric',
  'Gynae',
  'Orthopedic',
  'Dermatology',
  'Cardiology',
  'Psychiatry',
  'Ayurveda',
];
