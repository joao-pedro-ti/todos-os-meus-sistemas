from flask import Flask, jsonify, request
from uuid import uuid4

app = Flask(__name__)

# ==========================================
# 1. ARMAZENAMENTO TEMPORÁRIO
# ==========================================

class BancoMemoria:

    cursos = [
        {
            "id": 1,
            "nome": "Python para Iniciantes",
            "categoria": "Programação",
            "preco": 149.90
        },
        {
            "id": 2,
            "nome": "Desenvolvimento Web",
            "categoria": "Desenvolvimento",
            "preco": 199.90
        },
        {
            "id": 3,
            "nome": "Inteligência Artificial",
            "categoria": "Tecnologia",
            "preco": 249.90
        }
    ]

    carrinho = []
    pedidos = []


# ==========================================
# 2. CONSULTAS RECURSIVAS
# ==========================================

class Consultas:

    @staticmethod
    def buscar_por_id(lista, identificador, indice=0):

        if indice >= len(lista):
            return None

        atual = lista[indice]

        if atual["id"] == identificador:
            return atual

        return Consultas.buscar_por_id(
            lista, identificador, indice + 1
        )

    @staticmethod
    def filtrar_categoria(lista, categoria, indice=0):

        if indice >= len(lista):
            return []

        atual = lista[indice]
        restantes = Consultas.filtrar_categoria(
            lista, categoria, indice + 1
        )

        if atual["categoria"].lower() == categoria.lower():
            return [atual] + restantes

        return restantes


# ==========================================
# 3. SERVIÇO DE CURSOS
# ==========================================

class ServicoCursos:

    @staticmethod
    def listar():
        return BancoMemoria.cursos

    @staticmethod
    def consultar(identificador):
        return Consultas.buscar_por_id(
            BancoMemoria.cursos, identificador
        )

    @staticmethod
    def pesquisar_categoria(categoria):
        return Consultas.filtrar_categoria(
            BancoMemoria.cursos, categoria
        )


# ==========================================
# 4. SERVIÇO DE CARRINHO
# ==========================================

class ServicoCarrinho:

    @staticmethod
    def adicionar(identificador):

        curso = ServicoCursos.consultar(identificador)

        if curso is None:
            raise ValueError("Curso não encontrado.")

        existente = Consultas.buscar_por_id(
            BancoMemoria.carrinho, identificador
        )

        if existente:
            existente["quantidade"] += 1
        else:
            BancoMemoria.carrinho.append({
                "id": curso["id"],
                "nome": curso["nome"],
                "preco": curso["preco"],
                "quantidade": 1
            })

        return BancoMemoria.carrinho

    @staticmethod
    def remover(identificador):

        def remover_recursivo(lista, indice=0):

            if indice >= len(lista):
                return []

            atual = lista[indice]

            restantes = remover_recursivo(
                lista, indice + 1
            )

            if atual["id"] != identificador:
                return [atual] + restantes

            return restantes

        novo_carrinho = remover_recursivo(
            BancoMemoria.carrinho
        )

        if len(novo_carrinho) == len(BancoMemoria.carrinho):
            raise ValueError("Curso não encontrado no carrinho.")

        BancoMemoria.carrinho = novo_carrinho

        return novo_carrinho

    @staticmethod
    def calcular_total(lista=None, indice=0):

        if lista is None:
            lista = BancoMemoria.carrinho

        if indice >= len(lista):
            return 0.0

        atual = lista[indice]

        valor_atual = atual["preco"] * atual["quantidade"]

        return valor_atual + ServicoCarrinho.calcular_total(
            lista, indice + 1
        )


# ==========================================
# 5. SERVIÇO DE PEDIDOS
# ==========================================

class ServicoPedidos:

    @staticmethod
    def finalizar():

        if not BancoMemoria.carrinho:
            raise ValueError("Carrinho vazio.")

        pedido = {
            "id": str(uuid4()),
            "cursos": [
                item.copy() for item in BancoMemoria.carrinho
            ],
            "total": ServicoCarrinho.calcular_total(),
            "status": "Aguardando pagamento"
        }

        BancoMemoria.pedidos.append(pedido)
        BancoMemoria.carrinho = []

        return pedido

    @staticmethod
    def listar():
        return BancoMemoria.pedidos


# ==========================================
# 6. TRATAMENTO DE REQUISIÇÕES
# ==========================================

def tratar_erro(funcao):

    def executar(*args, **kwargs):

        try:
            return funcao(*args, **kwargs)

        except ValueError as erro:
            return jsonify({"erro": str(erro)}), 400

    executar.__name__ = funcao.__name__
    return executar


# ==========================================
# 7. ROTAS DA API
# ==========================================

@app.get("/")
def inicio():
    return jsonify({
        "mensagem": "API funcionando corretamente!",
        "status": 200
    })

@app.get("/cursos")
def listar_cursos():
    return jsonify(ServicoCursos.listar())


@app.get("/cursos/<int:identificador>")
@tratar_erro
def consultar_curso(identificador):

    curso = ServicoCursos.consultar(identificador)

    if curso is None:
        raise ValueError("Curso não encontrado.")

    return jsonify(curso)


@app.get("/cursos/categoria/<string:categoria>")
def pesquisar_cursos(categoria):

    return jsonify(
        ServicoCursos.pesquisar_categoria(categoria)
    )


@app.post("/carrinho")
@tratar_erro
def adicionar_curso():

    dados = request.get_json(silent=True) or {}

    identificador = dados.get("curso_id")

    if type(identificador) is not int:
        raise ValueError("Informe um ID de curso inteiro.")

    return jsonify(
        ServicoCarrinho.adicionar(identificador)
    ), 201


@app.get("/carrinho")
def consultar_carrinho():

    return jsonify({
        "itens": BancoMemoria.carrinho,
        "total": ServicoCarrinho.calcular_total()
    })


@app.delete("/carrinho/<int:identificador>")
@tratar_erro
def remover_curso(identificador):

    return jsonify(
        ServicoCarrinho.remover(identificador)
    )


@app.post("/pedidos")
@tratar_erro
def finalizar_pedido():

    return jsonify(ServicoPedidos.finalizar()), 201


@app.get("/pedidos")
def listar_pedidos():

    return jsonify(ServicoPedidos.listar())


# ==========================================
# 8. INICIALIZAÇÃO
# ==========================================

if __name__ == "__main__":
    app.run(debug=True)