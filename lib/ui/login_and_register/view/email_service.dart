class EmailService {
  static Future<void> sendEmail({
    String recipientEmail,
    String subject,
    String message,
  }) async {
    // Replace this with your email-sending logic
    print("Sending email to $recipientEmail");
    print("Subject: $subject");
    print("Message: $message");

    // Simulate email sending (you can use SMTP or other services)
    await Future.delayed(Duration(seconds: 1));
    print("Email sent successfully to $recipientEmail");
  }
}
