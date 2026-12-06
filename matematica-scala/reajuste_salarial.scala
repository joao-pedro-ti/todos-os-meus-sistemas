import scala.io.StdIn.readLine
import scala.util.Try

object Entrada {

  def texto(mensagem: String): String = {
    print(mensagem)
    Option(readLine()).getOrElse("").trim
  }

  def decimal(mensagem: String): Double = {

    val valor = texto(mensagem).replace(",", ".")

    Try(valor.toDouble).toOption match {
      case Some(n) if n.isFinite && n > 0 => n
      case _ =>
        println("Digite um valor positivo válido.")
        decimal(mensagem)
    }
  }

  def inteiro(mensagem: String): Int = {

    Try(texto(mensagem).toInt).toOption match {
      case Some(n) if n > 0 => n
      case _ =>
        println("Quantidade inválida.")
        inteiro(mensagem)
    }
  }
}

object CalculadoraSalarial {

  def calcularPercentual(salario: Double, percentual: Double): Double =
    salario * percentual / 100

  def aumentar(salario: Double, percentual: Double): Double =
    salario + calcularPercentual(salario, percentual)

  def reduzir(salario: Double, percentual: Double): Double =
    salario - calcularPercentual(salario, percentual)
}

object Reajuste {

  def processar(
    salario: Double,
    percentual: Double,
    operacao: Int
  ): Double = {

    operacao match {
      case 1 => CalculadoraSalarial.aumentar(salario, percentual)

      case 2 =>
        exigirReducao(percentual)
        CalculadoraSalarial.reduzir(salario, percentual)

      case _ =>
        throw new IllegalArgumentException("Operação inválida.")
    }
  }

  private def exigirReducao(percentual: Double): Unit = {

    if (percentual > 100) {
      throw new IllegalArgumentException(
        "A redução não pode ultrapassar 100%."
      )
    }
  }
}

object Relatorio {

  def exibir(
    nome: String,
    anterior: Double,
    percentual: Double,
    novo: Double
  ): Unit = {

    println("\n======= REAJUSTE SALARIAL =======")

    println(s"Funcionário: $nome")
    println(f"Salário anterior: R$ $anterior%.2f")
    println(f"Percentual aplicado: $percentual%.2f%%")
    println(f"Valor da alteração: R$ ${math.abs(novo - anterior)}%.2f")
    println(f"Novo salário: R$ $novo%.2f")

    println("=================================\n")
  }
}

object Funcionarios {

  def processar(quantidade: Int): Unit = {

    if (quantidade <= 0) {
      println("Processamento salarial concluído.")
    } else {

      println(s"\nFuncionário $quantidade")

      val nome = Entrada.texto("Nome: ")
      val salario = Entrada.decimal("Salário atual: R$ ")

      println("\n1 - Aumento salarial")
      println("2 - Redução salarial")

      val operacao = Entrada.inteiro("Escolha a operação: ")

      if (operacao != 1 && operacao != 2) {
        println("Operação inválida. Tente novamente.")
        processar(quantidade)
      } else {

        val percentual = Entrada.decimal("Percentual: ")

        Try(Reajuste.processar(salario, percentual, operacao)) match {

          case scala.util.Success(novoSalario) =>
            Relatorio.exibir(nome, salario, percentual, novoSalario)
            processar(quantidade - 1)

          case scala.util.Failure(erro) =>
            println(s"Erro: ${erro.getMessage}")
            processar(quantidade)
        }
      }
    }
  }
}

object Main {

  def main(args: Array[String]): Unit = {

    println("=== SISTEMA DE REAJUSTE SALARIAL ===")

    val quantidade =
      Entrada.inteiro("Quantidade de funcionários: ")

    Funcionarios.processar(quantidade)
  }
}