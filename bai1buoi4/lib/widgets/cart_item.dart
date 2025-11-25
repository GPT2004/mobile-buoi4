import 'package:flutter/material.dart';
import '../providers/cart_provider.dart';

class CartItemWidget extends StatelessWidget {
  final CartItem cartItem;
  final int index;
  final CartProvider cartProvider;

  const CartItemWidget({
    super.key,
    required this.cartItem,
    required this.index,
    required this.cartProvider,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Image.network(cartItem.product.image, width: 50, height: 50, fit: BoxFit.cover),
      title: Text(cartItem.product.title),
      subtitle: Text('\$${cartItem.product.price.toStringAsFixed(2)}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove),
            onPressed: () => cartProvider.decreaseQuantity(index),
          ),
          Text('${cartItem.quantity}'),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => cartProvider.increaseQuantity(index),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => cartProvider.removeFromCart(cartItem.product),
          ),
        ],
      ),
    );
  }
}