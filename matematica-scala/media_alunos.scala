import scala.io.StdIn.readLine
import scala.util.Try

object Entrada {

  def texto(mensagem: String): String = {
    print(mensagem)
    Option(readLine()).getOrElse("").trim
  }

  def nota(mensagem: String): Double = {

    val valor = texto(mensagem).replace(",", ".")

    Try(valor.toDouble).toOption match {
      case Some(n) if n.isFinite && n >= 0 && n <= 10 => n
      case _ =>
        println("Nota inválida. Utilize valores entre 0 e 10.")
        nota(mensagem)
    }
  }

  def inteiro(mensagem: String): Int = {

    Try(texto(mensagem).toInt).toOption match {
      case Some(n) if n > 0 => n
      case _ =>
        println("Digite uma quantidade válida.")
        inteiro(mensagem)
    }
  }
}

object CalculadoraMedia {

  def calcular(notas: List[Double]): Double = {

    def somar(lista: List[Double]): Double = {
      lista match {
        case Nil => 0.0
        case cabeca :: cauda => cabeca + somar(cauda)
      }
    }

    somar(notas) / notas.length
  }

  def situacao(media: Double): String = {
    if (media >= 7) "Aprovado"
    else if (media >= 5) "Recuperação"
    else "Reprovado"
  }
}

object CadastroNotas {

  def coletarNotas(bimestre: Int, acumuladas: List[Double]): List[Double] = {

    if (bimestre > 4) {
      acumuladas
    } else {

      val nota = Entrada.nota(s"Nota do $bimestreº bimestre: ")

      coletarNotas(bimestre + 1, acumuladas :+ nota)
    }
  }
}

object Relatorio {

  def exibir(nome: String, notas: List[Double], media: Double): Unit = {

    println("\n========== BOLETIM ==========")
    println(s"Aluno: $nome")

    println(s"1º Bimestre: ${notas(0)}")
    println(s"2º Bimestre: ${notas(1)}")
    println(s"3º Bimestre: ${notas(2)}")
    println(s"4º Bimestre: ${notas(3)}")

    println(f"Média final: $media%.2f")
    println(s"Situação: ${CalculadoraMedia.situacao(media)}")

    println("=============================\n")
  }
}

object Professor {

  def processarAlunos(quantidade: Int, materia: String): Unit = {

    if (quantidade <= 0) {
      println(s"Todos os alunos de $materia foram avaliados.")
    } else {

      println(s"\nAluno $quantidade")

      val nome = Entrada.texto("Nome do aluno: ")

      val notas = CadastroNotas.coletarNotas(1, Nil)

      val media = CalculadoraMedia.calcular(notas)

      Relatorio.exibir(nome, notas, media)

      processarAlunos(quantidade - 1, materia)
    }
  }
}

object Main {

  def main(args: Array[String]): Unit = {

    println("=== SISTEMA DE AVALIAÇÃO ESCOLAR ===")

    val materia =
      Entrada.texto("Qual matéria você pretende dar aula? ")

    val quantidade =
      Entrada.inteiro("Quantos alunos deseja avaliar? ")

    println(s"\nMatéria selecionada: $materia")

    Professor.processarAlunos(quantidade, materia)
  }
}