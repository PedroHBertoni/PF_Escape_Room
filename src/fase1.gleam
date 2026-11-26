//// Modulo responsavel pelos objetos, ambientes e estado inicial da Fase 1
import ambiente
import bifurcacao
import fase
import jogador
import objeto
import gleam/string

pub type ResultadoAlavanca {
  RotaCorreta(estado: fase.EstadoFase1, mensagem: String)
  RotaAlagada(mensagem: String)
  RotaIncorreta(estado: fase.EstadoFase1, mensagem: String)
  RotaNaoMapeada(mensagem: String)
}

pub fn nome_alavanca(direcao: bifurcacao.Direcao) -> String {
  case direcao {
    bifurcacao.Esquerda -> "Alavanca Esquerda"
    bifurcacao.Frente -> "Alavanca Frente"
    bifurcacao.Direita -> "Alavanca Direita"
  }
}

pub fn direcao_da_alavanca(nome: String) -> Result(bifurcacao.Direcao, Nil) {
  case nome {
    "Alavanca Esquerda" -> Ok(bifurcacao.Esquerda)
    "Alavanca Frente" -> Ok(bifurcacao.Frente)
    "Alavanca Direita" -> Ok(bifurcacao.Direita)
    _ -> Error(Nil)
  }
}

/// Cria objetos coletaveis que adicionam o proprio nome ao inventario
pub fn item_coletavel(nome: String, descricao: String) -> objeto.Objeto {
  objeto.Objeto(
    nome: nome,
    descricao: descricao,
    interacao: objeto.acao_coletar(nome),
    estado: objeto.Coletavel,
  )
}

/// Cria objetos cuja interacao apresenta uma mensagem e nao altera o jogador
pub fn objeto_informativo(nome: String, descricao: String, mensagem: String) -> objeto.Objeto {
  objeto.Objeto(
    nome: nome,
    descricao: descricao,
    interacao: fn(jogador) { jogador },
    estado: objeto.Interagivel(mensagem),
  )
}

// ----------------- Cadastro das bifurcacoes -----------------

fn criar_placa(direcao: bifurcacao.Direcao, estacao: String, tipo: bifurcacao.TipoRota) -> bifurcacao.Placa {
  bifurcacao.Placa(direcao: direcao, estacao: estacao, tipo: tipo)
}

fn bifurcacao_1() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 1,
    placas: [
      criar_placa(bifurcacao.Esquerda, "Maria do Ingá", bifurcacao.Segura),
      criar_placa(bifurcacao.Direita, "Maringá", bifurcacao.SemSaida),
    ],
  )
}

fn bifurcacao_2() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 2,
    placas: [
      criar_placa(bifurcacao.Esquerda, "Bosque 1", bifurcacao.SemSaida),
      criar_placa(bifurcacao.Frente, "Trilho alagado", bifurcacao.Alagada),
      criar_placa(bifurcacao.Direita, "Bosque 3", bifurcacao.Segura),
    ],
  )
}

fn bifurcacao_3() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 3,
    placas: [
      criar_placa(bifurcacao.Frente, "Trilho alagado", bifurcacao.Alagada),
      criar_placa(bifurcacao.Direita, "Nova Jersey", bifurcacao.Segura),
    ],
  )
}

fn bifurcacao_4() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 4,
    placas: [
      criar_placa(bifurcacao.Esquerda, "Zona 07", bifurcacao.SemSaida),
      criar_placa(bifurcacao.Frente, "Salvador", bifurcacao.Segura),
      criar_placa(bifurcacao.Direita, "Florentina", bifurcacao.SemSaida),
    ],
  )
}

pub fn criar_bifurcacoes() -> List(bifurcacao.Bifurcacao) {
  [bifurcacao_1(), bifurcacao_2(), bifurcacao_3(), bifurcacao_4()]
}

/// Procura uma bifurcacao pelo seu numero
fn encontrar_bifurcacao(bifurcacoes: List(bifurcacao.Bifurcacao), numero: Int) -> Result(bifurcacao.Bifurcacao, Nil) {
  case bifurcacoes {
    [] -> Error(Nil)
    [atual, ..restantes] -> case atual.numero == numero {
      True -> Ok(atual)
      False -> encontrar_bifurcacao(restantes, numero)
    }
  }
}

/// Procura uma placa correspondente a direcao escolhida
fn encontrar_placa(placas: List(bifurcacao.Placa), direcao: bifurcacao.Direcao) -> Result(bifurcacao.Placa, Nil) {
  case placas {
    [] -> Error(Nil)
    [atual, ..restantes] -> case atual.direcao == direcao {
      True -> Ok(atual)
      False -> encontrar_placa(restantes, direcao)
    }
  }
}


// ----------------- Painel de Locomocao -----------------

/// Para consertar o radio, primeiro tenha a chave de fenda e depois a bateria
/// Depois de reparado, fica reutilizavel para receber frequencias (final desse arquivo)
pub fn radio() -> objeto.Objeto {
  objeto.Objeto(
    nome: "Radio",
    descricao: "O radio da locomotiva esta danificado na parte interna da bateria, e nao consegue sintonizar estacoes.",
    interacao: fn(jogador) { jogador },
    estado: objeto.Quebrado(
      "Chave de Fenda",
      objeto.Quebrado("Bateria", objeto.Reutilizavel),
    ),
  )
}

/// Mecanica especifica do radio. Processa uma frequencia informada sem armazena-la no Jogador
pub fn sintonizar_radio(frequencia: Int) -> String {
  case frequencia {
    122 -> "125 g de manteiga sem sal em temperatura ambiente, 100 g de acucar mascavo, 1 ovo, ..."
    144 -> "CONDUTORA! VOCÊ ESTÁ AÍ? \nPoxa… caso esteja escutando, nao se esqueca, voce tem que ir logo chegar na estacao Salvador, lembre-se\nde nunca pegar uma bifurcacao para frente a nao ser a de Salvador, elas estao alagadas, voce terá que\nvoltar caso pegue alguma delas, entao primeiro se dirija a Maria do Ingá, e depois… o mapa ta meio\nborrado mas é só seguir pela direita que voce chega lá."
    110 -> "Sinto muito amor, mas nao pode ser/ Moro em Jacana, se eu perder esse trem/ Que sai agora as 11 horas, so amanha de manha/ ..."
    _ -> "Tssssssssssssssssssssssssss. (Sons de chiado)"
  }
}

/// Para consertar, a esquerda exige um pedaco de cano, a direita exige um martelo
/// Depois de reparado, pode ser puxada nas bifurcacoes
pub fn alavanca(direcao: bifurcacao.Direcao) -> objeto.Objeto {
  let nome = nome_alavanca(direcao)

  let descricao = case direcao {
    bifurcacao.Esquerda -> "Ha apenas um espaco vazio onde deveria estar a alavanca esquerda."
    bifurcacao.Frente -> "A alavanca da frente esta firme e pronta para ser utilizada."
    bifurcacao.Direita -> "A base da alavanca direita esta frouxa e impede sua utilizacao."
  }

  let estado = case direcao {
    bifurcacao.Esquerda -> objeto.Quebrado("Pedaco de Cano", objeto.Reutilizavel)
    bifurcacao.Frente -> objeto.Reutilizavel
    bifurcacao.Direita -> objeto.Quebrado("Martelo", objeto.Reutilizavel)
  }

  objeto.Objeto(
    nome: nome,
    descricao: descricao,
    interacao: fn(jogador) { jogador },
    estado: estado,
  )
}

/// Consulta a placa escolhida e determina o resultado da rota
pub fn escolher_direcao(estado: fase.EstadoFase1, direcao: bifurcacao.Direcao) -> ResultadoAlavanca {
  let bifurcacoes = criar_bifurcacoes()

  case encontrar_bifurcacao(bifurcacoes, estado.bifurcacao_atual) {
    Error(Nil) -> RotaNaoMapeada("Nao existe uma bifurcacao cadastrada para essa posicao.")

    Ok(bifurcacao_atual) ->
      case encontrar_placa(bifurcacao_atual.placas, direcao) {
        Error(Nil) -> RotaNaoMapeada("Nao existe uma placa nessa direcao.")
        Ok(placa) ->
          case placa.tipo {
            bifurcacao.Segura -> {
              let novo_estado = fase.EstadoFase1(..estado, bifurcacao_atual: estado.bifurcacao_atual + 1, estacao_atual: placa.estacao)
              RotaCorreta(novo_estado, "Voce chegou a estacao " <> placa.estacao <> ".")
            }

            bifurcacao.Alagada ->
              RotaAlagada("O trilho para " <> placa.estacao <> " estava alagado! Voce precisou retornar a bifurcacao.")

            bifurcacao.SemSaida -> {
              let novo_estado = fase.EstadoFase1(..estado, estacao_atual: placa.estacao)
              RotaIncorreta(novo_estado, "Voce seguiu para " <> placa.estacao <> ", uma estacao aos escombros e sem saida...")
            }
          }
      }
  }
}

// ----------------- Armario -----------------
pub fn martelo() -> objeto.Objeto {
  item_coletavel("Martelo", "Um martelo de base firme, com a logo da sua corporacao.")
}

pub fn chave_de_fenda() -> objeto.Objeto {
  item_coletavel("Chave de Fenda", "Uma chave de fenda personalizada com as cores da corporacao.")
}

/// A caderneta registra as tres frequencias como uma unica pista.
pub fn caderneta() -> objeto.Objeto {
  let mensagem = "Anotei pra nao esquecer, 122Hz (descansar), 144Hz(importante) e 110Hz(musicas)."
  let pista = "Frequencias de radio: 122Hz, 144Hz e 110Hz"

  objeto.Objeto(
    nome: "Caderneta",
    descricao: "Uma caderneta aberta contem tres numeros acompanhados da unidade Hz.",
    interacao: objeto.acao_ler_mensagem(pista),
    estado: objeto.Interagivel(mensagem),
  )
}

pub fn estojo() -> objeto.Objeto {
  objeto_informativo("Estojo", "Um estojo fechado esta sobre uma das gavetas.", "Em um dos bolsos ha muitas canetas; no outro, muitas canetinhas e lapis de cores.")
}

pub fn desenhos() -> objeto.Objeto {
  objeto_informativo("Desenhos", "Alguns desenhos coloridos estao espalhados pelo armario.", "Um desenho principal, com tracos infantis, mostra uma mulher com uma filha no colo.")
}

pub fn regulamento() -> objeto.Objeto {
  objeto_informativo("Regulamento", "Um regulamento da locomotiva esta guardado no armario.", "O regulamento explica que cada alavanca controla uma direcao dos trilhos: esquerda, frente ou direita.",)
}

// ----------------- Escombros -----------------
pub fn pedaco_de_cano() -> objeto.Objeto {
  item_coletavel("Pedaco de Cano", "Um pedaco de cano esta caido entre os escombros. Voce se preocupa de onde ele saiu, mas tenta nao pensar muito nisso.")
}

pub fn bateria() -> objeto.Objeto {
  item_coletavel("Bateria", "Uma bateria, ela esta meio rachada, mas parece funcional.")
}

pub fn placa_de_metal() -> objeto.Objeto {
  objeto_informativo("Placa de Metal", "Uma placa de metal parece estar tampando alguma coisa util.", "Voce levanta a placa, mas encontra apenas pedras e poeira embaixo dela.")
}

/// Instanciacao de 3 blocos de pedra
pub fn bloco_de_pedra(numero: Int) -> objeto.Objeto {
  let descricao = case numero {
    3 -> "Um bloco de pedra, parece muito com o Bloco de Pedra 2."
    _ -> "Um bloco de pedra esta entre os escombros."
  }
  objeto_informativo("Bloco de Pedra " <> string.from_int(numero), descricao, "Voce examina o bloco de pedra. O que esperava encontrar ao investigar uma pedra?")
}

// ----------------- Criacao Ambientes -----------------
pub fn painel_de_locomocao() -> ambiente.Ambiente {
  ambiente.Ambiente(
    nome: "Painel de Locomocao",
    descricao: "Nesse local pode-se decidir para qual direcao dos trilhos seguir adiante.",
    objetos: [
      radio(),
      alavanca(bifurcacao.Esquerda),
      alavanca(bifurcacao.Frente),
      alavanca(bifurcacao.Direita),
    ],
    saidas: ["Armario", "Escombros"],
    acessivel: True,
  )
}

pub fn armario() -> ambiente.Ambiente {
  ambiente.Ambiente(
    nome: "Armario",
    descricao: "Com as portas do armario abertas, vasculhe bem, mas cuidado com o tempo restante.",
    objetos: [
      martelo(),
      chave_de_fenda(),
      caderneta(),
      estojo(),
      desenhos(),
      regulamento(),
    ],
    saidas: ["Painel de Locomocao", "Escombros"],
    acessivel: True,
  )
}

pub fn escombros() -> ambiente.Ambiente {
  ambiente.Ambiente(
    nome: "Escombros",
    descricao: "Apesar de ser um monte de entulho, e interessante vasculhar bem.",
    objetos: [
      pedaco_de_cano(),
      bateria(),
      placa_de_metal(),
      bloco_de_pedra(1),
      bloco_de_pedra(2),
      bloco_de_pedra(3),
    ],
    saidas: ["Painel de Locomocao", "Armario"],
    acessivel: True,
  )
}

pub fn criar_ambientes() -> List(ambiente.Ambiente) {
  [painel_de_locomocao(), armario(), escombros()]
}


// ----------------- Criacao Fase -----------------
pub fn estado_inicial_fase1() -> fase.EstadoFase1 {
  fase.EstadoFase1(
    bifurcacao_atual: 1,
    estacao_atual: "Estacao subterranea",
  )
}

pub fn criar_fase1(tempo: Int) -> fase.Fase {
  let dados = estado_inicial_fase1()

  fase.Fase(
    id: 1,
    tempo: tempo,
    descricao: "Voce acordou na cabine de sua locomotiva, cercado por entulhos e escombros. As alavancas quebradas e o radio precisam ser reparados antes que consiga sair da estacao subterranea que esta desmoronando.",
    ambiente_inicial: "Painel de Locomocao",
    ambientes: criar_ambientes(),
    concluida: False,
    dados: fase.DadosFase1(dados),
  )
}

pub fn criar_jogador(nome: String) -> jogador.Jogador {
  jogador.Jogador(
    nome: nome,
    local: "Painel de Locomocao",
    inventario: [],
    pistas: [],
  )
}

