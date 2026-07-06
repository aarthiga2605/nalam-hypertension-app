const List<String> quotes = [
  "Every day may not be good, but there's something good in every day.",

  "You are strong, capable, and a lot more resilient than you know.",

  "Don't stress over things you can't control.",

  "Always find time for the things that make you feel happy to be alive.",

  "Believe in yourself the way you believe in the people that you love.",
];

String getGreeting() {
  final hour = DateTime.now().hour;

  if (hour < 12) {
    return "Good Morning, Sivambiga 🌞";
  } else if (hour < 17) {
    return "Good Afternoon, Sivambiga ☀️";
  } else {
    return "Good Evening, Sivambiga 🌙";
  }
}

String getDailyQuote() {
  final day = DateTime.now().day;

  return quotes[day % quotes.length];
}