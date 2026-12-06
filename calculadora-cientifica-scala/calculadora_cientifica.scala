import scala.io.StdIn.readLine
import scala.util.Try

// ==========================================
// 1. OPERAÇÕES MATEMÁTICAS
// ==========================================

object Operacoes {

  def calcular(a: Double, b: Double, op: String): Double = {
    op match {
      case "+" => a + b
      case "-" => a - b
      case "*" => a * b
      case "/" =>
        exigir(b != 0, "Divisão por zero!")
        a / b

      case "^" => math.pow(a, b)

      case "%" =>
        exigir(b != 0, "Módulo por zero!")
        a % b

      case _ =>
        throw new IllegalArgumentException("Operação inválida!")
    }
  }

  def raiz(a: Double): Double = {
    exigir(a >= 0, "Não existe raiz real de número negativo!")
    math.sqrt(a)
  }

  def fatorial(n: Int): BigInt = {
    exigir(n >= 0, "Fatorial não aceita números negativos!")

    def recursao(valor: Int): BigInt = {
      if (valor <= 1) BigInt(1)
      else BigInt(valor) * recursao(valor - 1)
    }

    recursao(n)
  }

  def seno(a: Double): Double = math.sin(math.toRadians(a))

  def cosseno(a: Double): Double = math.cos(math.toRadians(a))

  def tangente(a: Double): Double = {
    exigir(math.abs(math.cos(math.toRadians(a))) > 1e-12,
      "Tangente indefinida para esse ângulo!")
    math.tan(math.toRadians(a))
  }

  def logaritmo(a: Double): Double = {
    exigir(a > 0, "Logaritmo exige número positivo!")
    math.log10(a)
  }

  def logaritmoNatural(a: Double): Double = {
    exigir(a > 0, "Logaritmo natural exige número positivo!")
    math.log(a)
  }

  def exponencial(a: Double): Double = math.exp(a)

  def valorAbsoluto(a: Double): Double = math.abs(a)

  def exigir(condicao: Boolean, mensagem: String): Unit = {
    if (!condicao) throw new IllegalArgumentException(mensagem)
  }
}

// ==========================================
// 2. ENTRADA DE DADOS
// ==========================================

object Entrada {

  def lerTexto(mensagem: String): String = {
    print(mensagem)
    Option(readLine()).getOrElse("").trim
  }

  def lerNumero(mensagem: String): Double = {
    val entrada = lerTexto(mensagem).replace(",", ".")

    Try(entrada.toDouble).getOrElse {
      println("Valor inválido. Tente novamente.")
      lerNumero(mensagem)
    }
  }

  def lerInteiro(mensagem: String): Int = {
    val entrada = lerTexto(mensagem)

    Try(entrada.toInt).getOrElse {
      println("Digite um número inteiro válido.")
      lerInteiro(mensagem)
    }
  }
}

// ==========================================
// 3. INTERFACE DE TERMINAL
// ==========================================

object Interface {

  def exibirMenu(): Unit = {
    println(
      """
        |=====================================
        |       CALCULADORA CIENTÍFICA
        |=====================================
        |
        | OPERAÇÕES BÁSICAS
        | 1 - Adição
        | 2 - Subtração
        | 3 - Multiplicação
        | 4 - Divisão
        | 5 - Potenciação
        | 6 - Módulo
        |
        | OPERAÇÕES CIENTÍFICAS
        | 7  - Raiz quadrada
        | 8  - Fatorial
        | 9  - Seno
        | 10 - Cosseno
        | 11 - Tangente
        | 12 - Logaritmo decimal
        | 13 - Logaritmo natural
        | 14 - Exponencial
        | 15 - Valor absoluto
        |
        | 0 - Sair
        |=====================================
        |""".stripMargin
    )
  }

  def exibirResultado(resultado: Double): Unit = {
    println(s"\nResultado: $resultado\n")
  }

  def exibirErro(mensagem: String): Unit = {
    println(s"\nErro: $mensagem\n")
  }
}

// ==========================================
// 4. CONTROLADOR DA CALCULADORA
// ==========================================

object Controlador {

  def executarOperacao(opcao: Int): Unit = {

    val resultado = Try {

      opcao match {

        case 1 =>
          Operacoes.calcular(
            Entrada.lerNumero("Primeiro número: "),
            Entrada.lerNumero("Segundo número: "),
            "+"
          )

        case 2 =>
          Operacoes.calcular(
            Entrada.lerNumero("Primeiro número: "),
            Entrada.lerNumero("Segundo número: "),
            "-"
          )

        case 3 =>
          Operacoes.calcular(
            Entrada.lerNumero("Primeiro número: "),
            Entrada.lerNumero("Segundo número: "),
            "*"
          )

        case 4 =>
          Operacoes.calcular(
            Entrada.lerNumero("Primeiro número: "),
            Entrada.lerNumero("Segundo número: "),
            "/"
          )

        case 5 =>
          Operacoes.calcular(
            Entrada.lerNumero("Base: "),
            Entrada.lerNumero("Expoente: "),
            "^"
          )

        case 6 =>
          Operacoes.calcular(
            Entrada.lerNumero("Primeiro número: "),
            Entrada.lerNumero("Segundo número: "),
            "%"
          )

        case 7 =>
          Operacoes.raiz(Entrada.lerNumero("Número: "))

        case 8 =>
          Operacoes.fatorial(
            Entrada.lerInteiro("Número inteiro: ")
          ).toDouble

        case 9 =>
          Operacoes.seno(Entrada.lerNumero("Ângulo em graus: "))

        case 10 =>
          Operacoes.cosseno(Entrada.lerNumero("Ângulo em graus: "))

        case 11 =>
          Operacoes.tangente(Entrada.lerNumero("Ângulo em graus: "))

        case 12 =>
          Operacoes.logaritmo(Entrada.lerNumero("Número: "))

        case 13 =>
          Operacoes.logaritmoNatural(Entrada.lerNumero("Número: "))

        case 14 =>
          Operacoes.exponencial(Entrada.lerNumero("Expoente: "))

        case 15 =>
          Operacoes.valorAbsoluto(Entrada.lerNumero("Número: "))

        case _ =>
          throw new IllegalArgumentException("Opção inválida!")
      }
    }

    resultado match {
      case scala.util.Success(valor) =>
        Interface.exibirResultado(valor)

      case scala.util.Failure(erro) =>
        Interface.exibirErro(erro.getMessage)
    }
  }
}

// ==========================================
// 5. APLICAÇÃO PRINCIPAL
// ==========================================

object Main {

  def iniciar(): Unit = {
    Interface.exibirMenu()

    val opcao = Entrada.lerInteiro("Escolha uma opção: ")

    if (opcao == 0) {
      println("Calculadora encerrada.")
    } else {
      Controlador.executarOperacao(opcao)
      iniciar()
    }
  }

  def main(args: Array[String]): Unit = {
    iniciar()
  }
}