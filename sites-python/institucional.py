from flask import Flask, jsonify, request
from uuid import uuid4

app = Flask(__name__)

# ==========================================
# 1. ARMAZENAMENTO TEMPORÁRIO
# ==========================================

class BancoMemoria:

    instituicao = {
        "nome": "Empresa Exemplo",
        "descricao": "Organização especializada em tecnologia.",
        "missao": "Oferecer soluções eficientes.",
        "visao": "Ser referência em inovação.",
        "valores": [
            "Ética",
            "Inovação",
            "Transparência",
            "Responsabilidade"
        ]
    }

    servicos = [
        {
            "id": 1,
            "nome": "Desenvolvimento de Software",
            "categoria": "Tecnologia",
            "descricao": "Criação de sistemas personalizados."
        },
        {
            "id": 2,
            "nome": "Consultoria Empresarial",
            "categoria": "Consultoria",
            "descricao": "Orientação para organizações."
        },
        {
            "id": 3,
            "nome": "Análise de Dados",
            "categoria": "Tecnologia",
            "descricao": "Interpretação de informações."
        }
    ]

    equipe = [
        {
            "id": 1,
            "nome": "Ana Silva",
            "cargo": "Diretora"
        },
        {
            "id": 2,
            "nome": "Carlos Souza",
            "cargo": "Analista de Sistemas"
        }
    ]

    noticias = [
        {
            "id": 1,
            "titulo": "Novos serviços disponíveis",
            "conteudo": "Conheça nossas novas soluções.",
            "categoria": "Comunicado"
        }
    ]

    perguntas = [
        {
            "id": 1,
            "pergunta": "Como entrar em contato?",
            "resposta": "Utilize nosso formulário de contato."
        },
        {
            "id": 2,
            "pergunta": "Quais serviços são oferecidos?",
            "resposta": "Oferecemos tecnologia e consultoria."
        }
    ]

    mensagens = []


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
    def filtrar(lista, campo, valor, indice=0):

        if indice >= len(lista):
            return []

        atual = lista[indice]

        restantes = Consultas.filtrar(
            lista, campo, valor, indice + 1
        )

        if atual[campo].lower() == valor.lower():
            return [atual] + restantes

        return restantes


# ==========================================
# 3. SERVIÇO INSTITUCIONAL
# ==========================================

class ServicoInstitucional:

    @staticmethod
    def consultar():
        return BancoMemoria.instituicao


# ==========================================
# 4. SERVIÇO DE SERVIÇOS
# ==========================================

class ServicoInstitucionalServicos:

    @staticmethod
    def listar():
        return BancoMemoria.servicos

    @staticmethod
    def consultar(identificador):

        return Consultas.buscar(
            BancoMemoria.servicos, identificador
        )

    @staticmethod
    def pesquisar(categoria):

        return Consultas.filtrar(
            BancoMemoria.servicos,
            "categoria",
            categoria
        )


# ==========================================
# 5. SERVIÇO DE EQUIPE
# ==========================================

class ServicoEquipe:

    @staticmethod
    def listar():
        return BancoMemoria.equipe

    @staticmethod
    def consultar(identificador):

        return Consultas.buscar(
            BancoMemoria.equipe, identificador
        )


# ==========================================
# 6. SERVIÇO DE NOTÍCIAS
# ==========================================

class ServicoNoticias:

    @staticmethod
    def listar():
        return BancoMemoria.noticias

    @staticmethod
    def consultar(identificador):

        return Consultas.buscar(
            BancoMemoria.noticias, identificador
        )

    @staticmethod
    def publicar(dados):

        titulo = dados.get("titulo")
        conteudo = dados.get("conteudo")
        categoria = dados.get("categoria")

        if not all(
            isinstance(valor, str) and valor.strip()
            for valor in (titulo, conteudo, categoria)
        ):
            raise ValueError(
                "Título, conteúdo e categoria são obrigatórios."
            )

        noticia = {
            "id": str(uuid4()),
            "titulo": titulo.strip(),
            "conteudo": conteudo.strip(),
            "categoria": categoria.strip()
        }

        BancoMemoria.noticias.append(noticia)

        return noticia


# ==========================================
# 7. SERVIÇO DE PERGUNTAS FREQUENTES
# ==========================================

class ServicoPerguntas:

    @staticmethod
    def listar():
        return BancoMemoria.perguntas

    @staticmethod
    def consultar(identificador):

        return Consultas.buscar(
            BancoMemoria.perguntas, identificador
        )


# ==========================================
# 8. VALIDAÇÃO DE CONTATO
# ==========================================

class ValidacaoContato:

    @staticmethod
    def validar(dados):

        nome = dados.get("nome")
        email = dados.get("email")
        assunto = dados.get("assunto")
        mensagem = dados.get("mensagem")

        if not all(
            isinstance(valor, str) and valor.strip()
            for valor in (nome, email, assunto, mensagem)
        ):
            raise ValueError(
                "Todos os campos são obrigatórios."
            )

        if "@" not in email or "." not in email.split("@")[-1]:
            raise ValueError("E-mail inválido.")

        return True


# ==========================================
# 9. SERVIÇO DE CONTATO
# ==========================================

class ServicoContato:

    @staticmethod
    def receber(dados):

        ValidacaoContato.validar(dados)

        mensagem = {
            "id": str(uuid4()),
            "nome": dados["nome"].strip(),
            "email": dados["email"].strip(),
            "assunto": dados["assunto"].strip(),
            "mensagem": dados["mensagem"].strip(),
            "status": "Recebida"
        }

        BancoMemoria.mensagens.append(mensagem)

        return mensagem

    @staticmethod
    def listar():
        return BancoMemoria.mensagens


# ==========================================
# 10. TRATAMENTO DE ERROS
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
# 11. ROTA INÍCIO
# ==========================================

@app.get("/")
def inicio():
    return jsonify({
        "mensagem": "API funcionando corretamente!",
        "status": 200
    })

# ==========================================
# 12. ROTAS INSTITUCIONAIS
# ==========================================

@app.get("/instituicao")
def consultar_instituicao():

    return jsonify(
        ServicoInstitucional.consultar()
    )


# ==========================================
# 13. ROTAS DE SERVIÇOS
# ==========================================

@app.get("/servicos")
def listar_servicos():

    return jsonify(
        ServicoInstitucionalServicos.listar()
    )


@app.get("/servicos/<int:identificador>")
@tratar_erro
def consultar_servico(identificador):

    servico = ServicoInstitucionalServicos.consultar(
        identificador
    )

    if servico is None:
        raise ValueError("Serviço não encontrado.")

    return jsonify(servico)


@app.get("/servicos/categoria/<string:categoria>")
def pesquisar_servicos(categoria):

    return jsonify(
        ServicoInstitucionalServicos.pesquisar(categoria)
    )


# ==========================================
# 14. ROTAS DE EQUIPE
# ==========================================

@app.get("/equipe")
def listar_equipe():

    return jsonify(ServicoEquipe.listar())


@app.get("/equipe/<int:identificador>")
@tratar_erro
def consultar_membro(identificador):

    membro = ServicoEquipe.consultar(identificador)

    if membro is None:
        raise ValueError("Membro não encontrado.")

    return jsonify(membro)


# ==========================================
# 15. ROTAS DE NOTÍCIAS
# ==========================================

@app.get("/noticias")
def listar_noticias():

    return jsonify(ServicoNoticias.listar())


@app.get("/noticias/<string:identificador>")
@tratar_erro
def consultar_noticia(identificador):

    noticia = ServicoNoticias.consultar(identificador)

    if noticia is None:
        raise ValueError("Notícia não encontrada.")

    return jsonify(noticia)


@app.post("/noticias")
@tratar_erro
def publicar_noticia():

    dados = request.get_json(silent=True) or {}

    return jsonify(
        ServicoNoticias.publicar(dados)
    ), 201


# ==========================================
# 16. ROTAS DE PERGUNTAS FREQUENTES
# ==========================================

@app.get("/perguntas")
def listar_perguntas():

    return jsonify(ServicoPerguntas.listar())


@app.get("/perguntas/<int:identificador>")
@tratar_erro
def consultar_pergunta(identificador):

    pergunta = ServicoPerguntas.consultar(identificador)

    if pergunta is None:
        raise ValueError("Pergunta não encontrada.")

    return jsonify(pergunta)


# ==========================================
# 17. ROTAS DE CONTATO
# ==========================================

@app.post("/contato")
@tratar_erro
def enviar_mensagem():

    dados = request.get_json(silent=True) or {}

    return jsonify(
        ServicoContato.receber(dados)
    ), 201


@app.get("/contato")
def consultar_mensagens():

    return jsonify(ServicoContato.listar())


# ==========================================
# 18. INICIALIZAÇÃO
# ==========================================

if __name__ == "__main__":
    app.run(debug=True)