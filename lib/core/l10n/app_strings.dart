/// Centralized English strings (localization-ready) for Petsy.
class AppStrings {
  static const appName = 'Petsy';
  static const currency = 'TND';
  static const osmAttribution = '© OpenStreetMap contributors';

  // Navigation
  static const navVets = 'Find Vet';
  static const navGrooming = 'Grooming';
  static const navBookings = 'Bookings';

  // Find Vet
  static const searchVetsHint = 'Search vets near La Marsa';
  static const vetsNearYou = 'Vets near you';
  static const noVetsFound = 'No vets found';
  static const filterNearest = 'Nearest';
  static const filterOpenNow = 'Open now';
  static const filter247 = '24/7';
  static const openNowTag = 'Open';
  static const closedTag = 'Closed';
  static const open247Tag = '24/7';
  static const bookAppointment = 'Book appointment';
  static const getDirections = 'Get directions';

  // Find Grooming
  static const searchGroomingHint = 'Search grooming places';
  static const groomingNearYou = 'Grooming near you';
  static const noGroomingFound = 'No grooming places found';
  static const filterAtHome = 'At home';
  static const atHomeTag = 'At home';
  static const salonTag = 'Salon';
  static const servicesTitle = 'Services';

  // Booking
  static const bookGroomingTitle = 'Book grooming';
  static const bookVetTitle = 'Book appointment';
  static const selectDate = 'Select date';
  static const selectTime = 'Select time';
  static const atHomeService = 'At-home service';
  static const atHomeSubtitle = 'The groomer comes to you';
  static const selectPet = 'Pet';
  static const priceSummary = 'Price summary';
  static const serviceLabel = 'Service';
  static const atHomeFeeLabel = 'At-home fee';
  static const totalLabel = 'Total';
  static const cashPaymentNote = 'Payment is made in cash after the service.';
  static const continueButton = 'Continue';
  static const bookingConfirmedTitle = 'Booking confirmed!';
  static const bookingConfirmedSubtitle = 'Your appointment with Petsy is scheduled.';
  static const payCashBadge = 'Pay in cash after the service';
  static const viewMyBookings = 'View my bookings';
  static const backHome = 'Back home';

  // My Bookings
  static const myBookingsTitle = 'My bookings';
  static const noBookingsYet = 'No bookings yet';
  static const statusUpcoming = 'Upcoming';
  static const statusCancelled = 'Cancelled';
  static const cancelBooking = 'Cancel';

  // Errors / fallbacks
  static const defaultLocationFallback =
      'Location permission denied — showing results near La Marsa, Tunis.';
  static const mapTileError = 'Unable to load map tiles. Check your internet connection.';
}
