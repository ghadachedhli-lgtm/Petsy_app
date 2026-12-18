/// Centralized English strings (localization-ready) for Petsy.
class AppStrings {
  static const appName = 'Petsy';
  static const currency = 'TND';
  static const osmAttribution = '© OpenStreetMap contributors';

  // Bottom Navigation (4 root tabs)
  static const navHome = 'Home';
  static const navServices = 'Explore';
  static const navBookings = 'Bookings';
  static const navProfile = 'Profile';

  // Home Tab
  static const homeServicesTitle = 'Services';
  static const homeSearchHint = 'Search vets, groomers, sitters';
  static const nearYouTitle = 'Near you';
  static const seeMap = 'See map';
  static const shortcutFindVet = 'Find a vet';
  static const shortcutFindVetSub = 'Clinics & 24/7 emergency care';
  static const shortcutGrooming = 'Grooming';
  static const shortcutGroomingSub = 'Bath & care';
  static const shortcutPetSitting = 'Pet sitting';
  static const shortcutPetSittingSub = 'Trusted sitters';
  static const upcomingBookingTitle = 'Upcoming';
  static const noUpcomingBooking = 'No upcoming bookings yet';
  static const exploreServices = 'Explore services';

  // Services Unified Map
  static const selectServicePlaceholder = 'Select a service';
  static const chooseServiceFirst = 'Choose a service first';
  static const chooseServiceEmptyTitle =
      'Choose a service to see the nearest places';
  static const searchVetsHint = 'Search vets near La Marsa';
  static const searchGroomingHint = 'Search grooming places';
  static const searchSittersHint = 'Search pet sitters';
  static const widenSearchHint =
      'Try clearing filters or widening your search.';
  static const viewDetails = 'View details';

  // Filters
  static const filterNearest = 'Nearest';
  static const filterOpenNow = 'Open now';
  static const filter247 = '24/7';
  static const filterAtHome = 'At home';
  static const filterTopRated = 'Top rated';
  static const filterAtMyHome = 'At my home';
  static const filterAtSitterHome = "At sitter's home";

  // Tags
  static const openNowTag = 'Open';
  static const closedTag = 'Closed';
  static const open247Tag = '24/7';
  static const atHomeTag = 'At home';
  static const salonTag = 'Salon';
  static const verifiedTag = 'Verified';

  // Detail actions
  static const bookAppointment = 'Book appointment';
  static const getDirections = 'Get directions';
  static const servicesTitle = 'Services';
  static const bookSitting = 'Book sitting';
  static const perDay = '/day';
  static const reviewsTitle = 'Reviews';

  // Pet details form
  static const petDetailsTitle = 'Pet details';
  static const newPetChip = 'New pet';
  static const petNameLabel = 'Pet name';
  static const petTypeLabel = 'Pet type';
  static const petOtherSpeciesLabel = 'Species (e.g. Rabbit, Bird)';
  static const petAgeLabel = 'Age (optional, e.g. 2 years)';
  static const petNotesLabel = 'Notes (optional)';
  static const petNotesHint = 'Allergies, behavior, medication...';
  static const savePetForNextTime = 'Save for next time';

  // Profile
  static const profileTitle = 'Profile';
  static const myPetsTitle = 'My pets';
  static const addPet = 'Add pet';
  static const noSavedPets = 'No saved pets yet';
  static const aboutPetsy = 'About Petsy';
  static const aboutPetsyBody =
      'Petsy helps pet owners in Tunisia find nearby vets, grooming salons, and trusted pet sitters with cash-on-service booking.';
  static const logOut = 'Log out';

  // Booking
  static const bookGroomingTitle = 'Book grooming';
  static const bookVetTitle = 'Book appointment';
  static const bookSittingTitle = 'Book pet sitting';
  static const selectDate = 'Date';
  static const selectDates = 'Select dates';
  static const selectTime = 'Time';
  static const sittingLocationTitle = 'Sitting location';
  static const atHomeService = 'At-home service';
  static const atHomeSubtitle = 'The groomer comes to you';
  static const homeVisitFeeLabel = 'Home-visit fee';
  static const notesLabel = 'Booking notes (optional)';
  static const notesHint = 'Feeding schedule, medication, habits...';
  static const priceSummary = 'Price summary';
  static const serviceLabel = 'Service';
  static const atHomeFeeLabel = 'At-home fee';
  static const totalLabel = 'Total';
  static const cashPaymentNote = 'Payment is made in cash after the service.';
  static const continueButton = 'Continue';
  static const bookingConfirmedTitle = 'Booking confirmed!';
  static const bookingConfirmedSubtitle =
      'Your appointment with $appName is scheduled.';
  static const payCashBadge = 'Pay in cash after the service';
  static const paidInCashBadge = 'Paid in cash';
  static const viewMyBookings = 'View my bookings';
  static const backHome = 'Back home';

  // My Bookings & Detail
  static const myBookingsTitle = 'My Bookings';
  static const tabUpcoming = 'Upcoming';
  static const tabPast = 'Past';
  static const tabCancelled = 'Cancelled';
  static const noUpcomingBookings = 'No upcoming bookings';
  static const noPastBookings = 'No past bookings yet';
  static const noCancelledBookings = 'No cancelled bookings';
  static const statusPending = 'Pending';
  static const statusConfirmed = 'Confirmed';
  static const statusCompleted = 'Completed';
  static const statusCancelled = 'Cancelled';
  static const bookingDetailTitle = 'Booking Detail';
  static const cancelBooking = 'Cancel booking';
  static const leaveFeedback = 'Leave feedback';
  static const contactProvider = 'Contact provider';

  // Feedback
  static const feedbackTitle = 'Feedback';
  static const submitFeedback = 'Submit feedback';
  static const feedbackSavedSnack = 'Thank you for your feedback!';

  // Errors / fallbacks
  static const defaultLocationFallback =
      'Location permission denied — showing results near La Marsa, Tunis.';
  static const mapTileError =
      'Unable to load map tiles. Check your internet connection.';
}
