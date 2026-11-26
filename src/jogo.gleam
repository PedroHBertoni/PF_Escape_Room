import ambiente.{
  type Ambiente,
  atualizar_objeto,
  buscar_objeto,
  explorar_ambiente,
}

import fase.{
  type Fase,
  DadosFase1,
  DadosFase2,
  DadosFase3,
  atualizar_ambiente,
  buscar_ambiente,
  concluir_fase,
  gastar_tempo,
}

import jogador.{
  type Jogador,
  gastar_obj,
  mudar_local,
  possui_obj,
  reset_progresso,
}

import objeto.{
  type Objeto,
  Coletado,
  Coletavel,
  DesbloqueiaAmbiente,
  Disponivel,
  Indisponivel,
  Interagivel,
  Quebrado,
  RequerItem,
  Reutilizavel,
  atualizar_estado,
  consertar,
  interagir,
}

// 
// menus.gleam
//
pub type MainMenu {
  Explorar
  Inventario
  Pistas
  Mover(destino: String)
  Interagir(nome_obj: String)
  Sair
  
  SintonizarRadio(frequencia: Int)

  AbrirGaveta(codigo: String)
}

// Resultado de uma opcao do menu
pub type ResultadoMenu {
  Mostrar(mensagem: String)
  Encerrar
}

// Apresenta o menu
pub fn display_main_menu(jogo: Jogo) {
  io.println("\n--- MENU PRINCIPAL ---")
  io.println("m1(): Explorar ambiente")
  io.println("m2(): Consultar inventário")
  io.println("m3(): Consultar pistas")
  io.println("m4(destino): Mover para outro ambiente")
  io.println("m5(objeto): Interagir com objeto")

  case radio_pronto_para_sintonizar(jogo) {
    True -> io.println("p1(frequencia): Sintonizar radio")
    False -> Nil
  }
  case gavetas_disponiveis(jogo) {
    True -> io.println("g1(codigo): Vasculhar uma gaveta")
    False -> Nil
  }

  io.println("exit(): Encerrar simulação")
}

// Seleciona as opcoes
pub fn m1() -> MainMenu { Explorar }
pub fn m2() -> MainMenu { Inventario }
pub fn m3() -> MainMenu { Pistas }
pub fn m4(destino: String) -> MainMenu { Mover(destino) }
pub fn m5(nome_obj: String) -> MainMenu { Interagir(nome_obj) }

pub fn p1(frequencia: Int) -> MainMenu { SintonizarRadio(frequencia) }
pub fn g1(codigo: String) -> MainMenu { AbrirGaveta(codigo) }

pub fn exit() -> MainMenu { Sair }

// Caso o jogo  ainda nao tenha encerrado, executa uma *opcao* do menu
pub fn executar_opcao(jogo: Jogo, opcao: MainMenu) -> Result(#(Jogo, ResultadoMenu), ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota ->
      case opcao {
        Sair -> Ok(#(jogo, Encerrar))
        _ -> Error(JogoEncerrado)
      }

    EmAndamento -> executar_opcao_em_andamento(jogo, opcao)
  }
}

// Executa a opcao do menu, auxiliar de executar_opcao()
fn executar_opcao_em_andamento(jogo: Jogo, opcao: MainMenu) -> Result(#(Jogo, ResultadoMenu), ErroJogo) {
  case opcao {
    Explorar -> {
      case explorar_atual(jogo) {
        Ok(texto) -> Ok(#(jogo, Mostrar(texto)))
        Error(erro) -> Error(erro)
      }
    }

    Inventario -> {
      let itens = jogo.jogador.inventario
      let texto = case itens {
        [] -> "Inventario vazio."
        _ -> "Inventario: " <> string.join(itens, ", ")
      }
      Ok(#(jogo, Mostrar(texto)))
    }

    Pistas -> {
      let pistas = jogo.jogador.pistas
      let texto = case pistas {
        [] -> "Nenhuma pista."
        _ -> "Pistas: " <> string.join(pistas, ", ")
      }
      Ok(#(jogo, Mostrar(texto)))
    }

    Mover(destino) -> {
      case mover_jogador(jogo, destino) {
        Ok(novo_jogo) -> {
          let mensagem = case novo_jogo.jogador.local == destino {
            True -> "Voce se deslocou para " <> destino <> "."
            False -> "O ambiente esta bloqueado! Voce nao conseguiu entrar."
          }
          finalizar_acao(novo_jogo, mensagem)
        }
        Error(erro) -> Error(erro)
      }
    }

    Interagir(nome_obj) -> {
      case interagir_objeto(jogo, nome_obj) {
        Error(erro) -> Error(erro)
        Ok(#(novo_jogo, resultado)) -> {
          let mensagem = descrever_resultado_interacao(resultado)
          finalizar_acao(novo_jogo, mensagem)
        }
      }
    }

    SintonizarRadio(frequencia) -> {
      case sintonizar_radio_jogo(jogo, frequencia) {
        Error(erro) -> Error(erro)
        Ok(#(novo_jogo, resultado)) -> {
          let mensagem = descrever_resultado_interacao(resultado)
          finalizar_acao(novo_jogo, mensagem)
        }
      }
    }

    AbrirGaveta(codigo) -> {
      case abrir_gaveta_jogo(jogo, codigo) {
        Error(erro) -> Error(erro)

        Ok(#(novo_jogo, resultado)) -> {
          let mensagem = descrever_resultado_interacao(resultado)
          finalizar_acao(novo_jogo, mensagem)
        }
      }
    }

    Sair -> Ok(#(jogo, Encerrar))
  }
}

// Retorna uma mensagem descritiva sobre os possíveis erros
pub fn descrever_erro(erro: ErroJogo) -> String {
  case erro {
    JogoEncerrado -> "A simulacao ja foi encerrada."
    FaseNaoEncontrada -> "A fase atual nao foi encontrada."
    FaseNaoConcluida -> "Voce ainda nao concluiu esta fase."
    AmbienteNaoEncontrado -> "Este ambiente nao existe."
    AmbienteInacessivel -> "Este ambiente esta bloqueado."
    SaidaNaoConectada -> "Nao existe uma passagem direta para esse ambiente."
    ObjetoNaoEncontrado -> "Este objeto nao foi encontrado aqui."
    ObjetoIndisponivel -> "Este objeto nao pode mais ser utilizado."
    FerramentaAusente(nome) -> case nome {
        "Luvas de Borracha" -> "Voce recebeu um choque leve ao tentar mexer no fax."
        _ -> "Esta faltando algo para realizar essa acao." }
    AmbienteInicialInvalido -> "O ambiente inicial da proxima fase esta indisponivel."
  }
}

// Retorna o *resultado* em uma mensagem
pub fn descrever_resultado_interacao(resultado: ResultadoInteracao) -> String {
  case resultado {
    InteracaoConcluida -> "Voce realizou a interacao com sucesso."
    InteracaoSemEfeito(motivo) -> motivo
    InteracaoComMensagem(mensagem) -> mensagem
    InteracaoComErro(erro) -> descrever_erro(erro)
  }
}

fn finalizar_acao(jogo: Jogo, mensagem: String) -> Result(#(Jogo, ResultadoMenu), ErroJogo) {
  case jogo.situacao {
    Derrota -> Ok(#(jogo, Mostrar("Seu tempo acabou... Tente novamente!")))
    Vitoria -> Ok(#(jogo, Mostrar("Parabens! Voce venceu o jogo!")))
    EmAndamento -> {
      case verificar_progresso(jogo) {
        Error(erro) -> Error(erro)
        Ok(#(novo_jogo, None)) -> Ok(#(novo_jogo, Mostrar(mensagem)))
        Ok(#(novo_jogo, Some(mensagem_progresso))) -> Ok(#(novo_jogo, Mostrar(mensagem <> "\n" <> mensagem_progresso)))
      }
    }
  }
}

// 
// jogo.gleam
// 
pub type Jogo {
  Jogo(
    jogador: Jogador,
    fases: List(Fase),
    fase_atual: Int,
    situacao: SituacaoJogo,
  )
}

pub type SituacaoJogo {
  EmAndamento
  Vitoria
  Derrota
}

pub type ErroJogo {
  JogoEncerrado
  FaseNaoEncontrada
  FaseNaoConcluida
  AmbienteNaoEncontrado
  AmbienteInacessivel
  SaidaNaoConectada
  ObjetoNaoEncontrado
  ObjetoIndisponivel
  FerramentaAusente(nome: String)
  AmbienteInicialInvalido
}

pub type ResultadoInteracao {
  InteracaoConcluida
  InteracaoSemEfeito(motivo: String)
  InteracaoComMensagem(mensagem: String)
  InteracaoComErro(erro: ErroJogo)
}

// Registra uma interacao com um novo estado de jogo, ou um erro
fn finalizar_interacao(resultado: Result(Jogo, ErroJogo)) -> Result(#(Jogo, ResultadoInteracao), ErroJogo) {
  case resultado {
    Ok(novo_jogo) -> Ok(#(novo_jogo, InteracaoConcluida))
    Error(erro) -> Error(erro)
  }
}

// Registra uma interacao com um jogo inalterado e uma mensagem, ou um erro
fn finalizar_interacao_com_mensagem(resultado: Result(Jogo, ErroJogo), mensagem: String) -> Result(#(Jogo, ResultadoInteracao), ErroJogo) {
  case resultado {
    Ok(novo_jogo) -> Ok(#(novo_jogo, InteracaoComMensagem(mensagem)))
    Error(erro) -> Error(erro)
  }
}

// Mostra as informacoes do Ambiente onde esta o jogador
pub fn explorar_atual(jogo: Jogo) -> Result(String, ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota -> Error(JogoEncerrado)
    EmAndamento -> {

  case obter_ambiente_atual(jogo) {
    Error(erro) -> Error(erro)
    Ok(ambiente) -> {

  case ambiente.acessivel {
    True -> Ok(ambiente.explorar_ambiente(ambiente))
    False -> Error(AmbienteInacessivel)

  }}}}}
}

// Define uma nova *situ* pro *jogo*
pub fn altera_situacao(jogo: Jogo, situ: SituacaoJogo) -> Jogo {
  Jogo(..jogo, situacao: situ)
}

// Retorna a fase atual do jogador no *jogo*, ou um erro
pub fn obter_fase_atual(jogo: Jogo) -> Result(Fase, ErroJogo) {
  case buscar_fase_lista(jogo.fases, jogo.fase_atual) {
    Ok(fase) -> Ok(fase)
    Error(Nil) -> Error(FaseNaoEncontrada)
  }
}

// Retorna o ambiente atual do jogador no *jogo*, ou um erro
pub fn obter_ambiente_atual(jogo: Jogo) -> Result(Ambiente, ErroJogo) {
  case obter_fase_atual(jogo) {
    Error(erro) -> Error(erro)
    Ok(fase) -> {

  case fase.buscar_ambiente(fase, jogo.jogador.local) {
    Ok(ambiente) -> Ok(ambiente)
    Error(Nil) -> Error(AmbienteNaoEncontrado)

  }}}
}

// Busca uma fase na lista de *fases* pelo *id*
fn buscar_fase_lista(fases: List(Fase), id: Int) -> Result(Fase, Nil) {
  case fases {
    [] -> Error(Nil)
    [prim, ..resto] ->
      case prim.id == id {
        True -> Ok(prim)
        False -> buscar_fase_lista(resto, id)
      }
  }
}

// Move o jogador para um novo ambiente, considerando todos erros de acesso
pub fn mover_jogador(jogo: Jogo, destino: String) -> Result(Jogo, ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota -> Error(JogoEncerrado)
    EmAndamento -> {

  case obter_fase_atual(jogo) {
    Error(erro) -> Error(erro)
    Ok(fase) -> {

  case obter_ambiente_atual(jogo) {
    Error(erro) -> Error(erro)
    Ok(ambiente_atual) -> {

  case contem_nome(ambiente_atual.saidas, destino) {
    False -> Error(SaidaNaoConectada)
    True -> {

  case fase.buscar_ambiente(fase, destino) {
    Error(Nil) -> Error(AmbienteNaoEncontrado)
    Ok(ambiente_destino) -> {

  case ambiente_destino.acessivel {
    False -> registrar_acao(jogo)
    True -> {
      let jogador_atualizado = jogador.mudar_local(jogo.jogador, destino)
      let jogo_atualizado = Jogo(..jogo, jogador: jogador_atualizado)
      registrar_acao(jogo_atualizado)

  }}}}}}}}}}}}
}

// auxiliar, verifica se em *lista* possui *nome*
fn contem_nome(lista: List(String), nome: String) -> Bool {
  case lista {
    [] -> False
    [prim, ..resto] ->
      case prim == nome {
        True -> True
        False -> contem_nome(resto, nome)
      }
  }
}

// Salva uma nova fase no jogo
fn salvar_fase_no_jogo(jogo: Jogo, nova_fase: Fase) -> Jogo {
  let novas_fases = list.map(jogo.fases,
    fn(fase) {
      case fase.id == nova_fase.id {
        True -> nova_fase
        False -> fase
      }
    },
  )

  Jogo(..jogo, fases: novas_fases)
}

// Registra uma interacao alterando o estado do jogo, ou retorna um erro
fn salvar_interacao(jogo: Jogo, fase_atual: Fase, ambiente_atual: ambiente.Ambiente, novo_objeto: Objeto, novo_jogador: Jogador, ambiente_desbloquear: Option(String)) -> Result(Jogo, ErroJogo) {
  case ambiente.atualizar_objeto(ambiente_atual, novo_objeto) {
    Error(Nil) -> Error(ObjetoNaoEncontrado)
    Ok(novo_ambiente) -> {

  case fase.atualizar_ambiente(fase_atual, novo_ambiente) {
    Error(Nil) -> Error(AmbienteNaoEncontrado)
    Ok(nova_fase) -> {

      let jogo_atualizado = salvar_fase_no_jogo(jogo, nova_fase)
      let jogo_atualizado = Jogo(..jogo_atualizado, jogador: novo_jogador)
      let jogo_atualizado = case ambiente_desbloquear {
        None -> Ok(jogo_atualizado)
        Some(nome) -> desbloquear_ambiente(jogo_atualizado, nome)
        }
        case jogo_atualizado {
          Error(erro) -> Error(erro)
          Ok(novo_jogo) -> registrar_acao(novo_jogo)
        }
        
  }}}}
}


// Realiza a interacao de um objeto com o jogador, ou retorna um erro
pub fn interagir_objeto(jogo: Jogo, nome_obj: String) -> Result(#(Jogo, ResultadoInteracao), ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota -> Error(JogoEncerrado)
    EmAndamento -> {

  case obter_fase_atual(jogo) {
    Error(erro) -> Error(erro)
    Ok(fase_atual) -> {

  case fase.buscar_ambiente(fase_atual, jogo.jogador.local) {
    Error(Nil) -> Error(AmbienteNaoEncontrado)
    Ok(ambiente_atual) -> {

  case ambiente.buscar_objeto(ambiente_atual, nome_obj) {
    Error(Nil) -> Error(ObjetoNaoEncontrado)
    Ok(obj) -> {

  case ambiente_atual.acessivel {
    False -> Error(AmbienteInacessivel)
    True -> case obj.estado {
      Coletavel -> {
        let novo_jogador = objeto.interagir(obj, jogo.jogador)
        let novo_objeto = objeto.atualizar_estado(obj, Coletado)
        finalizar_interacao(salvar_interacao(jogo, fase_atual, ambiente_atual, novo_objeto, novo_jogador, None))
      }

      Disponivel -> {
        let novo_jogador = objeto.interagir(obj, jogo.jogador)
        let novo_objeto = objeto.atualizar_estado(obj, Indisponivel)
        finalizar_interacao(salvar_interacao(jogo, fase_atual, ambiente_atual, novo_objeto, novo_jogador, None))
      }

      Quebrado(ferramenta, _) -> {
        case jogador.possui_obj(jogo.jogador, ferramenta) {
          False -> registrar_falha_interacao(jogo, FerramentaAusente(ferramenta))
          True -> {
            let novo_objeto = consertar(obj, jogo.jogador)
            let novo_jogador = jogador.gastar_obj(jogo.jogador, ferramenta)
            finalizar_interacao(salvar_interacao(jogo, fase_atual, ambiente_atual, novo_objeto, novo_jogador, None))
          }
        }
      }

      RequerItem(item, novo_estado) -> {
        case jogador.possui_obj(jogo.jogador, item) {
          False -> registrar_falha_interacao(jogo, FerramentaAusente(item))
          True -> {
            let novo_jogador = jogador.gastar_obj(objeto.interagir(obj, jogo.jogador), item)
            let novo_objeto = objeto.atualizar_estado(obj, novo_estado)
            finalizar_interacao(salvar_interacao(jogo, fase_atual, ambiente_atual, novo_objeto, novo_jogador, None))
          }
        }
      }

      DesbloqueiaAmbiente(item, ambiente, novo_estado) -> {
        case jogador.possui_obj(jogo.jogador, item) {
          False -> registrar_falha_interacao(jogo, FerramentaAusente(item))
          True -> {
            let novo_jogador = jogador.gastar_obj(objeto.interagir(obj, jogo.jogador), item)
            let novo_objeto = objeto.atualizar_estado(obj, novo_estado)
            finalizar_interacao(salvar_interacao(jogo, fase_atual, ambiente_atual, novo_objeto, novo_jogador, Some(ambiente)))
          }
        }
      }

      Interagivel(mensagem) -> {
      let novo_jogador = objeto.interagir(obj, jogo.jogador)
      let novo_objeto = objeto.atualizar_estado(obj, Indisponivel)
      finalizar_interacao_com_mensagem(salvar_interacao(jogo, fase_atual, ambiente_atual, novo_objeto, novo_jogador, None), mensagem)
      }

      Reutilizavel -> {
        case direcao_da_alavanca(fase_atual, nome_obj) {
          Ok(direcao) -> acionar_alavanca(jogo, fase_atual, obj, direcao)

          Error(Nil) -> {
            case nome_obj {
              "Gavetas" -> Ok(#(jogo, InteracaoSemEfeito("Informe o codigo da gaveta utilizando g1(codigo).")))
              _ -> {
                let novo_jogador = objeto.interagir(obj, jogo.jogador)
                finalizar_interacao(salvar_interacao(jogo, fase_atual, ambiente_atual, obj, novo_jogador, None))
              }
            }
          }
        }
      }

      Indisponivel -> Error(ObjetoIndisponivel)
      Coletado -> Error(ObjetoIndisponivel)

  }}}}}}}}}}
}

fn direcao_da_alavanca(fase_atual: Fase, nome_obj: String) -> Result(bifurcacao.Direcao, Nil) {
  case fase_atual.id {
    1 -> fase1.direcao_da_alavanca(nome_obj)
    3 -> fase3.direcao_da_alavanca(nome_obj)
    _ -> Error(Nil)
  }
}

// Troca a acessibilidade de um ambiente para *novo_estado*, ou retorna um erro
fn alterar_acessibilidade(jogo: Jogo, nome_ambiente: String, novo_estado: Bool) -> Result(Jogo, ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota -> Error(JogoEncerrado)
    EmAndamento -> {

  case obter_fase_atual(jogo) {
    Error(erro) -> Error(erro)
    Ok(fase_atual) -> {

  case fase.buscar_ambiente(fase_atual, nome_ambiente) {
    Error(Nil) -> Error(AmbienteNaoEncontrado)
    Ok(ambiente) -> {

    let novo_ambiente = Ambiente(..ambiente, acessivel: novo_estado)
    case fase.atualizar_ambiente(fase_atual, novo_ambiente) {
      Error(Nil) -> Error(AmbienteNaoEncontrado)
      Ok(nova_fase) -> Ok(salvar_fase_no_jogo(jogo, nova_fase))

  }}}}}}}
}

pub fn desbloquear_ambiente(jogo: Jogo, nome: String) -> Result(Jogo, ErroJogo) {alterar_acessibilidade(jogo, nome, True)}
pub fn bloquear_ambiente(jogo: Jogo, nome: String) -> Result(Jogo, ErroJogo) {   alterar_acessibilidade(jogo, nome, False)}

// Diminui o tempo da fase atual em 1, ou retorna um erro
fn gastar_tempo_atual(jogo: Jogo, quantidade: Int) -> Result(Jogo, ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota -> Error(JogoEncerrado)
    EmAndamento -> {

  case obter_fase_atual(jogo) {
    Error(erro) -> Error(erro)
    Ok(fase_atual) -> {
      let nova_fase = descontar_tempo(fase_atual, quantidade)
      Ok(salvar_fase_no_jogo(jogo, nova_fase))
      }

  }}}
}

fn descontar_tempo(fase_atual: Fase, quantidade: Int) -> Fase {
  case quantidade > 0 {
    True -> descontar_tempo(fase.gastar_tempo(fase_atual), quantidade - 1)
    False -> fase_atual
  }
}

// Verifica se a fase atual foi concluida, alterando sua conclusao
pub fn concluir_fase_atual(jogo: Jogo) -> Result(Jogo, ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota -> Error(JogoEncerrado)
    EmAndamento -> {

    case obter_fase_atual(jogo) {
      Error(erro) -> Error(erro)
      Ok(fase_atual) -> {

    case verificar_conclusao(fase_atual, jogo.jogador) {
      False -> Error(FaseNaoConcluida)
      True -> {
        let nova_fase = fase.concluir_fase(fase_atual)
        Ok(salvar_fase_no_jogo(jogo, nova_fase))
        }
          
  }}}}}
}

// Encontra a proxima fase do *jogo*, ou retorna um erro
fn buscar_proxima_fase(fases: List(Fase), id_atual: Int) -> Result(Fase, Nil) {
  case fases {
    [] -> Error(Nil)
    [prim, ..resto] ->
      case prim.id == id_atual {
        True -> {
          case resto {
            [] -> Error(Nil)
            [proxima, ..] -> Ok(proxima)
          }
        }

        False -> buscar_proxima_fase(resto, id_atual)
      }
  }
}

// Avanca para a proxima fase do *jogo*, ou retorna um erro
pub fn avancar_fase(jogo: Jogo) -> Result(Jogo, ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota -> Error(JogoEncerrado)
    EmAndamento -> {

    case obter_fase_atual(jogo) {
      Error(erro) -> Error(erro)
      Ok(fase_atual) -> {

    case fase_atual.concluida {
      False -> Error(FaseNaoConcluida)
      True -> {

    case buscar_proxima_fase(jogo.fases, fase_atual.id) {
      Error(Nil) -> Ok(altera_situacao(jogo, Vitoria))
      Ok(proxima_fase) -> {

    case fase.buscar_ambiente(proxima_fase, proxima_fase.ambiente_inicial) {
      Error(Nil) -> Error(AmbienteInicialInvalido)
      Ok(ambiente_inicial) -> {

    case ambiente_inicial.acessivel {
      False -> Error(AmbienteInicialInvalido)
      True -> {
        let jogador_limpo = jogador.reset_progresso(jogo.jogador)
        let novo_jogador = jogador.mudar_local(jogador_limpo, proxima_fase.ambiente_inicial)
        Ok(Jogo(..jogo, jogador: novo_jogador, fase_atual: proxima_fase.id))
        }
           
  }}}}}}}}}}}
}

// Registra uma acao do jogador, gastando 1 do tempo e verificando a conclusao
fn registrar_acao(jogo: Jogo) -> Result(Jogo, ErroJogo) {
  registrar_acao_com_custo(jogo, 1)
}

// Registra uma acao do jogador, alterando o tempo e verificando a conclusao
fn registrar_acao_com_custo(jogo: Jogo, custo: Int) -> Result(Jogo, ErroJogo) {
  case gastar_tempo_atual(jogo, custo) {
    Error(erro) -> Error(erro)
    Ok(novo_jogo) -> {

  case obter_fase_atual(novo_jogo) {
    Error(erro) -> Error(erro)
    Ok(fase_atual) -> {

  case verificar_conclusao(fase_atual, novo_jogo.jogador) {
    True -> {
      let fase_concluida = fase.concluir_fase(fase_atual)
      Ok(salvar_fase_no_jogo(novo_jogo, fase_concluida))
      }
    False -> {
      case fase_atual.tempo <= 0 {
        True -> Ok(altera_situacao(novo_jogo, Derrota))
        False -> Ok(novo_jogo)
        }
      }

  }}}}}
}

// Verifica a condicao de conclusao de uma *fase_atual*
fn verificar_conclusao(fase_atual: Fase, jogador: Jogador) -> Bool {
  case fase_atual.id, fase_atual.dados {
    1, fase.DadosFase1(estado) -> estado.estacao_atual == "Salvador"
    2, fase.DadosFase2 ->
      case fase.buscar_ambiente(fase_atual, "Escombros") {
        Ok(ambiente) -> ambiente.acessivel
        Error(Nil) -> False
      }
    3, fase.DadosFase3(estado) -> estado.bifurcacao_atual == 6
    _, _ -> False
  }
}

// Registra uma interacao com um erro, sem alterar o jogo
fn registrar_falha_interacao(jogo: Jogo, falha: ErroJogo) -> Result(#(Jogo, ResultadoInteracao), ErroJogo) {
  case registrar_acao(jogo) {
    Error(erro) -> Error(erro)
    Ok(novo_jogo) -> Ok(#(novo_jogo, InteracaoComErro(falha)))
  }
}

// Retorna um jogo na mesma fase, ou uma mensagem atualizando fases, ou um erro
fn verificar_progresso(jogo: Jogo) -> Result(#(Jogo, Option(String)), ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota -> Error(JogoEncerrado)
    EmAndamento -> {
    
  case obter_fase_atual(jogo) {
    Error(erro) -> Error(erro)
    Ok(fase) -> {

  case fase.concluida {
    False -> Ok(#(jogo, None))
    True -> {

  case avancar_fase(jogo) {
    Error(erro) -> Error(erro)
    Ok(novo_jogo) -> {

  case novo_jogo.situacao {
    Vitoria -> Ok(#(novo_jogo, Some("Obrigado pelo resgate, condutora!")))
    _ -> Ok(#(novo_jogo, Some("Avancando para a proxima fase...")))
   
  }}}}}}}}}
}

// Verifica se o radio esta sintonizavel para o menu.gleam
fn radio_pronto_para_sintonizar(jogo: Jogo) -> Bool {
  case jogo.situacao {
    Vitoria | Derrota -> False
    EmAndamento -> {

    case jogo.fase_atual == 1 && jogo.jogador.local == "Painel de Locomocao" {
      False -> False
      True -> {
    
    case obter_ambiente_atual(jogo) {
      Error(_) -> False
      Ok(ambiente) -> {

    case ambiente.buscar_objeto(ambiente, "Radio") {
      Error(_) -> False
      Ok(radio) -> {

    case radio.estado {
      Reutilizavel -> True
      _ -> False
                      
  }}}}}}}}}
}


/// Retorna a mecanica especifica da fase1.gleam na chamada de um *jogo*
pub fn sintonizar_radio_jogo(jogo: Jogo, frequencia: Int) -> Result(#(Jogo, ResultadoInteracao), ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota -> Error(JogoEncerrado)
    EmAndamento -> {

  case obter_fase_atual(jogo) {
    Error(erro) -> Error(erro)
    Ok(fase_atual) -> {

  case fase_atual.dados {
    fase.DadosFase1(_) -> {
      case obter_ambiente_atual(jogo) {
        Error(erro) -> Error(erro)
        Ok(ambiente) -> {
          
      case ambiente.acessivel {
        False -> Error(AmbienteInacessivel)
        True -> {

      case ambiente.buscar_objeto(ambiente, "Radio") {
        Error(Nil) -> Error(ObjetoNaoEncontrado)
        Ok(radio) -> {

      case radio.estado {
        Reutilizavel -> {
          let mensagem = fase1.sintonizar_radio(frequencia)
          case registrar_acao(jogo) {
            Error(erro) -> Error(erro)
            Ok(novo_jogo) -> Ok(#(novo_jogo, InteracaoComMensagem(mensagem)))
          }
        }
        _ -> Error(ObjetoIndisponivel)
                          
      }}}}}}}}

    _ -> Error(ObjetoIndisponivel)
    }
    
  }}}}
}

fn acionar_alavanca(jogo: Jogo, fase_atual: Fase, obj: Objeto, direcao: bifurcacao.Direcao) -> Result(#(Jogo, ResultadoInteracao), ErroJogo) {
  case fase_atual.dados {
    fase.DadosFase1(estado) -> {
      let jogo_interacao = Jogo(..jogo, jogador: objeto.interagir(obj, jogo.jogador))

      case fase1.escolher_direcao(estado, direcao) {

        fase1.RotaCorreta(novo_estado, mensagem) -> {
          let nova_fase = Fase(..fase_atual, dados: fase.DadosFase1(novo_estado))
          let jogo_atualizado = salvar_fase_no_jogo(jogo_interacao, nova_fase)
          case registrar_acao_com_custo(jogo_atualizado, 1) {
            Error(erro) -> Error(erro)
            Ok(novo_jogo) -> Ok(#(novo_jogo, InteracaoComMensagem(mensagem)))
          }
        }

        fase1.RotaAlagada(mensagem) -> {
          case registrar_acao_com_custo(jogo_interacao, 3) {
            Error(erro) -> Error(erro)
            Ok(novo_jogo) -> Ok(#(novo_jogo, InteracaoComMensagem(mensagem)))
          }
        }

        fase1.RotaIncorreta(novo_estado, mensagem) -> {
          let nova_fase = Fase(..fase_atual, dados: fase.DadosFase1(novo_estado))
          let jogo_atualizado = salvar_fase_no_jogo(jogo_interacao, nova_fase)
          let jogo_derrotado = altera_situacao(jogo_atualizado, Derrota)
          Ok(#(jogo_derrotado, InteracaoComMensagem(mensagem)))
        }

        fase1.RotaNaoMapeada(mensagem) ->
          Ok(#(jogo, InteracaoSemEfeito(mensagem)))
      }
    }

  
    fase.DadosFase3(estado) -> {
      let jogo_interacao = Jogo(..jogo, jogador: objeto.interagir(obj, jogo.jogador))

      case fase3.escolher_direcao(estado, direcao) {
        fase3.RotaCorreta(novo_estado, mensagem) -> {
          let nova_fase = Fase(..fase_atual, dados: fase.DadosFase3(novo_estado))
          let jogo_atualizado = salvar_fase_no_jogo(jogo_interacao, nova_fase)

          case registrar_acao(jogo_atualizado) {
            Error(erro) -> Error(erro)
            Ok(novo_jogo) -> Ok(#(novo_jogo, InteracaoComMensagem(mensagem)))
          }
        }

        fase3.RotaIncorreta(mensagem) -> {
          case registrar_acao(jogo_interacao) {
            Error(erro) -> Error(erro)
            Ok(novo_jogo) -> Ok(#(novo_jogo, InteracaoComMensagem(mensagem)))
          }
        }

        fase3.RotaNaoMapeada(mensagem) -> Ok(#(jogo, InteracaoSemEfeito(mensagem)))
      }
    }

    _ -> Error(ObjetoIndisponivel)
  }
}

// Verifica se as gavetas estão vasculháveis
fn gavetas_disponiveis(jogo: Jogo) -> Bool {
  case jogo.situacao {
    Vitoria | Derrota -> False
    EmAndamento -> jogo.fase_atual == 2 && jogo.jogador.local == "Sala dos Funcionarios"
  }
}

/// Executa a mecanica das gavetas da Fase 2 dentro do jogo.
fn abrir_gaveta_jogo(jogo: Jogo, codigo: String) -> Result(#(Jogo, ResultadoInteracao), ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota -> Error(JogoEncerrado)
    EmAndamento -> {

    case obter_fase_atual(jogo) {
      Error(erro) -> Error(erro)
      Ok(fase_atual) -> {

    case fase_atual.dados {
      fase.DadosFase2 -> {
        case obter_ambiente_atual(jogo) {
          Error(erro) -> Error(erro)
          Ok(ambiente) -> {

        case ambiente.acessivel {
          False -> Error(AmbienteInacessivel)
          True -> {
            
        case ambiente.buscar_objeto(ambiente, "Gavetas") {
          Error(Nil) -> Error(ObjetoNaoEncontrado)
          Ok(gavetas) -> {

        case gavetas.estado {
          Reutilizavel -> {
            let #(novo_jogador, mensagem) = fase2.abrir_gaveta(codigo, jogo.jogador)
            let jogo_atualizado = Jogo(..jogo, jogador: novo_jogador)

            case registrar_acao(jogo_atualizado) {
              Error(erro) -> Error(erro)
              Ok(novo_jogo) -> Ok(#(novo_jogo, InteracaoComMensagem(mensagem)))
              }
            }

          _ -> Error(ObjetoIndisponivel)
                          
        }}}}}}}}

        _ -> Error(ObjetoNaoEncontrado)
          
  }}}}}
}