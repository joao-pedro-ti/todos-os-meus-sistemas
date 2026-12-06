from flask import Flask, jsonify, request

app = Flask(__name__)

class PortalConhecimento:
    def __init__(self):
        self.artigos = [
            {
                "id": 1,
                "titulo": "Inteligência Artificial",
                "categoria": "Tecnologia",
                "conteudo": "A inteligência artificial é uma área da computação dedicada à criação de sistemas capazes de executar tarefas que normalmente exigem inteligência humana.",
                "autor": "Administrador",
                "comentarios": []
            },
            {
                "id": 2,
                "titulo": "Sistema Solar",
                "categoria": "Ciência",
                "conteudo": "O Sistema Solar é formado pelo Sol e pelos corpos celestes que orbitam ao seu redor.",
                "autor": "Administrador",
                "comentarios": []
            },
            {
                "id": 3,
                "titulo": "História do Brasil",
                "categoria": "História",
                "conteudo": "A história do Brasil compreende os acontecimentos que marcaram a formação do país.",
                "autor": "Administrador",
                "comentarios": []
            }
        ]

    # Procura um artigo usando recursividade.
    def procurar_artigo(self, identificador, indice=0):
        if indice >= len(self.artigos):
            return None

        artigo = self.artigos[indice]

        if artigo["id"] == identificador:
            return artigo

        return self.procurar_artigo(identificador, indice + 1)

    # Percorre todos os artigos recursivamente.
    def listar_artigos(self, indice=0, resultado=None):
        if resultado is None:
            resultado = []

        if indice >= len(self.artigos):
            return resultado

        resultado.append(self.artigos[indice])

        return self.listar_artigos(indice + 1, resultado)

    # Pesquisa por título ou conteúdo.
    def pesquisar(self, termo, indice=0, resultado=None):
        if resultado is None:
            resultado = []

        if indice >= len(self.artigos):
            return resultado

        artigo = self.artigos[indice]

        if (
            termo.lower() in artigo["titulo"].lower()
            or termo.lower() in artigo["conteudo"].lower()
        ):
            resultado.append(artigo)

        return self.pesquisar(termo, indice + 1, resultado)

    # Pesquisa artigos por categoria.
    def pesquisar_categoria(self, categoria, indice=0, resultado=None):
        if resultado is None:
            resultado = []

        if indice >= len(self.artigos):
            return resultado

        artigo = self.artigos[indice]

        if artigo["categoria"].lower() == categoria.lower():
            resultado.append(artigo)

        return self.pesquisar_categoria(
            categoria, indice + 1, resultado
        )

    # Descobre o próximo identificador.
    def maior_id(self, indice=0, maior=0):
        if indice >= len(self.artigos):
            return maior

        identificador = self.artigos[indice]["id"]

        return self.maior_id(
            indice + 1,
            max(maior, identificador)
        )

    # Cria um artigo.
    def criar_artigo(self, dados):
        titulo = dados.get("titulo")
        categoria = dados.get("categoria")
        conteudo = dados.get("conteudo")
        autor = dados.get("autor", "Anônimo")

        if not titulo or not categoria or not conteudo:
            return None

        artigo = {
            "id": self.maior_id() + 1,
            "titulo": titulo,
            "categoria": categoria,
            "conteudo": conteudo,
            "autor": autor,
            "comentarios": []
        }

        self.artigos.append(artigo)

        return artigo

    # Atualiza um artigo.
    def editar_artigo(self, identificador, dados):
        artigo = self.procurar_artigo(identificador)

        if artigo is None:
            return None

        artigo["titulo"] = dados.get("titulo", artigo["titulo"])
        artigo["categoria"] = dados.get("categoria", artigo["categoria"])
        artigo["conteudo"] = dados.get("conteudo", artigo["conteudo"])

        return artigo

    # Exclui um artigo.
    def excluir_artigo(self, identificador, indice=0):
        if indice >= len(self.artigos):
            return False

        if self.artigos[indice]["id"] == identificador:
            self.artigos.pop(indice)
            return True

        return self.excluir_artigo(identificador, indice + 1)

    # Adiciona comentários aos artigos.
    def comentar(self, identificador, dados):
        artigo = self.procurar_artigo(identificador)

        if artigo is None:
            return None

        autor = dados.get("autor")
        mensagem = dados.get("mensagem")

        if not autor or not mensagem:
            return None

        comentario = {
            "autor": autor,
            "mensagem": mensagem
        }

        artigo["comentarios"].append(comentario)

        return comentario


portal = PortalConhecimento()


@app.get("/")
def inicio():
    return jsonify({
        "site": "Portal de Conhecimentos Gerais",
        "status": "online",
        "rotas": [
            "GET /artigos",
            "GET /artigos/<id>",
            "GET /pesquisar/<termo>",
            "GET /categorias/<categoria>",
            "POST /artigos",
            "PUT /artigos/<id>",
            "DELETE /artigos/<id>",
            "POST /artigos/<id>/comentarios"
        ]
    })


@app.get("/artigos")
def listar_artigos():
    return jsonify(portal.listar_artigos())


@app.get("/artigos/<int:identificador>")
def consultar_artigo(identificador):
    artigo = portal.procurar_artigo(identificador)

    if artigo is None:
        return jsonify({"erro": "Artigo não encontrado"}), 404

    return jsonify(artigo)


@app.get("/pesquisar/<string:termo>")
def pesquisar_artigos(termo):
    resultado = portal.pesquisar(termo)

    return jsonify({
        "termo": termo,
        "resultados": resultado
    })


@app.get("/categorias/<string:categoria>")
def consultar_categoria(categoria):
    resultado = portal.pesquisar_categoria(categoria)

    return jsonify({
        "categoria": categoria,
        "artigos": resultado
    })


@app.post("/artigos")
def criar_artigo():
    dados = request.get_json(silent=True) or {}
    artigo = portal.criar_artigo(dados)

    if artigo is None:
        return jsonify({
            "erro": "Título, categoria e conteúdo são obrigatórios"
        }), 400

    return jsonify(artigo), 201


@app.put("/artigos/<int:identificador>")
def editar_artigo(identificador):
    dados = request.get_json(silent=True) or {}
    artigo = portal.editar_artigo(identificador, dados)

    if artigo is None:
        return jsonify({"erro": "Artigo não encontrado"}), 404

    return jsonify(artigo)


@app.delete("/artigos/<int:identificador>")
def excluir_artigo(identificador):
    excluido = portal.excluir_artigo(identificador)

    if not excluido:
        return jsonify({"erro": "Artigo não encontrado"}), 404

    return jsonify({"mensagem": "Artigo excluído com sucesso"})


@app.post("/artigos/<int:identificador>/comentarios")
def adicionar_comentario(identificador):
    dados = request.get_json(silent=True) or {}
    comentario = portal.comentar(identificador, dados)

    if comentario is None:
        return jsonify({
            "erro": "Artigo inexistente ou dados do comentário inválidos"
        }), 400

    return jsonify(comentario), 201


if __name__ == "__main__":
    app.run(debug=True)