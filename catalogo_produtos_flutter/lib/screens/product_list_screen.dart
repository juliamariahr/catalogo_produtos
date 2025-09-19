import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/database_helper.dart';
import '../services/api_service.dart';
import 'product_form_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final ApiService _apiService = ApiService();
  List<Product> _products = [];
  bool _isLoading = false;
  bool _isOnline = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Check if API is available
      _isOnline = await _apiService.isApiAvailable();

      if (_isOnline) {
        // Load from API and sync with local database
        await _syncWithApi();
      } else {
        // Load from local database only
        await _loadFromDatabase();
      }
    } catch (e) {
      _showErrorSnackBar('Erro ao carregar produtos: $e');
      // Fallback to local database
      await _loadFromDatabase();
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _syncWithApi() async {
    try {
      final apiProducts = await _apiService.getProducts();
      await _databaseHelper.replaceAllProducts(apiProducts);
      _products = apiProducts;
    } catch (e) {
      // If API fails, load from local database
      await _loadFromDatabase();
      rethrow;
    }
  }

  Future<void> _loadFromDatabase() async {
    _products = await _databaseHelper.getAllProducts();
  }

  Future<void> _refreshProducts() async {
    await _loadProducts();
  }

  Future<void> _deleteProduct(Product product) async {
    final confirm = await _showDeleteConfirmDialog(product.nome);
    if (!confirm) return;

    try {
      // Delete from local database
      await _databaseHelper.deleteProduct(product.id!);

      // Try to delete from API if online
      if (_isOnline) {
        try {
          await _apiService.deleteProduct(product.id!);
        } catch (e) {
          _showErrorSnackBar(
            'Produto excluído localmente, mas falha na API: $e',
          );
        }
      }

      // Refresh the list
      await _refreshProducts();
      _showSuccessSnackBar('Produto excluído com sucesso!');
    } catch (e) {
      _showErrorSnackBar('Erro ao excluir produto: $e');
    }
  }

  Future<bool> _showDeleteConfirmDialog(String productName) async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Confirmar Exclusão'),
              content: Text(
                'Deseja realmente excluir o produto "$productName"?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancelar'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFB8638C),
                  ),
                  child: const Text('Excluir'),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFB8638C),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFD4949D),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _formatPrice(double price) {
    return 'R\$ ${price.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de Produtos'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: Icon(_isOnline ? Icons.cloud_done : Icons.cloud_off),
            onPressed: _refreshProducts,
            tooltip: _isOnline ? 'Online' : 'Offline',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshProducts,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _products.isEmpty
          ? _buildEmptyState()
          : _buildProductList(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToProductForm(),
        tooltip: 'Adicionar Produto',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 64,
            color: const Color(0xFFE8B4CB),
          ),
          const SizedBox(height: 16),
          Text(
            'Nenhum produto encontrado',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(color: const Color(0xFF8B5E75)),
          ),
          const SizedBox(height: 8),
          Text(
            'Adicione seu primeiro produto!',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: const Color(0xFFA57284)),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _navigateToProductForm(),
            icon: const Icon(Icons.add),
            label: const Text('Adicionar Produto'),
          ),
        ],
      ),
    );
  }

  Widget _buildProductList() {
    return RefreshIndicator(
      onRefresh: _refreshProducts,
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _products.length,
        itemBuilder: (context, index) {
          final product = _products[index];
          return _buildProductCard(product);
        },
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
      child: ListTile(
        title: Text(
          product.nome,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _formatPrice(product.preco),
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            if (product.descricao.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                product.descricao,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFFA57284)),
              ),
            ],
          ],
        ),
        isThreeLine: product.descricao.isNotEmpty,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Color(0xFFD4949D)),
              onPressed: () => _navigateToProductForm(product: product),
              tooltip: 'Editar',
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Color(0xFFB8638C)),
              onPressed: () => _deleteProduct(product),
              tooltip: 'Excluir',
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _navigateToProductForm({Product? product}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ProductFormScreen(product: product, isOnline: _isOnline),
      ),
    );

    // Refresh the list if a product was added/updated
    if (result == true) {
      await _refreshProducts();
    }
  }
}
