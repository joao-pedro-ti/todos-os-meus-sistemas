import scala.io.StdIn.readLine
import scala.util.Try

// ==========================================
// 1. ENTRADA E VALIDAÇÃO
// ==========================================

object Entrada {

  def texto(mensagem: String): String = {
    print(mensagem)
    Option(readLine()).getOrElse("").trim
  }

  def numero(mensagem: String): Double = {

    val valor = texto(mensagem).replace(",", ".")

    Try(valor.toDouble).toOption match {

      case Some(n) if n.isFinite && n > 0 => n

      case _ =>
        println("Digite um número positivo válido.")
        numero(mensagem)
    }
  }

  def inteiro(mensagem: String): Int = {

    Try(texto(mensagem).toInt).toOption match {

      case Some(n) if n >= 3 => n

      case _ =>
        println("Digite um inteiro maior ou igual a 3.")
        inteiro(mensagem)
    }
  }
}

// ==========================================
// 2. MODELOS GEOMÉTRICOS
// ==========================================

case class Ponto(x: Double, y: Double)

// ==========================================
// 3. CÁLCULOS GEOMÉTRICOS
// ==========================================

object Geometria {

  private def validar(valor: Double): Double = {

    if (!valor.isFinite || valor <= 0) {
      throw new IllegalArgumentException(
        "As dimensões devem ser positivas e finitas."
      )
    }

    valor
  }

  def quadrado(lado: Double): Double = {
    val l = validar(lado)
    l * l
  }

  def retangulo(base: Double, altura: Double): Double = {
    validar(base) * validar(altura)
  }

  def triangulo(base: Double, altura: Double): Double = {
    validar(base) * validar(altura) / 2
  }

  def circulo(raio: Double): Double = {
    val r = validar(raio)
    math.Pi * r * r
  }

  def trapezio(
    baseMaior: Double,
    baseMenor: Double,
    altura: Double
  ): Double = {

    (validar(baseMaior) + validar(baseMenor)) *
      validar(altura) / 2
  }

  def paralelogramo(base: Double, altura: Double): Double = {
    validar(base) * validar(altura)
  }

  def losango(diagonalMaior: Double, diagonalMenor: Double): Double = {
    validar(diagonalMaior) * validar(diagonalMenor) / 2
  }

  def elipse(eixoMaior: Double, eixoMenor: Double): Double = {
    math.Pi * validar(eixoMaior) * validar(eixoMenor)
  }

  def poligonoRegular(lados: Int, lado: Double): Double = {

    if (lados < 3) {
      throw new IllegalArgumentException(
        "Um polígono precisa de pelo menos três lados."
      )
    }

    val l = validar(lado)

    (lados * l * l) /
      (4 * math.tan(math.Pi / lados))
  }

  def setorCircular(raio: Double, angulo: Double): Double = {

    if (!angulo.isFinite || angulo <= 0 || angulo > 360) {
      throw new IllegalArgumentException(
        "O ângulo deve estar entre 0 e 360 graus."
      )
    }

    math.Pi * math.pow(validar(raio), 2) * angulo / 360
  }

  def coroaCircular(raioMaior: Double, raioMenor: Double): Double = {

    val maior = validar(raioMaior)
    val menor = validar(raioMenor)

    if (maior <= menor) {
      throw new IllegalArgumentException(
        "O raio externo precisa ser maior que o interno."
      )
    }

    math.Pi * (maior * maior - menor * menor)
  }

  // Fórmula de Shoelace para polígonos irregulares.

  def poligonoIrregular(pontos: Vector[Ponto]): Double = {

    if (pontos.length < 3) {
      throw new IllegalArgumentException(
        "São necessários pelo menos três vértices."
      )
    }

    def somar(indice: Int): Double = {

      if (indice >= pontos.length) {
        0.0
      } else {

        val atual = pontos(indice)
        val proximo = pontos((indice + 1) % pontos.length)

        val parcela =
          atual.x * proximo.y - proximo.x * atual.y

        parcela + somar(indice + 1)
      }
    }

    math.abs(somar(0)) / 2
  }
}

// ==========================================
// 4. COLETA DE COORDENADAS
// ==========================================

object CadastroPontos {

  def coletar(
    quantidade: Int,
    indice: Int,
    pontos: Vector[Ponto]
  ): Vector[Ponto] = {

    if (indice >= quantidade) {
      pontos
    } else {

      println(s"\nVértice ${indice + 1}")

      val x = Entrada.texto("Coordenada X: ")
      val y = Entrada.texto("Coordenada Y: ")

      val ponto = for {
        px <- Try(x.replace(",", ".").toDouble).toOption
        py <- Try(y.replace(",", ".").toDouble).toOption
        if px.isFinite && py.isFinite
      } yield Ponto(px, py)

      ponto match {

        case Some(p) =>
          coletar(quantidade, indice + 1, pontos :+ p)

        case None =>
          println("Coordenadas inválidas. Repita este vértice.")
          coletar(quantidade, indice, pontos)
      }
    }
  }
}

// ==========================================
// 5. INTERFACE DE TERMINAL
// ==========================================

object Interface {

  def menu(): Unit = {

    println(
      """
        |======= CALCULADORA DE ÁREAS =======
        |
        |1  - Quadrado
        |2  - Retângulo
        |3  - Triângulo
        |4  - Círculo
        |5  - Trapézio
        |6  - Paralelogramo
        |7  - Losango
        |8  - Elipse
        |9  - Polígono regular
        |10 - Setor circular
        |11 - Coroa circular
        |12 - Polígono irregular
        |
        |0 - Sair
        |====================================
        |""".stripMargin
    )
  }

  def resultado(area: Double): Unit = {
    println(f"\nÁrea calculada: $area%.4f unidades²\n")
  }

  def erro(mensagem: String): Unit = {
    println(s"\nErro: $mensagem\n")
  }
}

// ==========================================
// 6. CONTROLADOR GEOMÉTRICO
// ==========================================

object Controlador {

  def executar(opcao: Int): Unit = {

    val calculo = Try {

      opcao match {

        case 1 =>
          Geometria.quadrado(
            Entrada.numero("Lado: ")
          )

        case 2 =>
          Geometria.retangulo(
            Entrada.numero("Base: "),
            Entrada.numero("Altura: ")
          )

        case 3 =>
          Geometria.triangulo(
            Entrada.numero("Base: "),
            Entrada.numero("Altura: ")
          )

        case 4 =>
          Geometria.circulo(
            Entrada.numero("Raio: ")
          )

        case 5 =>
          Geometria.trapezio(
            Entrada.numero("Base maior: "),
            Entrada.numero("Base menor: "),
            Entrada.numero("Altura: ")
          )

        case 6 =>
          Geometria.paralelogramo(
            Entrada.numero("Base: "),
            Entrada.numero("Altura: ")
          )

        case 7 =>
          Geometria.losango(
            Entrada.numero("Diagonal maior: "),
            Entrada.numero("Diagonal menor: ")
          )

        case 8 =>
          Geometria.elipse(
            Entrada.numero("Semieixo maior: "),
            Entrada.numero("Semieixo menor: ")
          )

        case 9 =>
          Geometria.poligonoRegular(
            Entrada.inteiro("Quantidade de lados: "),
            Entrada.numero("Comprimento do lado: ")
          )

        case 10 =>
          Geometria.setorCircular(
            Entrada.numero("Raio: "),
            Entrada.numero("Ângulo em graus: ")
          )

        case 11 =>
          Geometria.coroaCircular(
            Entrada.numero("Raio externo: "),
            Entrada.numero("Raio interno: ")
          )

        case 12 =>

          val quantidade =
            Entrada.inteiro("Quantidade de vértices: ")

          val pontos =
            CadastroPontos.coletar(quantidade, 0, Vector.empty)

          Geometria.poligonoIrregular(pontos)

        case _ =>
          throw new IllegalArgumentException("Opção inválida.")
      }
    }

    calculo match {

      case scala.util.Success(area) =>
        Interface.resultado(area)

      case scala.util.Failure(erro) =>
        Interface.erro(erro.getMessage)
    }
  }
}

// ==========================================
// 7. APLICAÇÃO PRINCIPAL
// ==========================================

object Main {

  def iniciar(): Unit = {

    Interface.menu()

    val opcao = Try(
      Entrada.texto("Escolha uma figura: ").toInt
    ).getOrElse(-1)

    if (opcao == 0) {

      println("Calculadora encerrada.")

    } else {

      Controlador.executar(opcao)
      iniciar()
    }
  }

  def main(args: Array[String]): Unit = {
    iniciar()
  }
}