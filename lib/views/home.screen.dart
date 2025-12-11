import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/product.viewmodel.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Accedemos al ViewModel
    final vm = Provider.of<ProductViewModel>(context);

    return Scaffold(
      appBar: AppBar(title: Text("MVVM CRUD FakeStore")),
      body: Column(
        children: [
          // Botón para cargar API
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              onPressed: vm.isLoading ? null : () => vm.fetchProducts(),
              icon: Icon(Icons.cloud_download),
              label: Text("Cargar Datos de API"),
              style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50)),
            ),
          ),

          // Manejo de Estados (Carga, Error, Lista)
          if (vm.isLoading)
            Expanded(child: Center(child: CircularProgressIndicator()))
          else if (vm.errorMessage.isNotEmpty)
            Expanded(child: Center(child: Text(vm.errorMessage)))
          else
            Expanded(
              child: ListView.builder(
                itemCount: vm.products.length,
                itemBuilder: (context, index) {
                  final product = vm.products[index];
                  return Card(
                    margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    child: ListTile(
                      leading: Image.network(product.image, width: 50, errorBuilder: (_,__,___) => Icon(Icons.image)),
                      title: Text(product.title),
                      subtitle: Text("\$${product.price.toStringAsFixed(2)}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Botón Editar
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _showFormDialog(context, product.id, product.title, product.price),
                          ),
                          // Botón Eliminar
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => vm.deleteProduct(product.id),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
      // Botón flotante para CREAR producto
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () => _showFormDialog(context, null, null, null),
      ),
    );
  }

  // Diálogo reutilizable para Crear y Editar
  void _showFormDialog(BuildContext context, int? id, String? currentTitle, double? currentPrice) {
    final titleController = TextEditingController(text: currentTitle ?? '');
    final priceController = TextEditingController(text: currentPrice?.toString() ?? '');
    final isEditing = id != null;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(isEditing ? 'Editar Producto' : 'Nuevo Producto'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: InputDecoration(labelText: "Título")),
              TextField(controller: priceController, decoration: InputDecoration(labelText: "Precio"), keyboardType: TextInputType.number),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancelar")),
            ElevatedButton(
              onPressed: () {
                final vm = Provider.of<ProductViewModel>(context, listen: false); // listen: false es vital aquí
                final price = double.tryParse(priceController.text) ?? 0.0;

                if (isEditing) {
                  vm.updateProduct(id, titleController.text, price);
                } else {
                  vm.addProduct(titleController.text, price);
                }
                Navigator.pop(ctx);
              },
              child: Text("Guardar"),
            )
          ],
        );
      },
    );
  }
}