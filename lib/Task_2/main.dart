import 'package:flutter/material.dart';

import 'cart_item.dart'; // import was missing, CartScreen and CartItem weren't found without it

void main() {
    runApp(MaterialApp(
   home: CartScreen(items: [
   CartItem('Pen', 1.5, 2),
   CartItem('Notebook', 12.99, 1),
  ]),
));
}
