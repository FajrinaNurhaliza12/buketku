import 'order_model.dart';

class AdminOrderModel {
  const AdminOrderModel({
    required this.order,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
  });

  final OrderModel order;

  final String customerName;
  final String customerEmail;
  final String customerPhone;

  String get displayCustomerName {
    final String value =
        customerName.trim();

    if (value.isNotEmpty) {
      return value;
    }

    return order.recipientName.trim();
  }

  String get displayCustomerEmail {
    final String value =
        customerEmail.trim();

    if (value.isNotEmpty) {
      return value;
    }

    return '-';
  }

  String get displayCustomerPhone {
    final String value =
        customerPhone.trim();

    if (value.isNotEmpty) {
      return value;
    }

    return order.phone.trim();
  }
}