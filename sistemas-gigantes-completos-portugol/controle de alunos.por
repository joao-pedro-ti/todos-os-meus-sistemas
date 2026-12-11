
programa
{
	
    cadeia alunos[40]
    cadeia disciplinas[40]

    real notas[40][4]
    inteiro questoes[40][4]
    inteiro acertos[40][4]
    logico lancado[40][4]

    funcao inicio()
    {
    	
        inteiro i, j, k
        inteiro opcao
        inteiro materia_escolhida
        inteiro aluno_escolhido
        inteiro indice
        inteiro bimestre
        inteiro continuar
        inteiro quantidade
        inteiro maior_frequencia
        inteiro frequencia[4]
        inteiro quantidade_lancada
        inteiro pior
        inteiro melhor
        real soma
        real media
        real aproveitamento
        real maior_nota
        real menor_nota
        logico seguir
        logico ja_mostrou

        //
       // MATEMÁTICA
      //

        alunos[0] = "Ana Clara"
        alunos[1] = "Bruno Henrique"
        alunos[2] = "Camila Ferreira"
        alunos[3] = "Daniel Oliveira"
        alunos[4] = "Eduarda Martins"
        alunos[5] = "Felipe Rodrigues"
        alunos[6] = "Gabriela Santos"
        alunos[7] = "Heitor Almeida"
        alunos[8] = "Isabela Costa"
        alunos[9] = "João Vitor"

        //
       // lÍNGUA INGLESA
      //
        
        alunos[10] = "Amanda Ribeiro"
        alunos[11] = "Bernardo Lima"
        alunos[12] = "Carolina Mendes"
        alunos[13] = "Diego Carvalho"
        alunos[14] = "Elisa Fernandes"
        alunos[15] = "Fernando Gomes"
        alunos[16] = "Giovana Barbosa"
        alunos[17] = "Hugo Pereira"
        alunos[18] = "Isadora Rocha"
        alunos[19] = "Joaquim Teixeira"

        //
       // lÍNGUA PORTUGUESA
      //
      
        alunos[20] = "Alice Monteiro"
        alunos[21] = "Caio Moreira"
        alunos[22] = "Débora Cardoso"
        alunos[23] = "Enzo Nascimento"
        alunos[24] = "Flávia Araujo"
        alunos[25] = "Gustavo Correia"
        alunos[26] = "Helena Batista"
        alunos[27] = "Igor Freitas"
        alunos[28] = "Júlia Castro"
        alunos[29] = "Leonardo Dias"

        //
       // GEOGRAFIA
      //
      
        alunos[30] = "Bianca Campos"
        alunos[31] = "César Machado"
        alunos[32] = "Davi Lopes"
        alunos[33] = "Esther Vieira"
        alunos[34] = "Gabriel Cunha"
        alunos[35] = "Laura Mendes"
        alunos[36] = "Miguel Pinto"
        alunos[37] = "Nicole Duarte"
        alunos[38] = "Otávio Moreira"
        alunos[39] = "Valentina Reis"

        // =====================================
        // 2. CADASTRO DAS DISCIPLINAS
        // =====================================

        para (i = 0; i < 40; i++)
        {
        	
            se (i < 10)
            {
                disciplinas[i] = "Matematica"
            }
            
            senao se (i < 20)
            {
                disciplinas[i] = "Lingua Portuguesa"
            }
            
            senao se (i < 30)
            {
                disciplinas[i] = "Lingua Inglesa"
            }
            
            senao
            {
                disciplinas[i] = "Geografia"
            }
            
        }

        // =====================================
        // 3. INICIALIZAÇÃO DAS NOTAS
        // =====================================

        para (i = 0; i < 40; i++)
        {
        	
            para (j = 0; j < 4; j++)
            {
            	
                notas[i][j] = 0
                questoes[i][j] = 0
                acertos[i][j] = 0
                lancado[i][j] = falso
                
            }
        }

        // =====================================
        // 4. MENU PRINCIPAL
        // =====================================

        enquanto (verdadeiro)
        {
        	
            escreva("\n")
            escreva("====================================\n")
            escreva("       SISTEMA ESCOLAR\n")
            escreva("====================================\n")
            escreva("1 - Lançar notas\n")
            escreva("2 - Consultar estatisticas\n")
            escreva("3 - Consultar alunos cadastrados\n")
            escreva("0 - Sair do programa\n")
            escreva("====================================\n")

            escreva("Escolha uma opção: ")
            leia(opcao)

            // =================================
            // OPÇÃO 1 - LANÇAMENTO DE NOTAS
            // =================================

            se (opcao == 1)
            {
            	
                escreva("\nDISCIPLINAS\n")
                escreva("1 - Matemática\n")
                escreva("2 - Língua Portuguesa\n")
                escreva("3 - Língua Inglesa\n")
                escreva("4 - Geografia\n")

                escreva("\nEscolha a disciplina: ")
                leia(materia_escolhida)

                se (materia_escolhida < 1 ou materia_escolhida > 4)
                {
                	
                    escreva("\nDisciplina inválida!\n")
                }
                
                senao
                {
                	
                    escreva("\nALUNOS CADASTRADOS\n")

                    para (i = 0; i < 40; i++)
                    {
                    	
                        se (i >= (materia_escolhida - 1) * 10 e
                            i < materia_escolhida * 10)
                        {
                        	
                            escreva(i + 1, " - ", alunos[i], "\n")
                            
                        }
                    }

                    indice = -1

                    enquanto (indice == -1)
                    {
                    	
                        escreva("\nDigite o número do aluno: ")
                        leia(aluno_escolhido)

                        se (aluno_escolhido >= 1 e aluno_escolhido <= 40)
                        {
                        	
                            i = aluno_escolhido - 1

                            se (i >= (materia_escolhida - 1) * 10 e
                                i < materia_escolhida * 10)
                            {
                            	
                                indice = i
                            }
                            
                            senao
                            {
                            	
                                escreva("\nEste aluno não pertence à disciplina selecionada!\n")
                                
                            }
                        }
                        
                        senao
                        {
                        	
                            escreva("\nNúmero de aluno inválido!\n")
                            
                        }
                    }

                    escreva("\nAluno selecionado: ", alunos[indice])
                    escreva("\nDisciplina: ", disciplinas[indice], "\n")

                    escreva("\nEscolha o bimestre inicial (1 a 4): ")
                    leia(bimestre)

                    se (bimestre < 1 ou bimestre > 4)
                    {
                    	
                        escreva("\nBimestre inválido!\n")
                        
                    }
                    
                    senao
                    {
                    	
                        seguir = verdadeiro

                        enquanto (bimestre <= 4 e seguir == verdadeiro)
                        {
                        	
                            escreva("\n====================================\n")
                            escreva("ALUNO: ", alunos[indice], "\n")

                            se (bimestre == 1)
                            {
                            	
                                escreva("PRIMEIRO BIMESTRE\n")
                                
                            }
                            
                            senao se (bimestre == 2)
                            {
                            	
                                escreva("SEGUNDO BIMESTRE\n")
                                
                            }
                            
                            senao se (bimestre == 3)
                            {
                            	
                                escreva("TERCEIRO BIMESTRE\n")
                                
                            }
                            
                            senao
                            {
                            	
                                escreva("QUARTO BIMESTRE\n")
                                
                            }

                            escreva("====================================\n")

                            se (lancado[indice][bimestre - 1] == verdadeiro)
                            {
                            	
                                escreva("\nJá existe uma nota cadastrada neste bimestre.")
                                escreva("\nA nova prova substituirá os dados anteriores.\n")
                                
                            }

                            // QUANTIDADE DE QUESTÕES

                            quantidade = 0

                            enquanto (quantidade <= 0)
                            {
                            	
                                escreva("\nQuantidade total de questões: ")
                                leia(quantidade)

                                se (quantidade <= 0)
                                {
                                	
                                    escreva("Informe uma quantidade maior que zero!\n")
                                    
                                }
                            }

                            // QUANTIDADE DE ACERTOS

                            enquanto (verdadeiro)
                            {
                            	
                                escreva("Quantidade de acertos: ")
                                leia(acertos[indice][bimestre - 1])

                                se (acertos[indice][bimestre - 1] >= 0 e
                                    acertos[indice][bimestre - 1] <= quantidade)
                                {
                                	
                                    pare
                                    
                                }
                                
                                senao
                                {
                                	
                                    escreva("Quantidade de acertos inválida!\n")
                                    
                                }
                            }

                            // CÁLCULO DA NOTA

                            questoes[indice][bimestre - 1] = quantidade

                            notas[indice][bimestre - 1] =
                                (acertos[indice][bimestre - 1] * 10.0) / quantidade

                            // REGISTRO DO BIMESTRE

                            lancado[indice][bimestre - 1] = verdadeiro

                            // APROVEITAMENTO

                            aproveitamento =
                                (acertos[indice][bimestre - 1] * 100.0) / quantidade

                            escreva("\n====================================\n")
                            escreva("RESULTADO DA PROVA\n")
                            escreva("====================================\n")

                            escreva("Questões: ", questoes[indice][bimestre - 1], "\n")
                            escreva("Acertos: ", acertos[indice][bimestre - 1], "\n")
                            escreva("Nota: ", notas[indice][bimestre - 1], "\n")
                            escreva("Aproveitamento: ", aproveitamento, "%\n")

                            escreva("====================================\n")

                            // CONTROLE DOS BIMESTRES

                            se (bimestre < 4)
                            {
                            	
                                escreva("\nDeseja passar para o próximo bimestre?\n")
                                escreva("1 - Sim\n")
                                escreva("2 - Não\n")
                                leia(continuar)

                                se (continuar == 1)
                                {
                                	
                                    bimestre = bimestre + 1
                                    
                                }
                                senao
                                
                                {
                                	
                                    seguir = falso
                                    
                                }
                            }
                            
                            senao
                            {
                            	
                                escreva("\nTodos os bimestres foram percorridos!\n")
                                seguir = falso
                                
                            }
                        }
                    }
                }
            }

            // =================================
            // OPÇÃO 2 - ESTATÍSTICAS
            // =================================

            senao se (opcao == 2)
            {
            	
                escreva("\nCONSULTA DE ESTATÍSTICAS\n")

                para (i = 0; i < 40; i++)
                {
                	
                    escreva(i + 1, " - ", alunos[i], " | ", disciplinas[i], "\n")
                    
                }

                escreva("\nDigite o número do aluno: ")
                leia(aluno_escolhido)

                se (aluno_escolhido >= 1 e aluno_escolhido <= 40)
                {
                	
                    indice = aluno_escolhido - 1

                    soma = 0
                    quantidade_lancada = 0

                    maior_nota = -1
                    menor_nota = 11

                    melhor = -1
                    pior = -1

                    maior_frequencia = 0

                    para (i = 0; i < 4; i++)
                    {
                    	
                        frequencia[i] = 0
                        
                    }

                    escreva("\n====================================\n")
                    escreva("ESTATÍSTICAS DO ALUNO\n")
                    escreva("====================================\n")

                    escreva("Nome: ", alunos[indice], "\n")
                    escreva("Disciplina: ", disciplinas[indice], "\n")

                    // NOTAS E APROVEITAMENTO

                    para (i = 0; i < 4; i++)
                    {
                    	
                        se (lancado[indice][i] == verdadeiro)
                        {
                        	
                            soma = soma + notas[indice][i]
                            quantidade_lancada = quantidade_lancada + 1

                            aproveitamento =
                                (acertos[indice][i] * 100.0) / questoes[indice][i]

                            escreva("\n")

                            se (i == 0)
                            {
                            	
                                escreva("PRIMEIRO BIMESTRE\n")
                                
                            }
                            
                            senao se (i == 1)
                            {
                            	
                                escreva("SEGUNDO BIMESTRE\n")
                                
                            }
                            
                            senao se (i == 2)
                            {
                            	
                                escreva("TERCEIRO BIMESTRE\n")
                                
                            }
                            
                            senao
                            {
                            	
                                escreva("QUARTO BIMESTRE\n")
                                
                            }

                            escreva("Nota: ", notas[indice][i], "\n")
                            escreva("Questões: ", questoes[indice][i], "\n")
                            escreva("Acertos: ", acertos[indice][i], "\n")
                            escreva("Aproveitamento: ", aproveitamento, "%\n")

                            // MELHOR BIMESTRE

                            se (notas[indice][i] > maior_nota)
                            {
                            	
                                maior_nota = notas[indice][i]
                                melhor = i
                                
                            }

                            // PIOR BIMESTRE

                            se (notas[indice][i] < menor_nota)
                            {
                            	
                                menor_nota = notas[indice][i]
                                pior = i
                                
                            }
                        }
                        
                        senao
                        {
                        	
                            se (i == 0)
                            {
                            	
                                escreva("\nPRIMEIRO BIMESTRE: NÃO CADASTRADO\n")
                                
                            }
                            
                            senao se (i == 1)
                            {
                            	
                                escreva("\nSEGUNDO BIMESTRE: NÃO CADASTRADO\n")
                                
                            }
                            senao se (i == 2)
                            {
                            	
                                escreva("\nTERCEIRO BIMESTRE: NÃO CADASTRADO\n")
                                
                            }
                            
                            senao
                            
                            {
                            	
                                escreva("\nQUARTO BIMESTRE: NÃO CADASTRADO\n")
                                
                            }
                        }
                    }

                    // MÉDIA ATUAL

                    escreva("\n====================================\n")
                    escreva("RESUMO ESTATÍSTICO\n")
                    escreva("====================================\n")

                    se (quantidade_lancada > 0)
                    {
                    	
                        media = soma / quantidade_lancada

                        escreva("Média atual: ", media, "\n")

                        // MELHOR BIMESTRE

                        escreva("Melhor bimestre: ")

                        se (melhor == 0)
                        {
                        	
                            escreva("Primeiro Bimestre")
                            
                        }
                        
                        senao se (melhor == 1)
                        {
                        	
                            escreva("Segundo Bimestre")
                            
                        }
                        
                        senao se (melhor == 2)
                        {
                        	
                            escreva("Terceiro Bimestre")
                        }
                        
                        senao
                        {
                        	
                            escreva("Quarto Bimestre")
                            
                        }

                        escreva(" | Nota: ", maior_nota, "\n")

                        // PIOR BIMESTRE

                        escreva("Pior bimestre: ")

                        se (pior == 0)
                        {
                        	
                            escreva("Primeiro Bimestre")
                            
                        }
                        
                        senao se (pior == 1)
                        {
                        	
                            escreva("Segundo Bimestre")
                            
                        }
                        
                        senao se (pior == 2)
                        {
                        	
                            escreva("Terceiro Bimestre")
                            
                        }
                        
                        senao
                        {
                        	
                            escreva("Quarto Bimestre")
                            
                        }

                        escreva(" | Nota: ", menor_nota, "\n")

                        // MODA

                        para (i = 0; i < 4; i++)
                        {
                        	
                            se (lancado[indice][i] == verdadeiro)
                            {
                            	
                                frequencia[i] = 0
                                

                                para (j = 0; j < 4; j++)
                                {
                                	
                                    se (lancado[indice][j] == verdadeiro)
                                    {
                                    	
                                        se (notas[indice][i] == notas[indice][j])
                                        {
                                        	
                                            frequencia[i] = frequencia[i] + 1
                                            
                                        }
                                    }
                                }
                                

                                se (frequencia[i] > maior_frequencia)
                                {
                                	
                                    maior_frequencia = frequencia[i]
                                    
                                }
                            }
                        }

                        escreva("Moda: ")

                        se (maior_frequencia <= 1)
                        {
                        	
                            escreva("Não existe moda (notas sem repetição).\n")
                            
                        }
                        
                        senao
                        {
                        	
                            para (i = 0; i < 4; i++)
                            {
                            	
                                se (lancado[indice][i] == verdadeiro e
                                    frequencia[i] == maior_frequencia)
                                {
                                    ja_mostrou = falso

                                    para (j = 0; j < i; j++)
                                    {
                                    	
                                        se (lancado[indice][j] == verdadeiro e
                                            notas[indice][j] == notas[indice][i] e
                                            frequencia[j] == maior_frequencia)
                                        {
                                        	
                                            ja_mostrou = verdadeiro
                                            
                                        }
                                    }

                                    se (ja_mostrou == falso)
                                    {
                                    	
                                        escreva(notas[indice][i], " ")
                                        
                                    }
                                }
                            }

                            escreva("\nFrequência: ", maior_frequencia, " ocorrências\n")
                        }

                        escreva("Bimestres cadastrados: ", quantidade_lancada, " de 4\n")
                    }
                    
                    senao
                    {
                    	
                        escreva("Nenhuma nota cadastrada.\n")
                        escreva("Média atual: Indisponível\n")
                        escreva("Melhor bimestre: Indisponível\n")
                        escreva("Pior bimestre: Indisponível\n")
                        escreva("Moda: Indisponível\n")
                        
                    }

                    escreva("====================================\n")
                }
                
                senao
                {
                	
                    escreva("\nAluno inválido!\n")
                    
                }
            }

            // =================================
            // OPÇÃO 3 - LISTA DE ALUNOS
            // =================================

            senao se (opcao == 3)
            {
            	
                escreva("\n====================================\n")
                escreva("CADASTRO GERAL DE ALUNOS\n")
                escreva("====================================\n")

                escreva("\nMATEMÁTICA\n")

                para (i = 0; i < 10; i++)
                {
                	
                    escreva(i + 1, " - ", alunos[i], "\n")
                    
                }

                escreva("\nLÍNGUA PORTUGUESA\n")

                para (i = 10; i < 20; i++)
                {
                	
                    escreva(i + 1, " - ", alunos[i], "\n")
                    
                }

                escreva("\nLÍNGUA INGLESA\n")

                para (i = 20; i < 30; i++)
                {
                	
                    escreva(i + 1, " - ", alunos[i], "\n")
                    
                }

                escreva("\nGEOGRAFIA\n")

                para (i = 30; i < 40; i++)
                {
                	
                    escreva(i + 1, " - ", alunos[i], "\n")
                    
                }

                escreva("\nTotal de alunos: 40\n")
                escreva("Total de disciplinas: 4\n")
            }

            // =================================
            // OPÇÃO 0 - SAIR
            // =================================

            senao se (opcao == 0)
            {
            	
                escreva("\nEncerrando o sistema escolar...\n")
                pare
                
            }

            senao
            {
            	
                escreva("\nOpção inválida!\n")
                
            }
        }
    }
}
/* $$$ Portugol Studio $$$ 
 * 
 * Esta seção do arquivo guarda informações do Portugol Studio.
 * Você pode apagá-la se estiver utilizando outro editor.
 * 
 * @POSICAO-CURSOR = 26864; 
 * @PONTOS-DE-PARADA = ;
 * @SIMBOLOS-INSPECIONADOS = ;
 * @FILTRO-ARVORE-TIPOS-DE-DADO = inteiro, real, logico, cadeia, caracter, vazio;
 * @FILTRO-ARVORE-TIPOS-DE-SIMBOLO = variavel, vetor, matriz, funcao;
 */