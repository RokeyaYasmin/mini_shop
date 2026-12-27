import 'package:flutter/material.dart'; // import was missing, none of the Flutter classes were found

class CartItem {
final String name;
final double price;
int quantity;

CartItem(this.name, this.price, this.quantity);
}
class CartScreen extends StatefulWidget {
final List<CartItem> items;
const CartScreen({super.key, required this.items});
@override
State<CartScreen> createState() => _CartScreenState();
}
class _CartScreenState extends State<CartScreen> {
double get total { // was only calculated once in initState, so the total never changed
double sum = 0;
for (var item in widget.items) {
sum += item.price * item.quantity; // quantity wasn't multiplied, every item was counted as 1
}
return sum;
}
void increase(CartItem item) {
setState(() => item.quantity++); // needs setState, otherwise the screen doesn't update
}
@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: Text('Cart (${widget.items.length})')),
body: ListView.builder(
itemCount: widget.items.length, // had a + 1 here, which gave a RangeError on the last row
itemBuilder: (context, i) {
final item = widget.items[i];
return ListTile(
title: Text(item.name),
subtitle: Text('${item.quantity} x \$${item.price}'),
trailing: IconButton(
icon: const Icon(Icons.add),
onPressed: () => increase(item),
), // removed a stray "2 / 3" from here, it was a syntax error
);
},
),
bottomNavigationBar: Text('Total: \$${total.toStringAsFixed(2)}'), // 2 decimals, the raw double can print a long messy decimal
);
}
}