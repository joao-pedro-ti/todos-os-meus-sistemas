from flask import Flask, jsonify, request
from uuid import uuid4

app = Flask(__name__)

# ==========================================
# 1. ARMAZENAMENTO TEMPORÁRIO
# ==========================================

class BancoMemoria:

    produtos = [
        {
            "id": "P001",
            "nome": "Notebook",
            "categoria": "Eletrônicos",
            "preco": 3500.00,
            "estoque": 10
        },
        {
            "id": "P002",
            "nome": "Smartphone",
            "categoria": "Eletrônicos",
            "preco": 2200.00,
            "estoque": 15
        },
        {
            "id": "P003",
            "nome": "Cadeira",
            "categoria": "Móveis",
            "preco": 650.00,
            "estoque": 8
        }
    ]

    carrinho = []
    pedidos = []


# ==========================================
# 2. CONSULTAS RECURSIVAS
# ==========================================

class Consultas:

    @staticmethod
    def buscar(lista, identificador, indice=0):

        if indice >= len(lista):
            return None

        atual = lista[indice]

        if atual["id"] == identificador:
            return atual

        return Consultas.buscar(
            lista, identificador, indice + 1
        )

    @staticmethod
    def filtrar(lista, categoria, indice=0):

        if indice >= len(lista):
            return []

        atual = lista[indice]

        resultado = Consultas.filtrar(
            lista, categoria, indice + 1
        )

        if atual["categoria"].lower() == categoria.lower():
            return [atual] + resultado

        return resultado


# ==========================================
# 3. VALIDAÇÃO
# ==========================================

class Validacao:

    @staticmethod
    def exigir(condicao, mensagem):

        if not condicao:
            raise ValueError(mensagem)

    @staticmethod
    def validar_produto(dados):

        nome = dados.get("nome")
        categoria = dados.get("categoria")
        preco = dados.get("preco")
        estoque = dados.get("estoque")

        Validacao.exigir(
            isinstance(nome, str) and bool(nome.strip()),
            "Nome inválido."
        )

        Validacao.exigir(
            isinstance(categoria, str) and bool(categoria.strip()),
            "Categoria inválida."
        )

        Validacao.exigir(
            type(preco) in (int, float)
            and 0 < preco < float("inf"),
            "Preço inválido."
        )

        Validacao.exigir(
            type(estoque) is int and estoque >= 0,
            "Estoque inválido."
        )


# ==========================================
# 4. SERVIÇO DE PRODUTOS
# ==========================================

class ServicoProdutos:

    @staticmethod
    def listar():
        return BancoMemoria.produtos

    @staticmethod
    def consultar(identificador):

        return Consultas.buscar(
            BancoMemoria.produtos, identificador
        )

    @staticmethod
    def pesquisar_categoria(categoria):

        return Consultas.filtrar(
            BancoMemoria.produtos, categoria
        )

    @staticmethod
    def cadastrar(dados):

        Validacao.validar_produto(dados)

        produto = {
            "id": str(uuid4()),
            "nome": dados["nome"].strip(),
            "categoria": dados["categoria"].strip(),
            "preco": float(dados["preco"]),
            "estoque": dados["estoque"]
        }

        BancoMemoria.produtos.append(produto)

        return produto


# ==========================================
# 5. SERVIÇO DE ESTOQUE
# ==========================================

class ServicoEstoque:

    @staticmethod
    def verificar(lista, indice=0):

        if indice >= len(lista):
            return True

        item = lista[indice]

        produto = ServicoProdutos.consultar(item["id"])

        if produto is None or produto["estoque"] < item["quantidade"]:
            return False

        return ServicoEstoque.verificar(
            lista, indice + 1
        )

    @staticmethod
    def baixar(lista, indice=0):

        if indice >= len(lista):
            return True

        item = lista[indice]

        produto = ServicoProdutos.consultar(item["id"])

        produto["estoque"] -= item["quantidade"]

        return ServicoEstoque.baixar(
            lista, indice + 1
        )


# ==========================================
# 6. SERVIÇO DE CARRINHO
# ==========================================

class ServicoCarrinho:

    @staticmethod
    def adicionar(identificador, quantidade):

        Validacao.exigir(
            type(quantidade) is int and quantidade > 0,
            "Quantidade inválida."
        )

        produto = ServicoProdutos.consultar(identificador)

        Validacao.exigir(
            produto is not None,
            "Produto não encontrado."
        )

        item = Consultas.buscar(
            BancoMemoria.carrinho, identificador
        )

        quantidade_atual = (
            item["quantidade"] if item else 0
        )

        Validacao.exigir(
            quantidade_atual + quantidade <= produto["estoque"],
            "Estoque insuficiente."
        )

        if item:
            item["quantidade"] += quantidade
        else:
            BancoMemoria.carrinho.append({
                "id": produto["id"],
                "nome": produto["nome"],
                "preco": produto["preco"],
                "quantidade": quantidade
            })

        return BancoMemoria.carrinho

    @staticmethod
    def calcular_total(lista=None, indice=0):

        if lista is None:
            lista = BancoMemoria.carrinho

        if indice >= len(lista):
            return 0.0

        item = lista[indice]

        valor = item["preco"] * item["quantidade"]

        return valor + ServicoCarrinho.calcular_total(
            lista, indice + 1
        )

    @staticmethod
    def remover(identificador):

        def filtrar(lista, indice=0):

            if indice >= len(lista):
                return []

            atual = lista[indice]

            restantes = filtrar(lista, indice + 1)

            if atual["id"] != identificador:
                return [atual] + restantes

            return restantes

        novo = filtrar(BancoMemoria.carrinho)

        if len(novo) == len(BancoMemoria.carrinho):
            raise ValueError("Produto não encontrado no carrinho.")

        BancoMemoria.carrinho = novo

        return novo


# ==========================================
# 7. SERVIÇO DE DESCONTOS
# ==========================================

class ServicoDescontos:

    @staticmethod
    def aplicar(total, percentual):

        Validacao.exigir(
            type(percentual) in (int, float)
            and 0 <= percentual <= 100,
            "Desconto deve estar entre 0% e 100%."
        )

        desconto = total * percentual / 100

        return {
            "valor_original": round(total, 2),
            "desconto": round(desconto, 2),
            "valor_final": round(total - desconto, 2)
        }


# ==========================================
# 8. SERVIÇO DE PEDIDOS
# ==========================================

class ServicoPedidos:

    @staticmethod
    def finalizar(percentual_desconto=0):

        carrinho = BancoMemoria.carrinho

        Validacao.exigir(
            bool(carrinho),
            "Carrinho vazio."
        )

        Validacao.exigir(
            ServicoEstoque.verificar(carrinho),
            "Estoque insuficiente para concluir o pedido."
        )

        total = ServicoCarrinho.calcular_total()

        valores = ServicoDescontos.aplicar(
            total, percentual_desconto
        )

        pedido = {
            "id": str(uuid4()),
            "produtos": [
                item.copy() for item in carrinho
            ],
            "valores": valores,
            "status": "Pedido confirmado"
        }

        # Baixa do estoque após validar todos os produtos.
        ServicoEstoque.baixar(carrinho)

        BancoMemoria.pedidos.append(pedido)
        BancoMemoria.carrinho = []

        return pedido

    @staticmethod
    def listar():
        return BancoMemoria.pedidos


# ==========================================
# 9. TRATAMENTO DE ERROS
# ==========================================

def tratar_erro(funcao):

    def executar(*args, **kwargs):

        try:
            return funcao(*args, **kwargs)

        except (ValueError, TypeError) as erro:
            return jsonify({"erro": str(erro)}), 400

    executar.__name__ = funcao.__name__

    return executar


# ==========================================
# 10. ROTAS DA API
# ==========================================


@app.get("/")
def inicio():
    return jsonify({
        "mensagem": "API funcionando corretamente!",
        "status": 200
    })

@app.get("/produtos")
def listar_produtos():
    return jsonify(ServicoProdutos.listar())


@app.get("/produtos/<string:identificador>")
@tratar_erro
def consultar_produto(identificador):

    produto = ServicoProdutos.consultar(identificador)

    if produto is None:
        raise ValueError("Produto não encontrado.")

    return jsonify(produto)


@app.get("/produtos/categoria/<string:categoria>")
def pesquisar_produtos(categoria):

    return jsonify(
        ServicoProdutos.pesquisar_categoria(categoria)
    )


@app.post("/produtos")
@tratar_erro
def cadastrar_produto():

    dados = request.get_json(silent=True) or {}

    return jsonify(
        ServicoProdutos.cadastrar(dados)
    ), 201


@app.post("/carrinho")
@tratar_erro
def adicionar_produto():

    dados = request.get_json(silent=True) or {}

    return jsonify(
        ServicoCarrinho.adicionar(
            dados.get("produto_id"),
            dados.get("quantidade")
        )
    ), 201


@app.get("/carrinho")
def consultar_carrinho():

    return jsonify({
        "produtos": BancoMemoria.carrinho,
        "total": ServicoCarrinho.calcular_total()
    })


@app.delete("/carrinho/<string:identificador>")
@tratar_erro
def remover_produto(identificador):

    return jsonify(
        ServicoCarrinho.remover(identificador)
    )


@app.post("/pedidos")
@tratar_erro
def finalizar_compra():

    dados = request.get_json(silent=True) or {}

    return jsonify(
        ServicoPedidos.finalizar(
            dados.get("desconto", 0)
        )
    ), 201


@app.get("/pedidos")
def listar_pedidos():

    return jsonify(ServicoPedidos.listar())


# ==========================================
# 11. INICIALIZAÇÃO
# ==========================================

if __name__ == "__main__":
    app.run(debug=True)