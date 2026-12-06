import scala.io.StdIn.readLine
import scala.util.Try

object Entrada {

  def inteiro(mensagem: String): Int = {

    print(mensagem)

    Try(Option(readLine()).getOrElse("").trim.toInt).toOption match {

      case Some(n) if n > 0 => n

      case _ =>
        println("Digite um inteiro positivo.")
        inteiro(mensagem)
    }
  }
}

object Sequencia {

  def gerar(
    quantidade: Int,
    resultadoAnterior: BigInt,
    incremento: BigInt
  ): Unit = {

    if (quantidade <= 0) {
      println("\nSequência concluída.")
    } else {

      val resultado = resultadoAnterior + incremento

      println(
        s"$resultadoAnterior + $incremento = $resultado"
      )

      gerar(
        quantidade - 1,
        resultado,
        incremento + 1
      )
    }
  }

  def iniciar(quantidade: Int): Unit = {

    println("\n=== SEQUÊNCIA PROGRESSIVA ===")

    gerar(
      quantidade,
      BigInt(1),
      BigInt(1)
    )
  }
}

object Main {

  def main(args: Array[String]): Unit = {

    println("=== GERADOR DE SOMAS PROGRESSIVAS ===")

    val quantidade =
      Entrada.inteiro("Quantas operações deseja gerar? ")

    Sequencia.iniciar(quantidade)
  }
}