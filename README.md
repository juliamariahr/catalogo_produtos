# Catálogo de Produtos - Flutter + Node.js

Este é um aplicativo completo de catálogo de produtos desenvolvido em Flutter com uma API Node.js, incluindo funcionalidade offline com SQLite.

## 📱 Aplicativo Flutter

### Funcionalidades
- ✅ Lista de produtos com visualização offline
- ✅ Adicionar novos produtos
- ✅ Editar produtos existentes
- ✅ Excluir produtos
- ✅ Sincronização automática com API quando online
- ✅ Banco de dados SQLite local para funcionalidade offline
- ✅ Interface responsiva e intuitiva

### Tecnologias Utilizadas
- **Flutter/Dart** - Framework principal
- **sqflite** - Banco de dados SQLite local
- **http** - Cliente HTTP para API
- **path_provider** - Acesso a diretórios do sistema

## 🚀 API Node.js

### Funcionalidades
- ✅ CRUD completo de produtos
- ✅ Banco de dados SQLite no servidor
- ✅ CORS habilitado para Flutter
- ✅ Validação de dados
- ✅ Tratamento de erros
- ✅ Dados de exemplo incluídos

### Tecnologias Utilizadas
- **Node.js** - Runtime JavaScript
- **Express** - Framework web
- **SQLite3** - Banco de dados
- **CORS** - Middleware para CORS

## 📋 Pré-requisitos

### Para o Flutter:
- Flutter SDK (versão 3.9.2 ou superior)
- Android Studio ou VS Code
- Emulador Android ou dispositivo físico

### Para a API Node.js:
- Node.js (versão 16 ou superior)
- npm ou yarn

## 🛠️ Instalação e Execução

### 1. API Node.js

```bash
# Navegar para o diretório da API
cd api

# Instalar dependências
npm install

# Iniciar o servidor (modo desenvolvimento)
npm run dev

# Ou iniciar o servidor (modo produção)
npm start
```

A API estará disponível em: `http://localhost:3000`

#### Endpoints disponíveis:
- `GET /produtos` - Listar todos os produtos
- `GET /produtos/:id` - Buscar produto por ID
- `POST /produtos` - Criar novo produto
- `PUT /produtos/:id` - Atualizar produto
- `DELETE /produtos/:id` - Excluir produto
- `GET /health` - Status da API

### 2. Aplicativo Flutter

```bash
# Navegar para o diretório do Flutter
cd catalogo_produtos_flutter

# Instalar dependências
flutter pub get

# Executar no emulador/dispositivo
flutter run
```

## 📱 Como usar o aplicativo

### Funcionalidade Online:
1. Certifique-se de que a API Node.js está rodando
2. O aplicativo tentará sincronizar automaticamente com a API
3. O ícone de nuvem na AppBar indicará o status da conexão
4. Todas as operações serão sincronizadas com o servidor

### Funcionalidade Offline:
1. Se a API não estiver disponível, o aplicativo funcionará offline
2. Os dados serão salvos apenas localmente no SQLite
3. Quando a conexão for restabelecida, você poderá sincronizar manualmente

### Operações disponíveis:
- **Visualizar produtos**: Lista todos os produtos cadastrados
- **Adicionar produto**: Toque no botão "+" para adicionar um novo produto
- **Editar produto**: Toque no ícone de edição ao lado do produto
- **Excluir produto**: Toque no ícone de lixeira (com confirmação)
- **Atualizar lista**: Puxe a lista para baixo ou toque no ícone de refresh

## 🔧 Configuração de Rede

### Para Emulador Android:
- Use `http://10.0.2.2:3000`

### Para Dispositivo Físico:
1. Descubra o IP da sua máquina na rede local
2. Altere a URL no arquivo `lib/services/api_service.dart`:
   ```dart
   static const String baseUrl = 'http://SEU_IP_AQUI:3000';
   ```

### Para iOS Simulator:
- Use `http://localhost:3000`

## 📊 Estrutura do Banco de Dados

### Tabela: produtos
```sql
CREATE TABLE produtos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nome TEXT NOT NULL,
  preco REAL NOT NULL,
  descricao TEXT NOT NULL
);
```

## 🧪 Testando a API

Você pode testar a API usando curl ou Postman:

```bash
# Listar produtos
curl http://localhost:3000/produtos

# Criar produto
curl -X POST http://localhost:3000/produtos \
  -H "Content-Type: application/json" \
  -d '{"nome": "Produto Teste", "preco": 99.99, "descricao": "Descrição do produto"}'

# Atualizar produto
curl -X PUT http://localhost:3000/produtos/1 \
  -H "Content-Type: application/json" \
  -d '{"nome": "Produto Atualizado", "preco": 149.99, "descricao": "Nova descrição"}'

# Excluir produto
curl -X DELETE http://localhost:3000/produtos/1
```

## 🐛 Troubleshooting

### Problemas de Conexão:
1. Verifique se a API está rodando na porta 3000
2. Confirme o endereço IP correto para seu dispositivo
3. Verifique se o firewall não está bloqueando a conexão

### Problemas no Flutter:
1. Execute `flutter clean && flutter pub get`
2. Reinicie o aplicativo
3. Verifique as permissões de rede no Android

### Problemas na API:
1. Verifique se todas as dependências foram instaladas
2. Confirme se a porta 3000 está disponível
3. Verifique os logs do servidor para erros específicos