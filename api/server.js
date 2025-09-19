const express = require('express');
const sqlite3 = require('sqlite3').verbose();
const cors = require('cors');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// SQLite database setup
const dbPath = path.join(__dirname, 'produtos.db');
const db = new sqlite3.Database(dbPath, (err) => {
  if (err) {
    console.error('Erro ao conectar com o banco de dados:', err.message);
  } else {
    console.log('Conectado ao banco de dados SQLite.');
  }
});

// Create products table if it doesn't exist
db.serialize(() => {
  db.run(`CREATE TABLE IF NOT EXISTS produtos (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nome TEXT NOT NULL,
    preco REAL NOT NULL,
    descricao TEXT NOT NULL
  )`);

  // Insert some sample data if table is empty
  db.get("SELECT COUNT(*) as count FROM produtos", (err, row) => {
    if (err) {
      console.error('Erro ao verificar dados:', err.message);
    } else if (row.count === 0) {
      console.log('Inserindo dados de exemplo...');
      const sampleProducts = [
        { nome: 'Smartphone Samsung Galaxy', preco: 1299.99, descricao: 'Smartphone com tela de 6.1" e câmera tripla' },
        { nome: 'Notebook Dell Inspiron', preco: 2499.00, descricao: 'Notebook para trabalho e estudos com SSD 256GB' },
        { nome: 'Fone de Ouvido Bluetooth', preco: 199.90, descricao: 'Fone wireless com cancelamento de ruído' },
        { nome: 'Mouse Gamer RGB', preco: 89.99, descricao: 'Mouse para jogos com iluminação RGB e alta precisão' },
        { nome: 'Teclado Mecânico', preco: 299.90, descricao: 'Teclado mecânico para programadores com switches blue' }
      ];

      const stmt = db.prepare("INSERT INTO produtos (nome, preco, descricao) VALUES (?, ?, ?)");
      sampleProducts.forEach(product => {
        stmt.run(product.nome, product.preco, product.descricao);
      });
      stmt.finalize();
      console.log('Dados de exemplo inseridos com sucesso!');
    }
  });
});

// Routes

// GET /produtos - Get all products
app.get('/produtos', (req, res) => {
  db.all("SELECT * FROM produtos ORDER BY id DESC", (err, rows) => {
    if (err) {
      console.error('Erro ao buscar produtos:', err.message);
      res.status(500).json({ error: 'Erro interno do servidor' });
    } else {
      res.json(rows);
    }
  });
});

// GET /produtos/:id - Get a specific product
app.get('/produtos/:id', (req, res) => {
  const { id } = req.params;
  
  db.get("SELECT * FROM produtos WHERE id = ?", [id], (err, row) => {
    if (err) {
      console.error('Erro ao buscar produto:', err.message);
      res.status(500).json({ error: 'Erro interno do servidor' });
    } else if (row) {
      res.json(row);
    } else {
      res.status(404).json({ error: 'Produto não encontrado' });
    }
  });
});

// POST /produtos - Create a new product
app.post('/produtos', (req, res) => {
  const { nome, preco, descricao } = req.body;
  
  // Validation
  if (!nome || !preco || typeof preco !== 'number') {
    return res.status(400).json({ 
      error: 'Nome e preço são obrigatórios. Preço deve ser um número.' 
    });
  }

  if (preco <= 0) {
    return res.status(400).json({ 
      error: 'Preço deve ser maior que zero.' 
    });
  }

  const stmt = db.prepare("INSERT INTO produtos (nome, preco, descricao) VALUES (?, ?, ?)");
  stmt.run(nome, preco, descricao || '', function(err) {
    if (err) {
      console.error('Erro ao criar produto:', err.message);
      res.status(500).json({ error: 'Erro interno do servidor' });
    } else {
      // Return the created product
      db.get("SELECT * FROM produtos WHERE id = ?", [this.lastID], (err, row) => {
        if (err) {
          console.error('Erro ao buscar produto criado:', err.message);
          res.status(500).json({ error: 'Erro interno do servidor' });
        } else {
          res.status(201).json(row);
        }
      });
    }
  });
  stmt.finalize();
});

// PUT /produtos/:id - Update a product
app.put('/produtos/:id', (req, res) => {
  const { id } = req.params;
  const { nome, preco, descricao } = req.body;
  
  // Validation
  if (!nome || !preco || typeof preco !== 'number') {
    return res.status(400).json({ 
      error: 'Nome e preço são obrigatórios. Preço deve ser um número.' 
    });
  }

  if (preco <= 0) {
    return res.status(400).json({ 
      error: 'Preço deve ser maior que zero.' 
    });
  }

  const stmt = db.prepare("UPDATE produtos SET nome = ?, preco = ?, descricao = ? WHERE id = ?");
  stmt.run(nome, preco, descricao || '', id, function(err) {
    if (err) {
      console.error('Erro ao atualizar produto:', err.message);
      res.status(500).json({ error: 'Erro interno do servidor' });
    } else if (this.changes === 0) {
      res.status(404).json({ error: 'Produto não encontrado' });
    } else {
      // Return the updated product
      db.get("SELECT * FROM produtos WHERE id = ?", [id], (err, row) => {
        if (err) {
          console.error('Erro ao buscar produto atualizado:', err.message);
          res.status(500).json({ error: 'Erro interno do servidor' });
        } else {
          res.json(row);
        }
      });
    }
  });
  stmt.finalize();
});

// DELETE /produtos/:id - Delete a product
app.delete('/produtos/:id', (req, res) => {
  const { id } = req.params;
  
  const stmt = db.prepare("DELETE FROM produtos WHERE id = ?");
  stmt.run(id, function(err) {
    if (err) {
      console.error('Erro ao excluir produto:', err.message);
      res.status(500).json({ error: 'Erro interno do servidor' });
    } else if (this.changes === 0) {
      res.status(404).json({ error: 'Produto não encontrado' });
    } else {
      res.json({ message: 'Produto excluído com sucesso' });
    }
  });
  stmt.finalize();
});

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ status: 'OK', timestamp: new Date().toISOString() });
});

// 404 handler
app.use('*', (req, res) => {
  res.status(404).json({ error: 'Endpoint não encontrado' });
});

// Error handler
app.use((err, req, res, next) => {
  console.error('Erro não tratado:', err.stack);
  res.status(500).json({ error: 'Erro interno do servidor' });
});

// Start server
app.listen(PORT, () => {
  console.log(`Servidor rodando na porta ${PORT}`);
  console.log(`API disponível em: http://localhost:${PORT}`);
  console.log(`Endpoints disponíveis:`);
  console.log(`  GET    /produtos     - Listar todos os produtos`);
  console.log(`  GET    /produtos/:id - Buscar produto por ID`);
  console.log(`  POST   /produtos     - Criar novo produto`);
  console.log(`  PUT    /produtos/:id - Atualizar produto`);
  console.log(`  DELETE /produtos/:id - Excluir produto`);
  console.log(`  GET    /health       - Status da API`);
});

// Graceful shutdown
process.on('SIGINT', () => {
  console.log('\nEncerrando servidor...');
  db.close((err) => {
    if (err) {
      console.error('Erro ao fechar banco de dados:', err.message);
    } else {
      console.log('Conexão com banco de dados fechada.');
    }
    process.exit(0);
  });
});