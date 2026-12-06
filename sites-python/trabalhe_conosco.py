from flask import Flask, jsonify, request

app = Flask(__name__)

class SistemaTrabalheConosco:
    def __init__(self):
        self.vagas = [
            {
                "id": 1,
                "cargo": "Desenvolvedor Python",
                "departamento": "Tecnologia",
                "descricao": "Desenvolvimento e manutenção de aplicações Python.",
                "requisitos": ["Python", "Lógica de programação", "Git"],
                "salario": 3500,
                "status": "Aberta"
            },
            {
                "id": 2,
                "cargo": "Analista de Sistemas",
                "departamento": "Tecnologia",
                "descricao": "Análise de requisitos e documentação de sistemas.",
                "requisitos": ["Análise de sistemas", "SQL", "UML"],
                "salario": 4000,
                "status": "Aberta"
            },
            {
                "id": 3,
                "cargo": "Assistente Administrativo",
                "departamento": "Administrativo",
                "descricao": "Apoio às atividades administrativas da empresa.",
                "requisitos": ["Organização", "Pacote Office"],
                "salario": 2200,
                "status": "Aberta"
            }
        ]

        self.candidatos = []
        self.candidaturas = []

    # Procura uma vaga recursivamente.
    def procurar_vaga(self, identificador, indice=0):
        if indice >= len(self.vagas):
            return None

        vaga = self.vagas[indice]

        if vaga["id"] == identificador:
            return vaga

        return self.procurar_vaga(identificador, indice + 1)

    # Procura um candidato recursivamente.
    def procurar_candidato(self, identificador, indice=0):
        if indice >= len(self.candidatos):
            return None

        candidato = self.candidatos[indice]

        if candidato["id"] == identificador:
            return candidato

        return self.procurar_candidato(identificador, indice + 1)

    # Lista as vagas recursivamente.
    def listar_vagas(self, indice=0, resultado=None):
        if resultado is None:
            resultado = []

        if indice >= len(self.vagas):
            return resultado

        resultado.append(self.vagas[indice])

        return self.listar_vagas(indice + 1, resultado)

    # Pesquisa vagas por cargo ou departamento.
    def pesquisar_vagas(self, termo, indice=0, resultado=None):
        if resultado is None:
            resultado = []

        if indice >= len(self.vagas):
            return resultado

        vaga = self.vagas[indice]

        if (
            termo.lower() in vaga["cargo"].lower()
            or termo.lower() in vaga["departamento"].lower()
        ):
            resultado.append(vaga)

        return self.pesquisar_vagas(termo, indice + 1, resultado)

    # Calcula o próximo identificador.
    def proximo_id(self, lista, indice=0, maior=0):
        if indice >= len(lista):
            return maior + 1

        identificador = lista[indice]["id"]

        return self.proximo_id(
            lista,
            indice + 1,
            max(maior, identificador)
        )

    # Cadastra uma nova vaga.
    def cadastrar_vaga(self, dados):
        cargo = dados.get("cargo")
        departamento = dados.get("departamento")
        descricao = dados.get("descricao")
        requisitos = dados.get("requisitos", [])
        salario = dados.get("salario")

        if not cargo or not departamento or not descricao:
            return None

        if not isinstance(requisitos, list):
            return None

        if (
            not isinstance(salario, (int, float))
            or isinstance(salario, bool)
            or salario <= 0
        ):
            return None

        vaga = {
            "id": self.proximo_id(self.vagas),
            "cargo": cargo,
            "departamento": departamento,
            "descricao": descricao,
            "requisitos": requisitos,
            "salario": salario,
            "status": "Aberta"
        }

        self.vagas.append(vaga)

        return vaga

    # Encerra uma vaga.
    def encerrar_vaga(self, identificador):
        vaga = self.procurar_vaga(identificador)

        if vaga is None:
            return None

        vaga["status"] = "Encerrada"

        return vaga

    # Cadastra o candidato e registra sua candidatura.
    def candidatar(self, dados):
        nome = dados.get("nome")
        email = dados.get("email")
        telefone = dados.get("telefone")
        formacao = dados.get("formacao")
        experiencia = dados.get("experiencia", "")
        curriculo = dados.get("curriculo")

        identificador_vaga = dados.get("vaga_id")

        if not nome or not email or not telefone or not formacao:
            return None

        if not isinstance(identificador_vaga, int):
            return None

        vaga = self.procurar_vaga(identificador_vaga)

        if vaga is None or vaga["status"] != "Aberta":
            return None

        candidato = {
            "id": self.proximo_id(self.candidatos),
            "nome": nome,
            "email": email,
            "telefone": telefone,
            "formacao": formacao,
            "experiencia": experiencia,
            "curriculo": curriculo
        }

        self.candidatos.append(candidato)

        candidatura = {
            "id": self.proximo_id(self.candidaturas),
            "candidato_id": candidato["id"],
            "vaga_id": vaga["id"],
            "cargo": vaga["cargo"],
            "status": "Recebida"
        }

        self.candidaturas.append(candidatura)

        return {
            "candidato": candidato,
            "candidatura": candidatura
        }

    # Lista os candidatos recursivamente.
    def listar_candidatos(self, indice=0, resultado=None):
        if resultado is None:
            resultado = []

        if indice >= len(self.candidatos):
            return resultado

        resultado.append(self.candidatos[indice])

        return self.listar_candidatos(indice + 1, resultado)

    # Lista as candidaturas recursivamente.
    def listar_candidaturas(self, indice=0, resultado=None):
        if resultado is None:
            resultado = []

        if indice >= len(self.candidaturas):
            return resultado

        resultado.append(self.candidaturas[indice])

        return self.listar_candidaturas(indice + 1, resultado)

    # Consulta candidaturas de uma vaga.
    def candidaturas_por_vaga(self, identificador, indice=0, resultado=None):
        if resultado is None:
            resultado = []

        if indice >= len(self.candidaturas):
            return resultado

        candidatura = self.candidaturas[indice]

        if candidatura["vaga_id"] == identificador:
            resultado.append(candidatura)

        return self.candidaturas_por_vaga(
            identificador, indice + 1, resultado
        )

    # Atualiza o andamento de uma candidatura.
    def atualizar_candidatura(self, identificador, dados, indice=0):
        if indice >= len(self.candidaturas):
            return None

        candidatura = self.candidaturas[indice]

        if candidatura["id"] == identificador:
            novo_status = dados.get("status")

            status_validos = [
                "Recebida",
                "Em análise",
                "Entrevista",
                "Aprovada",
                "Reprovada"
            ]

            if novo_status not in status_validos:
                return False

            candidatura["status"] = novo_status

            return candidatura

        return self.atualizar_candidatura(
            identificador, dados, indice + 1
        )


sistema = SistemaTrabalheConosco()


@app.get("/")
def inicio():
    return jsonify({
        "site": "Trabalhe Conosco",
        "status": "online",
        "rotas": [
            "GET /vagas",
            "GET /vagas/<id>",
            "GET /pesquisar/<termo>",
            "POST /vagas",
            "PATCH /vagas/<id>/encerrar",
            "POST /candidaturas",
            "GET /candidatos",
            "GET /candidaturas",
            "GET /vagas/<id>/candidaturas",
            "PATCH /candidaturas/<id>"
        ]
    })


@app.get("/vagas")
def listar_vagas():
    return jsonify(sistema.listar_vagas())


@app.get("/vagas/<int:identificador>")
def consultar_vaga(identificador):
    vaga = sistema.procurar_vaga(identificador)

    if vaga is None:
        return jsonify({"erro": "Vaga não encontrada"}), 404

    return jsonify(vaga)


@app.get("/pesquisar/<string:termo>")
def pesquisar_vagas(termo):
    resultado = sistema.pesquisar_vagas(termo)

    return jsonify({
        "termo": termo,
        "vagas": resultado
    })


@app.post("/vagas")
def cadastrar_vaga():
    dados = request.get_json(silent=True) or {}
    vaga = sistema.cadastrar_vaga(dados)

    if vaga is None:
        return jsonify({
            "erro": "Dados inválidos. Verifique cargo, departamento, descrição, requisitos e salário."
        }), 400

    return jsonify(vaga), 201


@app.patch("/vagas/<int:identificador>/encerrar")
def encerrar_vaga(identificador):
    vaga = sistema.encerrar_vaga(identificador)

    if vaga is None:
        return jsonify({"erro": "Vaga não encontrada"}), 404

    return jsonify({
        "mensagem": "Vaga encerrada",
        "vaga": vaga
    })


@app.post("/candidaturas")
def realizar_candidatura():
    dados = request.get_json(silent=True) or {}
    resultado = sistema.candidatar(dados)

    if resultado is None:
        return jsonify({
            "erro": "Dados inválidos ou vaga indisponível"
        }), 400

    return jsonify(resultado), 201


@app.get("/candidatos")
def listar_candidatos():
    return jsonify(sistema.listar_candidatos())


@app.get("/candidaturas")
def listar_candidaturas():
    return jsonify(sistema.listar_candidaturas())


@app.get("/vagas/<int:identificador>/candidaturas")
def consultar_candidaturas(identificador):
    vaga = sistema.procurar_vaga(identificador)

    if vaga is None:
        return jsonify({"erro": "Vaga não encontrada"}), 404

    resultado = sistema.candidaturas_por_vaga(identificador)

    return jsonify({
        "vaga": vaga["cargo"],
        "candidaturas": resultado
    })


@app.patch("/candidaturas/<int:identificador>")
def atualizar_candidatura(identificador):
    dados = request.get_json(silent=True) or {}

    resultado = sistema.atualizar_candidatura(
        identificador, dados
    )

    if resultado is None:
        return jsonify({"erro": "Candidatura não encontrada"}), 404

    if resultado is False:
        return jsonify({
            "erro": "Status inválido"
        }), 400

    return jsonify(resultado)


if __name__ == "__main__":
    app.run(debug=True)