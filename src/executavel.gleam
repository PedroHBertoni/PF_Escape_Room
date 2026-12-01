import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

pub type Jogador {
  Jogador(
    nome: String,
    local: String,
    inventario: List(String),
    pistas: List(String),
  )
}

// Adiciona um *obj*, pelo seu nome, ao inventario
pub fn adicionar_obj(player: Jogador, obj: String) -> Jogador {
  case possui_obj(player, obj) {
    True -> player
    False ->
      Jogador(..player, inventario: list.append(player.inventario, [obj]))
  }
}

// Remove *obj*, pelo seu nome, do inventario
pub fn gastar_obj(player: Jogador, obj: String) -> Jogador {
  Jogador(
    ..player,
    inventario: list.filter(player.inventario, fn(x) { x != obj }),
  )
}

// Registra uma *pista* descoberta
pub fn adicionar_pista(player: Jogador, pista: String) -> Jogador {
  case possui_pista(player, pista) {
    True -> player
    False -> Jogador(..player, pistas: list.append(player.pistas, [pista]))
  }
}

// Verifica se o *player* possui determinado *obj*
pub fn possui_obj(player: Jogador, obj: String) -> Bool {
  lista_contem(player.inventario, obj)
}

// Verifica se o *player* ja descobriu determinada *pista*
pub fn possui_pista(player: Jogador, pista: String) -> Bool {
  lista_contem(player.pistas, pista)
}

// Verifica se um elemento aparece em uma lista
fn lista_contem(lista: List(String), nome: String) -> Bool {
  case lista {
    [] -> False
    [prim, ..resto] ->
      case prim == nome {
        True -> True
        False -> lista_contem(resto, nome)
      }
  }
}

// Atualiza a localizacao do *player*
pub fn mudar_local(player: Jogador, novo_loc: String) -> Jogador {
  Jogador(..player, local: novo_loc)
}

// Reseta o progresso do *player*, limpando inventario e pistas. Ocorre entre fases
pub fn reset_progresso(player: Jogador) -> Jogador {
  Jogador(..player, inventario: [], pistas: [])
}

pub type Objeto {
  Objeto(
    nome: String,
    descricao: String,
    interacao: fn(Jogador) -> Jogador,
    estado: Estado,
  )
}

pub type Estado {
  Disponivel
  Indisponivel
  Quebrado(ferramenta: String, novo_estado: Estado)
  Coletavel
  Coletado
  RequerItem(item: String, novo_estado: Estado)
  DesbloqueiaAmbiente(item: String, ambiente: String, novo_estado: Estado)
  Interagivel(mensagem: String)
  Reutilizavel
}

// Retorna a descricao de *obj* para o jogador
pub fn examinar(obj: Objeto) -> String {
  obj.descricao
  <> case obj.estado {
    Disponivel -> " - Pode ser útil."
    Indisponivel -> " - Ja pode largar."
    Quebrado(_, _) -> " - Precisa ser consertado."
    Coletavel -> " - Pode ser coletado."
    Coletado -> " - No inventario."
    RequerItem(_, _) -> " - Precisa de um item."
    DesbloqueiaAmbiente(_, _, _) -> " - Precisa de um item."
    Interagivel(_) -> " - Pode ser interagido."
    Reutilizavel -> " - Interagivel."
  }
}

// Atualiza o estado de um *obj*
pub fn atualizar_estado(obj: Objeto, novo_estado: Estado) -> Objeto {
  Objeto(..obj, estado: novo_estado)
}

// Executa a interacao definida pelo *obj*
pub fn interagir(obj: Objeto, player: Jogador) -> Jogador {
  obj.interacao(player)
}

// Interação específica
// Coloca um *obj* no inventario do *player*
pub fn acao_coletar(nome_obj: String) -> fn(Jogador) -> Jogador {
  fn(player) { adicionar_obj(player, nome_obj) }
}

// Cria uma funcao de leitura de mensagem com *pista*
pub fn acao_ler_mensagem(pista: String) -> fn(Jogador) -> Jogador {
  fn(player) { adicionar_pista(player, pista) }
}

// Interação específica
// Faz um *obj* quebrado se tornar Disponivel
pub fn consertar(obj: Objeto, player: Jogador) -> Objeto {
  case obj.estado {
    Quebrado(ferramenta, novo_estado) -> {
      case possui_obj(player, ferramenta) {
        True -> atualizar_estado(obj, novo_estado)
        False -> obj
      }
    }
    _ -> obj
  }
}

pub type Ambiente {
  Ambiente(
    nome: String,
    descricao: String,
    objetos: List(Objeto),
    saidas: List(String),
    acessivel: Bool,
  )
}

// Enumera cada string de uma *lista*
fn enumera(lista: List(String), index: Int) -> List(String) {
  case lista {
    [] -> []
    [prim, ..resto] -> [
      "  " <> int.to_string(index) <> ". " <> prim,
      ..enumera(resto, index + 1)
    ]
  }
}

// Apresenta as informacoes gerais de um *ambi*
pub fn explorar_ambiente(ambiente: Ambiente) -> String {
  let obj_descricoes = list.map(ambiente.objetos, fn(obj) { examinar(obj) })
  let obj_formatados = case obj_descricoes {
    [] -> "Nenhum objeto aparente."
    _ -> "Objetos:\n" <> string.join(enumera(obj_descricoes, 1), "\n")
  }
  let saidas_formatados = enumera(ambiente.saidas, 1)
  string.join(
    [
      "---- " <> ambiente.nome <> " ----",
      "\"" <> ambiente.descricao <> "\"",
      "",
      obj_formatados,
      "",
      "Saídas:\n" <> string.join(saidas_formatados, "\n"),
    ],
    "\n",
  )
}

// Retorna um objeto com *nome* se ele estiver presente no ambiente
pub fn buscar_objeto(ambiente: Ambiente, nome: String) -> Result(Objeto, Nil) {
  buscar_objeto_lista(ambiente.objetos, nome)
}

fn buscar_objeto_lista(
  objetos: List(Objeto),
  nome: String,
) -> Result(Objeto, Nil) {
  case objetos {
    [] -> Error(Nil)
    [prim, ..resto] ->
      case prim.nome == nome {
        True -> Ok(prim)
        False -> buscar_objeto_lista(resto, nome)
      }
  }
}

// Atualiza um objeto presente no ambiente
pub fn atualizar_objeto(
  ambiente: Ambiente,
  novo_objeto: Objeto,
) -> Result(Ambiente, Nil) {
  case buscar_objeto(ambiente, novo_objeto.nome) {
    Error(Nil) -> Error(Nil)

    Ok(_) -> {
      let novos_objetos =
        list.map(ambiente.objetos, fn(objeto) {
          case objeto.nome == novo_objeto.nome {
            True -> novo_objeto
            False -> objeto
          }
        })

      Ok(Ambiente(..ambiente, objetos: novos_objetos))
    }
  }
}

pub type Direcao {
  Esquerda
  Frente
  Direita
}

pub type TipoRota {
  Segura
  Alagada
  SemSaida
}

pub type Placa {
  Placa(direcao: Direcao, estacao: String, tipo: TipoRota)
}

pub type Bifurcacao {
  Bifurcacao(numero: Int, placas: List(Placa))
}

pub fn simbolo_direcao(direcao: Direcao) -> String {
  case direcao {
    Esquerda -> "<"
    Frente -> "^"
    Direita -> ">"
  }
}

pub type Fase {
  Fase(
    id: Int,
    tempo: Int,
    descricao: String,
    ambiente_inicial: String,
    ambientes: List(Ambiente),
    concluida: Bool,
    dados: DadosFase,
  )
}

pub type DadosFase {
  DadosFase1(EstadoFase1)
  DadosFase2
  DadosFase3(EstadoFase3)
}

pub type EstadoFase1 {
  EstadoFase1(bifurcacao_atual: Int, estacao_atual: String)
}

pub type EstadoFase3 {
  EstadoFase3(destino_atual: Int, bifurcacao_atual: Int, estacao_atual: String)
}

// Mostra a descricao da *fase* e suas opcoes de redirecionamento
pub fn explorar_fase(fase: Fase) -> String {
  "==== FASE "
  <> int.to_string(fase.id)
  <> " ====  \n \""
  <> fase.descricao
  <> "\""
}

// Diminui o tempo limite da *fase*
pub fn gastar_tempo(fase: Fase) -> Fase {
  case fase.tempo > 0 {
    True -> Fase(..fase, tempo: fase.tempo - 1)
    False -> fase
  }
}

// Encontra se um ambiente esta entre *ambientes*
pub fn buscar_ambiente(fase: Fase, nome: String) -> Result(Ambiente, Nil) {
  buscar_ambiente_fase(fase.ambientes, nome)
}

pub fn buscar_ambiente_fase(
  ambientes: List(Ambiente),
  nome: String,
) -> Result(Ambiente, Nil) {
  case ambientes {
    [] -> Error(Nil)
    [prim, ..resto] ->
      case prim.nome == nome {
        True -> Ok(prim)
        False -> buscar_ambiente_fase(resto, nome)
      }
  }
}

// Descobre se um ambiente com *nome* esta acessivel na *fase*
pub fn verificar_acessibilidade(fase: Fase, nome: String) -> Result(Bool, Nil) {
  case buscar_ambiente(fase, nome) {
    Ok(ambiente) -> Ok(ambiente.acessivel)
    Error(Nil) -> Error(Nil)
  }
}

// Atualiza um ambiente da *fase*
pub fn atualizar_ambiente(
  fase: Fase,
  novo_ambiente: Ambiente,
) -> Result(Fase, Nil) {
  case buscar_ambiente(fase, novo_ambiente.nome) {
    Error(Nil) -> Error(Nil)

    Ok(_) -> {
      let novos_ambientes =
        list.map(fase.ambientes, fn(ambiente) {
          case ambiente.nome == novo_ambiente.nome {
            True -> novo_ambiente
            False -> ambiente
          }
        })

      Ok(Fase(..fase, ambientes: novos_ambientes))
    }
  }
}

pub fn concluir_fase(fase: Fase) -> Fase {
  Fase(..fase, concluida: True)
}

pub type ResultadoAlavanca {
  RotaCorretaFase1(estado: EstadoFase1, mensagem: String)
  RotaAlagada(mensagem: String)
  RotaIncorretaFase1(estado: EstadoFase1, mensagem: String)
  RotaNaoMapeadaFase1(mensagem: String)
}

pub fn nome_alavanca_fase1(direcao: Direcao) -> String {
  case direcao {
    Esquerda -> "Alavanca Esquerda"
    Frente -> "Alavanca Frente"
    Direita -> "Alavanca Direita"
  }
}

pub fn direcao_da_alavanca_fase1(nome: String) -> Result(Direcao, Nil) {
  case nome {
    "Alavanca Esquerda" -> Ok(Esquerda)
    "Alavanca Frente" -> Ok(Frente)
    "Alavanca Direita" -> Ok(Direita)
    _ -> Error(Nil)
  }
}

/// Cria objetos coletaveis que adicionam o proprio nome ao inventario
pub fn item_coletavel_fase1(nome: String, descricao: String) -> Objeto {
  Objeto(
    nome: nome,
    descricao: descricao,
    interacao: acao_coletar(nome),
    estado: Coletavel,
  )
}

/// Cria objetos cuja interacao apresenta uma mensagem e nao altera o jogador
pub fn objeto_informativo_fase1(
  nome: String,
  descricao: String,
  mensagem: String,
) -> Objeto {
  Objeto(
    nome: nome,
    descricao: descricao,
    interacao: fn(jogador) { jogador },
    estado: Interagivel(mensagem),
  )
}

// ----------------- Cadastro das bifurcacoes -----------------

fn criar_placa_fase1(direcao: Direcao, estacao: String, tipo: TipoRota) -> Placa {
  Placa(direcao: direcao, estacao: estacao, tipo: tipo)
}

fn bifurcacao_1() -> Bifurcacao {
  Bifurcacao(numero: 1, placas: [
    criar_placa_fase1(Esquerda, "Maria do Ingá", Segura),
    criar_placa_fase1(Direita, "Maringá", SemSaida),
  ])
}

fn bifurcacao_2() -> Bifurcacao {
  Bifurcacao(numero: 2, placas: [
    criar_placa_fase1(Esquerda, "Bosque 1", SemSaida),
    criar_placa_fase1(Frente, "Trilho alagado", Alagada),
    criar_placa_fase1(Direita, "Bosque 3", Segura),
  ])
}

fn bifurcacao_3() -> Bifurcacao {
  Bifurcacao(numero: 3, placas: [
    criar_placa_fase1(Frente, "Trilho alagado", Alagada),
    criar_placa_fase1(Direita, "Nova Jersey", Segura),
  ])
}

fn bifurcacao_4() -> Bifurcacao {
  Bifurcacao(numero: 4, placas: [
    criar_placa_fase1(Esquerda, "Zona 07", SemSaida),
    criar_placa_fase1(Frente, "Salvador", Segura),
    criar_placa_fase1(Direita, "Florentina", SemSaida),
  ])
}

pub fn criar_bifurcacoes_fase1() -> List(Bifurcacao) {
  [bifurcacao_1(), bifurcacao_2(), bifurcacao_3(), bifurcacao_4()]
}

/// Procura uma bifurcacao pelo seu numero
fn encontrar_bifurcacao_fase1(
  bifurcacoes: List(Bifurcacao),
  numero: Int,
) -> Result(Bifurcacao, Nil) {
  case bifurcacoes {
    [] -> Error(Nil)
    [atual, ..restantes] ->
      case atual.numero == numero {
        True -> Ok(atual)
        False -> encontrar_bifurcacao_fase1(restantes, numero)
      }
  }
}

/// Procura uma placa correspondente a direcao escolhida
fn encontrar_placa_fase1(
  placas: List(Placa),
  direcao: Direcao,
) -> Result(Placa, Nil) {
  case placas {
    [] -> Error(Nil)
    [atual, ..restantes] ->
      case atual.direcao == direcao {
        True -> Ok(atual)
        False -> encontrar_placa_fase1(restantes, direcao)
      }
  }
}

// ----------------- Painel de Locomocao -----------------

/// Para consertar o radio, primeiro tenha a chave de fenda e depois a bateria
/// Depois de reparado, fica reutilizavel para receber frequencias (final desse arquivo)
pub fn radio() -> Objeto {
  Objeto(
    nome: "Radio",
    descricao: "O radio da locomotiva esta danificado na parte interna da bateria, e nao consegue sintonizar estacoes.",
    interacao: fn(jogador) { jogador },
    estado: Quebrado("Chave de Fenda", Quebrado("Bateria", Reutilizavel)),
  )
}

/// Mecanica especifica do radio. Processa uma frequencia informada sem armazena-la no Jogador
pub fn sintonizar_radio(frequencia: Int) -> String {
  case frequencia {
    122 ->
      "125 g de manteiga sem sal em temperatura ambiente, 100 g de acucar mascavo, 1 ovo, ..."
    144 ->
      "CONDUTORA! VOCÊ ESTÁ AÍ? \nPoxa… caso esteja escutando, nao se esqueca, voce tem que ir logo chegar na estacao Salvador, lembre-se\nde nunca pegar uma bifurcacao para frente a nao ser a de Salvador, elas estao alagadas, voce terá que\nvoltar caso pegue alguma delas, entao primeiro se dirija a Maria do Ingá, e depois… o mapa ta meio\nborrado mas é só seguir pela direita que voce chega lá."
    110 ->
      "Sinto muito amor, mas nao pode ser/ Moro em Jacana, se eu perder esse trem/ Que sai agora as 11 horas, so amanha de manha/ ..."
    _ -> "Tssssssssssssssssssssssssss. (Sons de chiado)"
  }
}

/// Para consertar, a esquerda exige um pedaco de cano, a direita exige um martelo
/// Depois de reparado, pode ser puxada nas bifurcacoes
pub fn alavanca_fase1(direcao: Direcao) -> Objeto {
  let nome = nome_alavanca_fase1(direcao)

  let descricao = case direcao {
    Esquerda ->
      "Ha apenas um espaco vazio onde deveria estar a alavanca esquerda."
    Frente -> "A alavanca da frente esta firme e pronta para ser utilizada."
    Direita -> "A base da alavanca direita esta frouxa e impede sua utilizacao."
  }

  let estado = case direcao {
    Esquerda -> Quebrado("Pedaco de Cano", Reutilizavel)
    Frente -> Reutilizavel
    Direita -> Quebrado("Martelo", Reutilizavel)
  }

  Objeto(
    nome: nome,
    descricao: descricao,
    interacao: fn(jogador) { jogador },
    estado: estado,
  )
}

/// Consulta a placa escolhida e determina o resultado da rota
pub fn escolher_direcao_fase1(
  estado: EstadoFase1,
  direcao: Direcao,
) -> ResultadoAlavanca {
  let bifurcacoes = criar_bifurcacoes_fase1()

  case encontrar_bifurcacao_fase1(bifurcacoes, estado.bifurcacao_atual) {
    Error(Nil) ->
      RotaNaoMapeadaFase1(
        "Nao existe uma bifurcacao cadastrada para essa posicao.",
      )

    Ok(bifurcacao_atual) ->
      case encontrar_placa_fase1(bifurcacao_atual.placas, direcao) {
        Error(Nil) -> RotaNaoMapeadaFase1("Nao existe uma placa nessa direcao.")
        Ok(placa) ->
          case placa.tipo {
            Segura -> {
              let novo_estado =
                EstadoFase1(
                  bifurcacao_atual: estado.bifurcacao_atual + 1,
                  estacao_atual: placa.estacao,
                )
              RotaCorretaFase1(
                novo_estado,
                "Voce chegou a estacao " <> placa.estacao <> ".",
              )
            }

            Alagada ->
              RotaAlagada(
                "O trilho para "
                <> placa.estacao
                <> " estava alagado! Voce precisou retornar a bifurcacao.",
              )

            SemSaida -> {
              let novo_estado =
                EstadoFase1(..estado, estacao_atual: placa.estacao)
              RotaIncorretaFase1(
                novo_estado,
                "Voce seguiu para "
                  <> placa.estacao
                  <> ", uma estacao aos escombros e sem saida...",
              )
            }
          }
      }
  }
}

// ----------------- Armario -----------------
pub fn martelo() -> Objeto {
  item_coletavel_fase1(
    "Martelo",
    "Um martelo de base firme, com a logo da sua corporacao.",
  )
}

pub fn chave_de_fenda() -> Objeto {
  item_coletavel_fase1(
    "Chave de Fenda",
    "Uma chave de fenda personalizada com as cores da corporacao.",
  )
}

/// A caderneta registra as tres frequencias como uma unica pista.
pub fn caderneta() -> Objeto {
  let mensagem =
    "Anotei pra nao esquecer, 122Hz (descansar), 144Hz(importante) e 110Hz(musicas)."
  let pista = "Frequencias de radio: 122Hz, 144Hz e 110Hz"

  Objeto(
    nome: "Caderneta",
    descricao: "Uma caderneta aberta contem tres numeros acompanhados da unidade Hz.",
    interacao: acao_ler_mensagem(pista),
    estado: Interagivel(mensagem),
  )
}

pub fn estojo() -> Objeto {
  objeto_informativo_fase1(
    "Estojo",
    "Um estojo fechado esta sobre uma das gavetas.",
    "Em um dos bolsos ha muitas canetas; no outro, muitas canetinhas e lapis de cores.",
  )
}

pub fn desenhos() -> Objeto {
  objeto_informativo_fase1(
    "Desenhos",
    "Alguns desenhos coloridos estao espalhados pelo armario.",
    "Um desenho principal, com tracos infantis, mostra uma mulher com uma filha no colo.",
  )
}

pub fn regulamento() -> Objeto {
  objeto_informativo_fase1(
    "Regulamento",
    "Um regulamento da locomotiva esta guardado no armario.",
    "O regulamento explica que cada alavanca controla uma direcao dos trilhos: esquerda, frente ou direita.",
  )
}

// ----------------- Escombros -----------------
pub fn pedaco_de_cano() -> Objeto {
  item_coletavel_fase1(
    "Pedaco de Cano",
    "Um pedaco de cano esta caido entre os escombros. Voce se preocupa de onde ele saiu, mas tenta nao pensar muito nisso.",
  )
}

pub fn bateria() -> Objeto {
  item_coletavel_fase1(
    "Bateria",
    "Uma bateria, ela esta meio rachada, mas parece funcional.",
  )
}

pub fn placa_de_metal() -> Objeto {
  objeto_informativo_fase1(
    "Placa de Metal",
    "Uma placa de metal parece estar tampando alguma coisa util.",
    "Voce levanta a placa, mas encontra apenas pedras e poeira embaixo dela.",
  )
}

/// Instanciacao de 3 blocos de pedra
pub fn bloco_de_pedra(numero: Int) -> Objeto {
  let descricao = case numero {
    3 -> "Um bloco de pedra, parece muito com o Bloco de Pedra 2."
    _ -> "Um bloco de pedra esta entre os escombros."
  }
  objeto_informativo_fase1(
    "Bloco de Pedra " <> int.to_string(numero),
    descricao,
    "Voce examina o bloco de pedra. O que esperava encontrar ao investigar uma pedra?",
  )
}

// ----------------- Criacao Ambientes -----------------
pub fn painel_de_locomocao() -> Ambiente {
  Ambiente(
    nome: "Painel de Locomocao",
    descricao: "Nesse local pode-se decidir para qual direcao dos trilhos seguir adiante.",
    objetos: [
      radio(),
      alavanca_fase1(Esquerda),
      alavanca_fase1(Frente),
      alavanca_fase1(Direita),
    ],
    saidas: ["Armario", "Escombros"],
    acessivel: True,
  )
}

pub fn armario() -> Ambiente {
  Ambiente(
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

pub fn escombros_fase1() -> Ambiente {
  Ambiente(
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

pub fn criar_ambientes_fase1() -> List(Ambiente) {
  [painel_de_locomocao(), armario(), escombros_fase1()]
}

// ----------------- Criacao Fase -----------------
pub fn estado_inicial_fase1() -> EstadoFase1 {
  EstadoFase1(bifurcacao_atual: 1, estacao_atual: "Estacao subterranea")
}

pub fn criar_fase1(tempo: Int) -> Fase {
  let dados = estado_inicial_fase1()

  Fase(
    id: 1,
    tempo: tempo,
    descricao: "Voce acordou na cabine de sua locomotiva, cercado por entulhos e escombros. As alavancas quebradas e o radio precisam ser reparados antes que consiga sair da estacao subterranea que esta desmoronando.",
    ambiente_inicial: "Painel de Locomocao",
    ambientes: criar_ambientes_fase1(),
    concluida: False,
    dados: DadosFase1(dados),
  )
}

pub fn criar_jogador_fase1(nome: String) -> Jogador {
  Jogador(nome: nome, local: "Painel de Locomocao", inventario: [], pistas: [])
}

/// Cria objetos coletaveis que adicionam o proprio nome ao inventario
pub fn item_coletavel_fase2(nome: String, descricao: String) -> Objeto {
  Objeto(
    nome: nome,
    descricao: descricao,
    interacao: acao_coletar(nome),
    estado: Coletavel,
  )
}

/// Cria objetos cuja interacao apresenta uma mensagem e nao altera o jogador
pub fn objeto_informativo_fase2(
  nome: String,
  descricao: String,
  mensagem: String,
) -> Objeto {
  Objeto(
    nome: nome,
    descricao: descricao,
    interacao: fn(player) { player },
    estado: Interagivel(mensagem),
  )
}

// ----------------- Plataforma -----------------
pub fn corda() -> Objeto {
  item_coletavel_fase2(
    "Pedaco de Corda",
    "Uma corda largada sobre uma mesa de canto.",
  )
}

pub fn pe_de_cabra() -> Objeto {
  item_coletavel_fase2(
    "Pe de Cabra",
    "Um pe de cabra largado sobre uma mesa de canto.",
  )
}

pub fn placa_de_sinalizacao() -> Objeto {
  objeto_informativo_fase2(
    "Placa de Sinalizacao",
    "Uma placa de sinalizacao, numa pilastra, acesa e meio solta.",
    "Voce joga agua na placa a desligando. Por que voce fez isso? Ninguem sabe.",
  )
}

pub fn banco_rachado() -> Objeto {
  objeto_informativo_fase2(
    "Banco Rachado",
    "É possível sentar nele, bem no cantinho.",
    "Ao se sentar bem no cantinho, voce ouve muitas batidas irritadas em uma porta proxima.",
  )
}

pub fn luvas_de_borracha() -> Objeto {
  item_coletavel_fase2(
    "Luvas de Borracha",
    "Um par de luvas de borracha deixado no chão pelo servico de limpeza.",
  )
}

/// A porta de madeira exige o pe de cabra e libera a Sala dos Funcionarios.
pub fn porta_de_madeira() -> Objeto {
  Objeto(
    nome: "Porta de Madeira",
    descricao: "Uma porta de madeira resistente impede a entrada na Sala dos Funcionarios.",
    interacao: fn(player) { player },
    estado: DesbloqueiaAmbiente(
      "Pe de Cabra",
      "Sala dos Funcionarios",
      Indisponivel,
    ),
  )
}

pub fn porta_de_metal() -> Objeto {
  Objeto(
    nome: "Porta de Metal",
    descricao: "Uma porta de metal com uma fechadura antiga impede o acesso aos escombros.",
    interacao: fn(player) { player },
    estado: DesbloqueiaAmbiente("Chave Enferrujada", "Escombros", Indisponivel),
  )
}

pub fn plataforma() -> Ambiente {
  Ambiente(
    nome: "Plataforma",
    descricao: "Um local mais ou menos baguncado, tendo em vista a enchente.",
    objetos: [
      corda(),
      pe_de_cabra(),
      placa_de_sinalizacao(),
      banco_rachado(),
      luvas_de_borracha(),
      porta_de_madeira(),
      porta_de_metal(),
    ],
    saidas: ["Sala dos Funcionarios", "Escombros"],
    acessivel: True,
  )
}

// ----------------- Sala dos Funcionarios -----------------

/// O fax precisa das luvas para ser consertado. Consertado pode receber uma mensagem
pub fn fax() -> Objeto {
  let mensagem =
    "Por Deus que essa mensagem chegue a voce condutora, a chave para libertar os sobreviventes esta na gaveta 6f."
  let pista = "A chave esta na gaveta 6f."

  Objeto(
    nome: "Fax",
    descricao: "Um aparelho de fax antigo. Sua tomada esta desconectada e desencapada em uma poca no canto da sala.",
    interacao: acao_ler_mensagem(pista),
    estado: Quebrado("Luvas de Borracha", Interagivel(mensagem)),
  )
}

/// Para abrir uma gaveta, acesse pelo menu
pub fn gavetas() -> Objeto {
  Objeto(
    nome: "Gavetas",
    descricao: "Uma prateleira com 9 colunas numeradas de 1 a 9 e 6 linhas identificadas de a ate f.",
    interacao: fn(player) { player },
    estado: Reutilizavel,
  )
}

/// Processa o codigo informado. Na gaveta 6f coleta uma chave
pub fn abrir_gaveta(codigo: String, player: Jogador) -> #(Jogador, String) {
  case codigo {
    "6f" -> {
      case possui_obj(player, "Chave Enferrujada") {
        True -> #(player, "Voce ja coletou a chave enferrujada da gaveta 6f.")
        False -> #(
          adicionar_obj(player, "Chave Enferrujada"),
          "Na gaveta 6f, voce encontrou e coletou uma chave enferrujada.",
        )
      }
    }
    _ -> #(player, "Apenas poeira e papelada.")
  }
}

pub fn computador() -> Objeto {
  objeto_informativo_fase2(
    "Computador",
    "Um computador velho esta sobre uma mesa, talvez tenha algo importante nele.",
    "Depois de esperar o computador ligar, voce percebe que nao sabe a senha e decide desliga-lo.",
  )
}

pub fn sala_dos_funcionarios() -> Ambiente {
  Ambiente(
    nome: "Sala dos Funcionarios",
    descricao: "Seu interior parece estar praticamente seco, mas nao temos tempo de sobra.",
    objetos: [fax(), gavetas(), computador()],
    saidas: ["Plataforma"],
    acessivel: False,
  )
}

// ----------------- Escombros -----------------
pub fn janela() -> Objeto {
  objeto_informativo_fase2(
    "Janela",
    "Uma janela completamente embacada esta na parede dos escombros.",
    "Voce tenta limpar a janela, mas ela continua completamente embacada.",
  )
}

pub fn escombros_fase2() -> Ambiente {
  Ambiente(
    nome: "Escombros",
    descricao: "Voce pode ouvir um barulho ensurdecedor de batidas na porta.",
    objetos: [janela()],
    saidas: ["Plataforma"],
    acessivel: False,
  )
}

// ----------------- Criacao Ambientes -----------------
pub fn criar_ambientes_fase2() -> List(Ambiente) {
  [plataforma(), sala_dos_funcionarios(), escombros_fase2()]
}

// ----------------- Criacao Fase -----------------
pub fn criar_fase2(tempo: Int) -> Fase {
  Fase(
    id: 2,
    tempo: tempo,
    descricao: "Voce chegou na estacao Salvador, mas nao consegue encontrar os cidadaos que veio resgatar da enchente. A agua embaixo dos seus pes esta subindo! Encontre-os e traga-os para o trem rapidamente!",
    ambiente_inicial: "Plataforma",
    ambientes: criar_ambientes_fase2(),
    concluida: False,
    dados: DadosFase2,
  )
}

// ----------------- Cadastro dos personagens -----------------

// Cria personagens que apresentam dialogos e registram suas falas como pistas
fn personagem(nome: String, descricao: String, mensagem: String) -> Objeto {
  Objeto(
    nome: nome,
    descricao: descricao,
    interacao: acao_ler_mensagem(mensagem),
    estado: Interagivel(mensagem),
  )
}

// ----------------- Cadastro das bifurcacoes -----------------

fn criar_placa_fase3(direcao: Direcao, estacao: String, tipo: TipoRota) -> Placa {
  Placa(direcao: direcao, estacao: estacao, tipo: tipo)
}

// Destino 1: Água Clara
fn bifurcacao_1_1() -> Bifurcacao {
  Bifurcacao(numero: 1, placas: [
    criar_placa_fase3(Frente, "Morro Verde", SemSaida),
    criar_placa_fase3(Direita, "Cerro Azul", Segura),
  ])
}

fn bifurcacao_1_2() -> Bifurcacao {
  Bifurcacao(numero: 2, placas: [
    criar_placa_fase3(Esquerda, "Rio Braco", Segura),
    criar_placa_fase3(Frente, "Bairro Moraes", SemSaida),
    criar_placa_fase3(Direita, "Indigo Sul", SemSaida),
  ])
}

fn bifurcacao_1_3() -> Bifurcacao {
  Bifurcacao(numero: 3, placas: [
    criar_placa_fase3(Esquerda, "Rodrigo Alves", SemSaida),
    criar_placa_fase3(Frente, "Praca Verde", Segura),
    criar_placa_fase3(Direita, "Bom Amigo", SemSaida),
  ])
}

fn bifurcacao_1_4() -> Bifurcacao {
  Bifurcacao(numero: 4, placas: [
    criar_placa_fase3(Frente, "Campo Belo", SemSaida),
    criar_placa_fase3(Direita, "Agua Clara", Segura),
  ])
}

// Destino 2: Trevo Urbano
fn bifurcacao_2_1() -> Bifurcacao {
  Bifurcacao(numero: 1, placas: [
    criar_placa_fase3(Esquerda, "Praca Verde", SemSaida),
    criar_placa_fase3(Frente, "Ouro Branco", Segura),
  ])
}

fn bifurcacao_2_2() -> Bifurcacao {
  Bifurcacao(numero: 2, placas: [
    criar_placa_fase3(Esquerda, "Morro Baixo", SemSaida),
    criar_placa_fase3(Frente, "Centro Industrial", SemSaida),
    criar_placa_fase3(Direita, "Ouro Branco", Segura),
  ])
}

fn bifurcacao_2_3() -> Bifurcacao {
  Bifurcacao(numero: 3, placas: [
    criar_placa_fase3(Esquerda, "Porteira Leste", SemSaida),
    criar_placa_fase3(Frente, "Ferreira Costa", Segura),
  ])
}

fn bifurcacao_2_4() -> Bifurcacao {
  Bifurcacao(numero: 4, placas: [
    criar_placa_fase3(Esquerda, "Porteira Leste", SemSaida),
    criar_placa_fase3(Frente, "Sitio Baixo", SemSaida),
    criar_placa_fase3(Direita, "Cortez Montes", Segura),
  ])
}

fn bifurcacao_2_5() -> Bifurcacao {
  Bifurcacao(numero: 5, placas: [
    criar_placa_fase3(Esquerda, "Centro Industrial", SemSaida),
    criar_placa_fase3(Frente, "Trevo Urbano", Segura),
    criar_placa_fase3(Direita, "Vila Nova", SemSaida),
  ])
}

// Destino 3: Estacao Acara
fn bifurcacao_3_1() -> Bifurcacao {
  Bifurcacao(numero: 1, placas: [
    criar_placa_fase3(Esquerda, "Palmeiras", SemSaida),
    criar_placa_fase3(Frente, "Aurora", Segura),
    criar_placa_fase3(Direita, "Esperanca", SemSaida),
  ])
}

fn bifurcacao_3_2() -> Bifurcacao {
  Bifurcacao(numero: 2, placas: [
    criar_placa_fase3(Frente, "Horizonte", Segura),
    criar_placa_fase3(Direita, "Sao Miguel", SemSaida),
  ])
}

fn bifurcacao_3_3() -> Bifurcacao {
  Bifurcacao(numero: 3, placas: [
    criar_placa_fase3(Esquerda, "Estacao Central", Segura),
    criar_placa_fase3(Frente, "Parque das Aguas", SemSaida),
    criar_placa_fase3(Direita, "Vila Industrial", SemSaida),
  ])
}

fn bifurcacao_3_4() -> Bifurcacao {
  Bifurcacao(numero: 4, placas: [
    criar_placa_fase3(Frente, "Estacao Flores", Segura),
    criar_placa_fase3(Direita, "Novo Horizonte", SemSaida),
  ])
}

fn bifurcacao_3_5() -> Bifurcacao {
  Bifurcacao(numero: 5, placas: [
    criar_placa_fase3(Esquerda, "Acara", Segura),
    criar_placa_fase3(Frente, "Sao Bento", SemSaida),
    criar_placa_fase3(Direita, "Estacao Industrial", SemSaida),
  ])
}

pub fn criar_bifurcacoes_fase3() -> List(Bifurcacao) {
  [
    bifurcacao_1_1(),
    bifurcacao_1_2(),
    bifurcacao_1_3(),
    bifurcacao_1_4(),
    bifurcacao_2_1(),
    bifurcacao_2_2(),
    bifurcacao_2_3(),
    bifurcacao_2_4(),
    bifurcacao_2_5(),
    bifurcacao_3_1(),
    bifurcacao_3_2(),
    bifurcacao_3_3(),
    bifurcacao_3_4(),
    bifurcacao_3_5(),
  ]
}

// Procura uma bifurcacao pelo destino e, com inicio da busca de acordo com numero
fn encontrar_bifurcacao_fase3(
  bifurcacoes: List(Bifurcacao),
  destino: Int,
  numero: Int,
) -> Result(Bifurcacao, Nil) {
  let inicio = case destino {
    1 -> 1
    2 -> 5
    3 -> 10
    _ -> 0
  }

  case inicio > 0 && numero >= 1 && numero <= limite_bifurcacao(destino) {
    True -> encontrar_por_indice(bifurcacoes, inicio + numero - 2)
    False -> Error(Nil)
  }
}

fn encontrar_por_indice(
  bifurcacoes: List(Bifurcacao),
  indice: Int,
) -> Result(Bifurcacao, Nil) {
  case bifurcacoes {
    [] -> Error(Nil)
    [atual, ..restantes] ->
      case indice {
        0 -> Ok(atual)
        _ -> encontrar_por_indice(restantes, indice - 1)
      }
  }
}

// Procura uma placa correspondente a direcao escolhida
fn encontrar_placa_fase3(
  placas: List(Placa),
  direcao: Direcao,
) -> Result(Placa, Nil) {
  case placas {
    [] -> Error(Nil)
    [atual, ..restantes] ->
      case atual.direcao == direcao {
        True -> Ok(atual)
        False -> encontrar_placa_fase3(restantes, direcao)
      }
  }
}

// Mecanica de escolha das rotas
pub type ResultadoRota {
  RotaCorretaFase3(estado: EstadoFase3, mensagem: String)
  RotaIncorretaFase3(mensagem: String)
  RotaNaoMapeadaFase3(mensagem: String)
}

// Nomeia as alavancas da locomotiva
pub fn nome_alavanca_fase3(direcao: Direcao) -> String {
  case direcao {
    Esquerda -> "Alavanca Esquerda"
    Frente -> "Alavanca Frente"
    Direita -> "Alavanca Direita"
  }
}

// Identifica a direcao a partir do nome da alavanca
pub fn direcao_da_alavanca_fase3(nome: String) -> Result(Direcao, Nil) {
  case nome {
    "Alavanca Esquerda" -> Ok(Esquerda)
    "Alavanca Frente" -> Ok(Frente)
    "Alavanca Direita" -> Ok(Direita)
    _ -> Error(Nil)
  }
}

// Cria as alavancas utilizadas nas bifurcacoes.
pub fn alavanca_fase3(direcao: Direcao) -> Objeto {
  Objeto(
    nome: nome_alavanca_fase3(direcao),
    descricao: "Uma alavanca utilizada para escolher a direcao dos trilhos.",
    interacao: fn(player) { player },
    estado: Reutilizavel,
  )
}

// Consulta a bifurcacao atual e verifica a direcao escolhida.
pub fn escolher_direcao_fase3(
  estado: EstadoFase3,
  direcao: Direcao,
) -> ResultadoRota {
  case
    encontrar_bifurcacao_fase3(
      criar_bifurcacoes_fase3(),
      estado.destino_atual,
      estado.bifurcacao_atual,
    )
  {
    Error(Nil) ->
      RotaNaoMapeadaFase3(
        "Nao existe uma bifurcacao cadastrada para essa posicao.",
      )
    Ok(bifurcacao_atual) ->
      case encontrar_placa_fase3(bifurcacao_atual.placas, direcao) {
        Error(Nil) -> RotaNaoMapeadaFase3("Nao existe uma placa nessa direcao.")
        Ok(placa) ->
          case placa.tipo {
            Segura -> {
              let limite = limite_bifurcacao(estado.destino_atual)
              let novo_estado = case estado.bifurcacao_atual == limite {
                True ->
                  case estado.destino_atual {
                    1 ->
                      EstadoFase3(
                        destino_atual: 2,
                        bifurcacao_atual: 1,
                        estacao_atual: placa.estacao,
                      )
                    2 ->
                      EstadoFase3(
                        destino_atual: 3,
                        bifurcacao_atual: 1,
                        estacao_atual: placa.estacao,
                      )
                    _ ->
                      EstadoFase3(
                        destino_atual: 3,
                        bifurcacao_atual: 6,
                        estacao_atual: placa.estacao,
                      )
                  }

                False ->
                  EstadoFase3(
                    ..estado,
                    bifurcacao_atual: estado.bifurcacao_atual + 1,
                    estacao_atual: placa.estacao,
                  )
              }

              RotaCorretaFase3(
                novo_estado,
                "Voce avancou para " <> placa.estacao <> ".",
              )
            }

            Alagada ->
              RotaIncorretaFase3(
                "Este caminho esta alagado! Voce precisou retornar a bifurcacao.",
              )
            SemSaida ->
              RotaIncorretaFase3(
                "Este caminho nao e seguro! Voce precisou retornar a bifurcacao.",
              )
          }
      }
  }
}

// ----------------- Destino 1 -----------------
pub fn jovem_perdido() -> Objeto {
  personagem(
    "Jovem Perdido",
    "Um homem jovem e relativamente calmo. Ele parece meio perdido sobre onde estamos indo.",
    "Aonde estamos indo? Agua Clara? Ah... eu sempre pegava a menor via quando pequeno. Minha mae me ensinou uma cantiga para eu nao me perder nas conexoes: ceu azul, nuvens brancas, grama verde e agua clara. E tudo tao lindo que nunca acaba!",
  )
}

pub fn senhora_preocupada() -> Objeto {
  personagem(
    "Senhora Preocupada",
    "Uma mulher idosa com semblante gentil. Ela parece estar preocupada com alguma coisa.",
    "Ai meu Senhor, me prometa que vamos sair daqui com seguranca! Meus netos... estou tao preocupada com eles! Meus docinhos so pegaram o trem de resgate por Praca Verde horas atras, antes da agua tomar tudo por la... mas mesmo assim meu coracao nao se aquieta!",
  )
}

pub fn jovem_desatenta() -> Objeto {
  personagem(
    "Jovem Desatenta",
    "Uma mulher jovem e meio confusa sobre a situacao atual.",
    "Eu vim da regiao de Bom Amigo para pegar esse trem e me encontrar com alguns amigos que se refugiaram. Se eu sei de algo? Acho que vi algo na TV sobre o Centro Industrial estar suuuper alagado antes de eu vir aqui. Ah, essa regiao se passa depois de Agua Clara, ne? Perdão, ainda estou um pouco confusa. Inclusive, a minha regiao esta bem por enquanto!",
  )
}

pub fn cachorro() -> Objeto {
  personagem(
    "Cachorro",
    "Um cachorro esta parado em meio a multidao. Ele nao parece ter dono e olha para voce.",
    "AU AU! AU! AU AU AU! AU AU!",
  )
}

// ----------------- Destino 2 -----------------
pub fn senhora_confusa() -> Objeto {
  personagem(
    "Senhora Confusa",
    "Uma senhora de boas vestimentas.",
    "Meu filho mora perto da Praca Verde. Ele disse que os trens voltaram a passar normalmente por la depois de uma interdicao! Ele me disse que era para trocar os trilhos. Mas, pensando bem, nao me lembro se estava falando de antes ou depois das obras. Faz meses que nao o vejo.",
  )
}

pub fn trabalhador_cansado() -> Objeto {
  personagem(
    "Trabalhador Cansado",
    "Um homem com ar de exausto. Ele parece nao ter dormido por dias.",
    "Eu estava numa manutencao de trilho numa regiao aqui perto ontem a noite. Com o tanto de chuva, a gente nao conseguiu consertar o trecho. Isso ja vai fazer semanas. Droga, eu nao aguento mais ter que viajar ate la todo dia!",
  )
}

pub fn mulher_calma() -> Objeto {
  personagem(
    "Mulher Calma",
    "Uma mulher com um semblante calmo, apesar da situacao.",
    "Hm, eu nao sei nada sobre ferrovias. So comecei a andar de trem recentemente, antes de todo esse desastre de chuvas e alagamentos. So fui descobrir que podia entrar no Centro Industrial pela Porteira Leste ha pouco tempo! Eu teria poupado tempo se soubesse disso antes. As duas estacoes sao grudadas uma na outra, entao nao tenho certeza.",
  )
}

pub fn senhor_observador() -> Objeto {
  personagem(
    "Senhor Observador",
    "Um homem idoso que parece ter uma otima intuicao.",
    "Passei pelo Morro Baixo hoje cedo e vi gente pela estacao! Todos estavam bem dispostos, mas nao pareciam esperar nenhum trem. Tambem tinha algumas maquinas e caminhoes, uma baita movimentacao... ninguem podia chegar perto de la.",
  )
}

pub fn homem_informado() -> Objeto {
  personagem(
    "Homem Informado",
    "Um homem que parece estudioso e muito bem informado.",
    "Voce ouviu falar que o terreno proximo a Vila Nova vem tendo movimentacoes no solo? Nao houve desmoronamento completo, mas ha risco de acontecer. Aquela regiao e extremamente sensivel a infiltracao de agua.",
  )
}

pub fn homem_confuso() -> Objeto {
  personagem(
    "Homem Confuso",
    "Um homem meio assustado pelo desastre. Parece que ja se locomoveu bastante pela regiao.",
    "Eu estava indo para Cortez Montes, mas me mandaram esperar. Depois, um funcionario disse que a linha estava funcionando. Nao sei se era a linha de ida ou de volta. So sei que vi o trem seguindo pela direita dele.",
  )
}

pub fn mae_exausta() -> Objeto {
  personagem(
    "Mãe Exausta",
    "Uma mulher tentando acalmar seu bebe. Ela parece muito cansada e preocupada.",
    "BUAAAAAH! BUAAAAAH! Ai, ceus... me perdoe! Nao estou conseguindo acalmar meu bebe. Essa situacao esta muito estressante para nos!",
  )
}

// ----------------- Destino 3 -----------------
pub fn mulher_tensa() -> Objeto {
  personagem(
    "Mulher Tensa",
    "Uma mulher um pouco tensa. Ao seu lado esta uma garotinha que se esconde por timidez.",
    "Sabe, minha filha estuda perto da Vila Esperanca. A escola mandou todo mundo embora mais cedo, mas os funcionarios estavam preocupados mesmo era com a avenida que passa atras do predio. Sempre que chove muito, aquela parte fica cheia de agua. Dessa vez, parece que nem deu tempo de esperar a chuva passar.",
  )
}

pub fn trabalhador_ferroviario() -> Objeto {
  personagem(
    "Trabalhador Ferroviario",
    "Um homem de baixa estatura. Ele parece ter trazido bastante equipamento.",
    "Eu fazia manutencao perto da Estacao Sao Miguel. Tinha um pessoal trabalhando por la quando comecou a chover forte. Um colega comentou que os trilhos daquele trecho ja estavam apresentando problemas. A agua comecou a subir muito rapido, e ninguem conseguiu terminar o servico.",
  )
}

pub fn senhor_sorridente() -> Objeto {
  personagem(
    "Senhor Sorridente",
    "Um homem idoso com uma expressao serena e amavel.",
    "Meu irmao mora perto do Jardim das Palmeiras. Ele sempre pega aquele trem que passa pela linha da esquerda, mas hoje me ligou dizendo que precisou sair de casa as pressas. A agua ja tinha passado da altura do portao. A rua de acesso a estacao tambem estava ficando complicada.",
  )
}

pub fn estudante_universitaria() -> Objeto {
  personagem(
    "Estudante Universitaria",
    "Uma jovem estudante universitaria.",
    "Meu namorado mora perto do Parque das Aguas. Ele me mandou uma mensagem dizendo que conseguiu sair antes de a ponte ficar interditada. A mae dele ficou para tras porque nao queria abandonar a casa. Ele disse que estava tentando chegar a estacao, mas nao sabia se ainda dava para passar por la.",
  )
}

pub fn adolescente() -> Objeto {
  personagem(
    "Estudante Adolescente",
    "Um adolescente meio afobado, acompanhado pelos pais.",
    "Ontem ouvi de um amigo que o nivel da agua ia aumentar perigosamente em Horizonte... ou era Novo Horizonte? Nao lembro qual delas. Antes de vir aqui, estava conversando com minha amiga que mora perto da Vila Industrial. Ela disse que logo teria que evacuar porque os niveis mais baixos ja foram alagados por aquela regiao.",
  )
}

pub fn passageiro_atento() -> Objeto {
  personagem(
    "Passageiro Atento",
    "Um jovem atento aos arredores. Parece que se preparou bem antes de vir para ca.",
    "Ainda bem que ouvi os alertas ontem e ja arrumei todas as minhas coisas! Me mudei recentemente da Estacao Industrial. Aquela regiao e muito baixa, e as estradas eram muito esquisitas. Espero que a enchente nao destrua elas!",
  )
}

// ----------------- Evento: Reunir a familia -----------------

pub fn mae_desesperada() -> Objeto {
  personagem(
    "Mãe Desesperada",
    "Uma mulher desesperada procurando por alguem em meio aos passageiros.",
    "Ola, condutor... por acaso voce viu o meu filho? Eu embarquei com ele, mas conforme a movimentacao aqui aumentava, acabei perdendo ele de vista! Nao estou achando ele e nao sei mais o que fazer. Poderia me ajudar a encontra-lo, por favor?",
  )
}

pub fn crianca_perdida() -> Objeto {
  Objeto(
    nome: "Crianca Perdida",
    descricao: "Um garotinho choroso esta sozinho, assustado e procurando pela mae.",
    interacao: acao_coletar("Crianca Perdida"),
    estado: Coletavel,
  )
}

// ----------------- Criacao -----------------
pub fn vagao_agua_clara() -> Ambiente {
  Ambiente(
    nome: "Vagao Agua Clara",
    descricao: "O primeiro vagao esta cheio de passageiros que conseguiram embarcar durante o resgate. Converse com eles para descobrir quais trilhos estao seguros.",
    objetos: [
      jovem_perdido(),
      senhora_preocupada(),
      jovem_desatenta(),
      cachorro(),
      alavanca_fase3(Esquerda),
      alavanca_fase3(Frente),
      alavanca_fase3(Direita),
    ],
    saidas: ["Vagao Trevo Urbano"],
    acessivel: True,
  )
}

pub fn vagao_trevo_urbano() -> Ambiente {
  Ambiente(
    nome: "Vagao Trevo Urbano",
    descricao: "Neste vagao, os passageiros parecem especialmente preocupados com as condicoes das linhas. Uma mulher precisa de ajuda para acalmar seu bebe.",
    objetos: [
      mae_exausta(),
      senhora_confusa(),
      trabalhador_cansado(),
      mulher_calma(),
      senhor_observador(),
      homem_informado(),
      homem_confuso(),
      alavanca_fase3(Esquerda),
      alavanca_fase3(Frente),
      alavanca_fase3(Direita),
    ],
    saidas: ["Vagao Agua Clara", "Vagao Estacao Acara"],
    acessivel: True,
  )
}

pub fn vagao_estacao_acara() -> Ambiente {
  Ambiente(
    nome: "Vagao Estacao Acara",
    descricao: "O ultimo vagao abriga passageiros que vieram de diferentes regioes. As informacoes deles podem ajudar a descobrir o caminho mais seguro.",
    objetos: [
      mulher_tensa(),
      trabalhador_ferroviario(),
      senhor_sorridente(),
      estudante_universitaria(),
      adolescente(),
      passageiro_atento(),
      mae_desesperada(),
      crianca_perdida(),
      alavanca_fase3(Esquerda),
      alavanca_fase3(Frente),
      alavanca_fase3(Direita),
    ],
    saidas: ["Vagao Trevo Urbano"],
    acessivel: True,
  )
}

pub fn criar_ambientes_fase3() -> List(Ambiente) {
  [vagao_agua_clara(), vagao_trevo_urbano(), vagao_estacao_acara()]
}

// ----------------- Criacao da fase -----------------

pub fn estado_inicial_fase3() -> EstadoFase3 {
  EstadoFase3(destino_atual: 1, bifurcacao_atual: 1, estacao_atual: "Salvador")
}

pub fn criar_fase3(tempo: Int) -> Fase {
  let dados = estado_inicial_fase3()

  Fase(
    id: 3,
    tempo: tempo,
    descricao: "Os sobreviventes lotaram a locomotiva, voce precisa conduzi-los ate um abrigo seguro. Converse com os passageiros, deduza as condicoes das regioes e escolha cuidadosamente as rotas. Uma escolha errada ja basta...",
    ambiente_inicial: "Vagao Agua Clara",
    ambientes: criar_ambientes_fase3(),
    concluida: False,
    dados: DadosFase3(dados),
  )
}

pub fn criar_jogador_fase3(nome: String) -> Jogador {
  Jogador(nome: nome, local: "Vagao Agua Clara", inventario: [], pistas: [])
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

// Seleciona as opcoes
pub fn explorar() -> MainMenu {
  Explorar
}

pub fn consultar_inventario() -> MainMenu {
  Inventario
}

pub fn consultar_pistas() -> MainMenu {
  Pistas
}

pub fn mover_para(destino: String) -> MainMenu {
  Mover(destino)
}

pub fn interagir_com(nome_obj: String) -> MainMenu {
  Interagir(nome_obj)
}

pub fn p1(frequencia: Int) -> MainMenu {
  SintonizarRadio(frequencia)
}

pub fn g1(codigo: String) -> MainMenu {
  AbrirGaveta(codigo)
}

pub fn exit() -> MainMenu {
  Sair
}

// Caso o jogo  ainda nao tenha encerrado, executa uma *opcao* do menu
pub fn executar_opcao(
  jogo: Jogo,
  opcao: MainMenu,
) -> Result(#(Jogo, ResultadoMenu), ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota | Encerrada ->
      case opcao {
        Sair -> Ok(#(jogo, Encerrar))
        _ -> Error(JogoEncerrado)
      }

    EmAndamento -> executar_opcao_em_andamento(jogo, opcao)
  }
}

// Executa a opcao do menu, auxiliar de executar_opcao()
fn executar_opcao_em_andamento(
  jogo: Jogo,
  opcao: MainMenu,
) -> Result(#(Jogo, ResultadoMenu), ErroJogo) {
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
    FerramentaAusente(nome) ->
      case nome {
        "Luvas de Borracha" ->
          "Voce recebeu um choque leve ao tentar mexer no fax."
        _ -> "Esta faltando algo para realizar essa acao."
      }
    AmbienteInicialInvalido ->
      "O ambiente inicial da proxima fase esta indisponivel."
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

fn finalizar_acao(
  jogo: Jogo,
  mensagem: String,
) -> Result(#(Jogo, ResultadoMenu), ErroJogo) {
  case jogo.situacao {
    Encerrada -> Error(JogoEncerrado)
    Derrota -> Ok(#(jogo, Mostrar(mensagem <> "\nFim de jogo.")))
    Vitoria -> Ok(#(jogo, Mostrar("Parabens! Voce venceu o jogo!")))
    EmAndamento -> {
      case verificar_progresso(jogo) {
        Error(erro) -> Error(erro)
        Ok(#(novo_jogo, None)) -> Ok(#(novo_jogo, Mostrar(mensagem)))
        Ok(#(novo_jogo, Some(mensagem_progresso))) ->
          Ok(#(novo_jogo, Mostrar(mensagem <> "\n" <> mensagem_progresso)))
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
  Encerrada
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
fn finalizar_interacao(
  resultado: Result(Jogo, ErroJogo),
) -> Result(#(Jogo, ResultadoInteracao), ErroJogo) {
  case resultado {
    Ok(novo_jogo) -> Ok(#(novo_jogo, InteracaoConcluida))
    Error(erro) -> Error(erro)
  }
}

// Registra uma interacao com um jogo inalterado e uma mensagem, ou um erro
fn finalizar_interacao_com_mensagem(
  resultado: Result(Jogo, ErroJogo),
  mensagem: String,
) -> Result(#(Jogo, ResultadoInteracao), ErroJogo) {
  case resultado {
    Ok(novo_jogo) -> Ok(#(novo_jogo, InteracaoComMensagem(mensagem)))
    Error(erro) -> Error(erro)
  }
}

// Mostra as informacoes do Ambiente onde esta o jogador
pub fn explorar_atual(jogo: Jogo) -> Result(String, ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota | Encerrada -> Error(JogoEncerrado)
    EmAndamento -> {
      case obter_ambiente_atual(jogo) {
        Error(erro) -> Error(erro)
        Ok(ambiente) -> {
          case ambiente.acessivel {
            True -> Ok(explorar_ambiente(ambiente))
            False -> Error(AmbienteInacessivel)
          }
        }
      }
    }
  }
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
      case buscar_ambiente(fase, jogo.jogador.local) {
        Ok(ambiente) -> Ok(ambiente)
        Error(Nil) -> Error(AmbienteNaoEncontrado)
      }
    }
  }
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
    Vitoria | Derrota | Encerrada -> Error(JogoEncerrado)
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
                  case buscar_ambiente(fase, destino) {
                    Error(Nil) -> Error(AmbienteNaoEncontrado)
                    Ok(ambiente_destino) -> {
                      case ambiente_destino.acessivel {
                        False -> registrar_acao(jogo)
                        True -> {
                          let jogador_atualizado =
                            mudar_local(jogo.jogador, destino)
                          let jogo_atualizado =
                            Jogo(..jogo, jogador: jogador_atualizado)
                          registrar_acao(jogo_atualizado)
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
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
  let novas_fases =
    list.map(jogo.fases, fn(fase) {
      case fase.id == nova_fase.id {
        True -> nova_fase
        False -> fase
      }
    })

  Jogo(..jogo, fases: novas_fases)
}

// Registra uma interacao alterando o estado do jogo, ou retorna um erro
fn salvar_interacao(
  jogo: Jogo,
  fase_atual: Fase,
  ambiente_atual: Ambiente,
  novo_objeto: Objeto,
  novo_jogador: Jogador,
  ambiente_desbloquear: Option(String),
) -> Result(Jogo, ErroJogo) {
  case atualizar_objeto(ambiente_atual, novo_objeto) {
    Error(Nil) -> Error(ObjetoNaoEncontrado)
    Ok(novo_ambiente) -> {
      case atualizar_ambiente(fase_atual, novo_ambiente) {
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
        }
      }
    }
  }
}

// Realiza a interacao de um objeto com o jogador, ou retorna um erro
pub fn interagir_objeto(
  jogo: Jogo,
  nome_obj: String,
) -> Result(#(Jogo, ResultadoInteracao), ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota | Encerrada -> Error(JogoEncerrado)
    EmAndamento -> {
      case obter_fase_atual(jogo) {
        Error(erro) -> Error(erro)
        Ok(fase_atual) -> {
          case buscar_ambiente(fase_atual, jogo.jogador.local) {
            Error(Nil) -> Error(AmbienteNaoEncontrado)
            Ok(ambiente_atual) -> {
              case buscar_objeto(ambiente_atual, nome_obj) {
                Error(Nil) -> Error(ObjetoNaoEncontrado)
                Ok(obj) -> {
                  case ambiente_atual.acessivel {
                    False -> Error(AmbienteInacessivel)
                    True ->
                      case obj.estado {
                        Coletavel -> {
                          let novo_jogador = interagir(obj, jogo.jogador)
                          let novo_objeto = atualizar_estado(obj, Coletado)
                          finalizar_interacao(salvar_interacao(
                            jogo,
                            fase_atual,
                            ambiente_atual,
                            novo_objeto,
                            novo_jogador,
                            None,
                          ))
                        }

                        Disponivel -> {
                          let novo_jogador = interagir(obj, jogo.jogador)
                          let novo_objeto = atualizar_estado(obj, Indisponivel)
                          finalizar_interacao(salvar_interacao(
                            jogo,
                            fase_atual,
                            ambiente_atual,
                            novo_objeto,
                            novo_jogador,
                            None,
                          ))
                        }

                        Quebrado(ferramenta, _) -> {
                          case possui_obj(jogo.jogador, ferramenta) {
                            False ->
                              registrar_falha_interacao(
                                jogo,
                                FerramentaAusente(ferramenta),
                              )
                            True -> {
                              let novo_objeto = consertar(obj, jogo.jogador)
                              let novo_jogador =
                                gastar_obj(jogo.jogador, ferramenta)
                              finalizar_interacao(salvar_interacao(
                                jogo,
                                fase_atual,
                                ambiente_atual,
                                novo_objeto,
                                novo_jogador,
                                None,
                              ))
                            }
                          }
                        }

                        RequerItem(item, novo_estado) -> {
                          case possui_obj(jogo.jogador, item) {
                            False ->
                              registrar_falha_interacao(
                                jogo,
                                FerramentaAusente(item),
                              )
                            True -> {
                              let novo_jogador =
                                gastar_obj(interagir(obj, jogo.jogador), item)
                              let novo_objeto =
                                atualizar_estado(obj, novo_estado)
                              finalizar_interacao(salvar_interacao(
                                jogo,
                                fase_atual,
                                ambiente_atual,
                                novo_objeto,
                                novo_jogador,
                                None,
                              ))
                            }
                          }
                        }

                        DesbloqueiaAmbiente(item, ambiente, novo_estado) -> {
                          case possui_obj(jogo.jogador, item) {
                            False ->
                              registrar_falha_interacao(
                                jogo,
                                FerramentaAusente(item),
                              )
                            True -> {
                              let novo_jogador =
                                gastar_obj(interagir(obj, jogo.jogador), item)
                              let novo_objeto =
                                atualizar_estado(obj, novo_estado)
                              finalizar_interacao(salvar_interacao(
                                jogo,
                                fase_atual,
                                ambiente_atual,
                                novo_objeto,
                                novo_jogador,
                                Some(ambiente),
                              ))
                            }
                          }
                        }

                        Interagivel(mensagem) -> {
                          let novo_jogador = interagir(obj, jogo.jogador)
                          let novo_objeto = atualizar_estado(obj, Indisponivel)
                          finalizar_interacao_com_mensagem(
                            salvar_interacao(
                              jogo,
                              fase_atual,
                              ambiente_atual,
                              novo_objeto,
                              novo_jogador,
                              None,
                            ),
                            mensagem,
                          )
                        }

                        Reutilizavel -> {
                          case direcao_da_alavanca_jogo(fase_atual, nome_obj) {
                            Ok(direcao) ->
                              acionar_alavanca(jogo, fase_atual, obj, direcao)

                            Error(Nil) -> {
                              case nome_obj {
                                "Gavetas" ->
                                  Ok(#(
                                    jogo,
                                    InteracaoSemEfeito(
                                      "Informe o codigo da gaveta utilizando g1(codigo).",
                                    ),
                                  ))
                                _ -> {
                                  let novo_jogador =
                                    interagir(obj, jogo.jogador)
                                  finalizar_interacao(salvar_interacao(
                                    jogo,
                                    fase_atual,
                                    ambiente_atual,
                                    obj,
                                    novo_jogador,
                                    None,
                                  ))
                                }
                              }
                            }
                          }
                        }

                        Indisponivel -> Error(ObjetoIndisponivel)
                        Coletado -> Error(ObjetoIndisponivel)
                      }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}

fn direcao_da_alavanca_jogo(
  fase_atual: Fase,
  nome_obj: String,
) -> Result(Direcao, Nil) {
  case fase_atual.id {
    1 -> direcao_da_alavanca_fase1(nome_obj)
    3 -> direcao_da_alavanca_fase3(nome_obj)
    _ -> Error(Nil)
  }
}

// Troca a acessibilidade de um ambiente para *novo_estado*, ou retorna um erro
fn alterar_acessibilidade(
  jogo: Jogo,
  nome_ambiente: String,
  novo_estado: Bool,
) -> Result(Jogo, ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota | Encerrada -> Error(JogoEncerrado)
    EmAndamento -> {
      case obter_fase_atual(jogo) {
        Error(erro) -> Error(erro)
        Ok(fase_atual) -> {
          case buscar_ambiente(fase_atual, nome_ambiente) {
            Error(Nil) -> Error(AmbienteNaoEncontrado)
            Ok(ambiente) -> {
              let novo_ambiente = Ambiente(..ambiente, acessivel: novo_estado)
              case atualizar_ambiente(fase_atual, novo_ambiente) {
                Error(Nil) -> Error(AmbienteNaoEncontrado)
                Ok(nova_fase) -> Ok(salvar_fase_no_jogo(jogo, nova_fase))
              }
            }
          }
        }
      }
    }
  }
}

pub fn desbloquear_ambiente(jogo: Jogo, nome: String) -> Result(Jogo, ErroJogo) {
  alterar_acessibilidade(jogo, nome, True)
}

pub fn bloquear_ambiente(jogo: Jogo, nome: String) -> Result(Jogo, ErroJogo) {
  alterar_acessibilidade(jogo, nome, False)
}

// Diminui o tempo da fase atual em 1, ou retorna um erro
fn gastar_tempo_atual(jogo: Jogo, quantidade: Int) -> Result(Jogo, ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota | Encerrada -> Error(JogoEncerrado)
    EmAndamento -> {
      case obter_fase_atual(jogo) {
        Error(erro) -> Error(erro)
        Ok(fase_atual) -> {
          let nova_fase = descontar_tempo(fase_atual, quantidade)
          Ok(salvar_fase_no_jogo(jogo, nova_fase))
        }
      }
    }
  }
}

fn descontar_tempo(fase_atual: Fase, quantidade: Int) -> Fase {
  case quantidade > 0 {
    True -> descontar_tempo(gastar_tempo(fase_atual), quantidade - 1)
    False -> fase_atual
  }
}

// Verifica se a fase atual foi concluida, alterando sua conclusao
pub fn concluir_fase_atual(jogo: Jogo) -> Result(Jogo, ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota | Encerrada -> Error(JogoEncerrado)
    EmAndamento -> {
      case obter_fase_atual(jogo) {
        Error(erro) -> Error(erro)
        Ok(fase_atual) -> {
          case verificar_conclusao(fase_atual) {
            False -> Error(FaseNaoConcluida)
            True -> {
              let nova_fase = concluir_fase(fase_atual)
              Ok(salvar_fase_no_jogo(jogo, nova_fase))
            }
          }
        }
      }
    }
  }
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
    Vitoria | Derrota | Encerrada -> Error(JogoEncerrado)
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
                  case
                    buscar_ambiente(proxima_fase, proxima_fase.ambiente_inicial)
                  {
                    Error(Nil) -> Error(AmbienteInicialInvalido)
                    Ok(ambiente_inicial) -> {
                      case ambiente_inicial.acessivel {
                        False -> Error(AmbienteInicialInvalido)
                        True -> {
                          let jogador_limpo = reset_progresso(jogo.jogador)
                          let novo_jogador =
                            mudar_local(
                              jogador_limpo,
                              proxima_fase.ambiente_inicial,
                            )
                          Ok(
                            Jogo(
                              ..jogo,
                              jogador: novo_jogador,
                              fase_atual: proxima_fase.id,
                            ),
                          )
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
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
          case verificar_conclusao(fase_atual) {
            True -> {
              let fase_concluida = concluir_fase(fase_atual)
              Ok(salvar_fase_no_jogo(novo_jogo, fase_concluida))
            }
            False -> {
              case fase_atual.tempo <= 0 {
                True -> Ok(altera_situacao(novo_jogo, Derrota))
                False -> Ok(novo_jogo)
              }
            }
          }
        }
      }
    }
  }
}

// Verifica a condicao de conclusao de uma *fase_atual*
fn verificar_conclusao(fase_atual: Fase) -> Bool {
  case fase_atual.id, fase_atual.dados {
    1, DadosFase1(estado) -> estado.estacao_atual == "Salvador"
    2, DadosFase2 ->
      case buscar_ambiente(fase_atual, "Escombros") {
        Ok(ambiente) -> ambiente.acessivel
        Error(Nil) -> False
      }
    3, DadosFase3(estado) -> estado.bifurcacao_atual == 6
    _, _ -> False
  }
}

// Registra uma interacao com um erro, sem alterar o jogo
fn registrar_falha_interacao(
  jogo: Jogo,
  falha: ErroJogo,
) -> Result(#(Jogo, ResultadoInteracao), ErroJogo) {
  case registrar_acao(jogo) {
    Error(erro) -> Error(erro)
    Ok(novo_jogo) -> Ok(#(novo_jogo, InteracaoComErro(falha)))
  }
}

// Retorna um jogo na mesma fase, ou uma mensagem atualizando fases, ou um erro
fn verificar_progresso(jogo: Jogo) -> Result(#(Jogo, Option(String)), ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota | Encerrada -> Error(JogoEncerrado)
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
                    Vitoria ->
                      Ok(#(novo_jogo, Some("Obrigado pelo resgate, condutora!")))
                    _ ->
                      Ok(#(novo_jogo, Some("Avancando para a proxima fase...")))
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}

// Verifica se o radio esta sintonizavel para o menu.gleam
fn radio_pronto_para_sintonizar(jogo: Jogo) -> Bool {
  case jogo.situacao {
    Vitoria | Derrota | Encerrada -> False
    EmAndamento -> {
      case jogo.fase_atual == 1 && jogo.jogador.local == "Painel de Locomocao" {
        False -> False
        True -> {
          case obter_ambiente_atual(jogo) {
            Error(_) -> False
            Ok(ambiente) -> {
              case buscar_objeto(ambiente, "Radio") {
                Error(_) -> False
                Ok(radio) -> {
                  case radio.estado {
                    Reutilizavel -> True
                    _ -> False
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}

/// Retorna a mecanica especifica da fase1.gleam na chamada de um *jogo*
pub fn sintonizar_radio_jogo(
  jogo: Jogo,
  frequencia: Int,
) -> Result(#(Jogo, ResultadoInteracao), ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota | Encerrada -> Error(JogoEncerrado)
    EmAndamento -> {
      case obter_fase_atual(jogo) {
        Error(erro) -> Error(erro)
        Ok(fase_atual) -> {
          case fase_atual.dados {
            DadosFase1(_) -> {
              case obter_ambiente_atual(jogo) {
                Error(erro) -> Error(erro)
                Ok(ambiente) -> {
                  case ambiente.acessivel {
                    False -> Error(AmbienteInacessivel)
                    True -> {
                      case buscar_objeto(ambiente, "Radio") {
                        Error(Nil) -> Error(ObjetoNaoEncontrado)
                        Ok(radio) -> {
                          case radio.estado {
                            Reutilizavel -> {
                              let mensagem = sintonizar_radio(frequencia)
                              case registrar_acao(jogo) {
                                Error(erro) -> Error(erro)
                                Ok(novo_jogo) ->
                                  Ok(#(
                                    novo_jogo,
                                    InteracaoComMensagem(mensagem),
                                  ))
                              }
                            }
                            _ -> Error(ObjetoIndisponivel)
                          }
                        }
                      }
                    }
                  }
                }
              }
            }

            _ -> Error(ObjetoIndisponivel)
          }
        }
      }
    }
  }
}

fn acionar_alavanca(
  jogo: Jogo,
  fase_atual: Fase,
  obj: Objeto,
  direcao: Direcao,
) -> Result(#(Jogo, ResultadoInteracao), ErroJogo) {
  case fase_atual.dados {
    DadosFase1(estado) -> {
      let jogo_interacao = Jogo(..jogo, jogador: interagir(obj, jogo.jogador))

      case escolher_direcao_fase1(estado, direcao) {
        RotaCorretaFase1(novo_estado, mensagem) -> {
          let nova_fase = Fase(..fase_atual, dados: DadosFase1(novo_estado))
          let jogo_atualizado = salvar_fase_no_jogo(jogo_interacao, nova_fase)
          case registrar_acao_com_custo(jogo_atualizado, 1) {
            Error(erro) -> Error(erro)
            Ok(novo_jogo) -> Ok(#(novo_jogo, InteracaoComMensagem(mensagem)))
          }
        }

        RotaAlagada(mensagem) -> {
          case registrar_acao_com_custo(jogo_interacao, 3) {
            Error(erro) -> Error(erro)
            Ok(novo_jogo) -> Ok(#(novo_jogo, InteracaoComMensagem(mensagem)))
          }
        }

        RotaIncorretaFase1(novo_estado, mensagem) -> {
          let nova_fase = Fase(..fase_atual, dados: DadosFase1(novo_estado))
          let jogo_atualizado = salvar_fase_no_jogo(jogo_interacao, nova_fase)
          let jogo_derrotado = altera_situacao(jogo_atualizado, Derrota)
          Ok(#(jogo_derrotado, InteracaoComMensagem(mensagem)))
        }

        RotaNaoMapeadaFase1(mensagem) ->
          Ok(#(jogo, InteracaoSemEfeito(mensagem)))
      }
    }

    DadosFase3(estado) -> {
      let jogo_interacao = Jogo(..jogo, jogador: interagir(obj, jogo.jogador))

      case escolher_direcao_fase3(estado, direcao) {
        RotaCorretaFase3(novo_estado, mensagem) -> {
          let nova_fase = Fase(..fase_atual, dados: DadosFase3(novo_estado))
          let jogo_atualizado = salvar_fase_no_jogo(jogo_interacao, nova_fase)

          case registrar_acao(jogo_atualizado) {
            Error(erro) -> Error(erro)
            Ok(novo_jogo) -> Ok(#(novo_jogo, InteracaoComMensagem(mensagem)))
          }
        }

        RotaIncorretaFase3(mensagem) -> {
          case registrar_acao(jogo_interacao) {
            Error(erro) -> Error(erro)
            Ok(novo_jogo) -> Ok(#(novo_jogo, InteracaoComMensagem(mensagem)))
          }
        }

        RotaNaoMapeadaFase3(mensagem) ->
          Ok(#(jogo, InteracaoSemEfeito(mensagem)))
      }
    }

    _ -> Error(ObjetoIndisponivel)
  }
}

// Verifica se as gavetas estão vasculháveis
fn gavetas_disponiveis(jogo: Jogo) -> Bool {
  case jogo.situacao {
    Vitoria | Derrota | Encerrada -> False
    EmAndamento ->
      jogo.fase_atual == 2 && jogo.jogador.local == "Sala dos Funcionarios"
  }
}

/// Executa a mecanica das gavetas da Fase 2 dentro do jogo.
fn abrir_gaveta_jogo(
  jogo: Jogo,
  codigo: String,
) -> Result(#(Jogo, ResultadoInteracao), ErroJogo) {
  case jogo.situacao {
    Vitoria | Derrota | Encerrada -> Error(JogoEncerrado)
    EmAndamento -> {
      case obter_fase_atual(jogo) {
        Error(erro) -> Error(erro)
        Ok(fase_atual) -> {
          case fase_atual.dados {
            DadosFase2 -> {
              case obter_ambiente_atual(jogo) {
                Error(erro) -> Error(erro)
                Ok(ambiente) -> {
                  case ambiente.acessivel {
                    False -> Error(AmbienteInacessivel)
                    True -> {
                      case buscar_objeto(ambiente, "Gavetas") {
                        Error(Nil) -> Error(ObjetoNaoEncontrado)
                        Ok(gavetas) -> {
                          case gavetas.estado {
                            Reutilizavel -> {
                              let #(novo_jogador, mensagem) =
                                abrir_gaveta(codigo, jogo.jogador)
                              let jogo_atualizado =
                                Jogo(..jogo, jogador: novo_jogador)

                              case registrar_acao(jogo_atualizado) {
                                Error(erro) -> Error(erro)
                                Ok(novo_jogo) ->
                                  Ok(#(
                                    novo_jogo,
                                    InteracaoComMensagem(mensagem),
                                  ))
                              }
                            }

                            _ -> Error(ObjetoIndisponivel)
                          }
                        }
                      }
                    }
                  }
                }
              }
            }

            _ -> Error(ObjetoNaoEncontrado)
          }
        }
      }
    }
  }
}

fn limite_bifurcacao(destino: Int) -> Int {
  case destino {
    1 -> 4
    2 | 3 -> 5
    _ -> 0
  }
}

fn mostrar_comando(acao: String) {
  io.println("let jogo = jogar(jogo, " <> acao <> ")")
}

fn mostrar_menu(jogo: Jogo) {
  let assert Ok(fase) = obter_fase_atual(jogo)
  let assert Ok(local) = obter_ambiente_atual(jogo)
  io.println(
    "\nFase "
    <> int.to_string(fase.id)
    <> " | "
    <> local.nome
    <> " | Tempo: "
    <> int.to_string(fase.tempo),
  )
  let rota = case fase.dados {
    DadosFase1(e) ->
      encontrar_bifurcacao_fase1(criar_bifurcacoes_fase1(), e.bifurcacao_atual)
    DadosFase3(e) ->
      encontrar_bifurcacao_fase3(
        criar_bifurcacoes_fase3(),
        e.destino_atual,
        e.bifurcacao_atual,
      )
    DadosFase2 -> Error(Nil)
  }
  case rota {
    Ok(b) ->
      list.each(b.placas, fn(p) {
        io.println(simbolo_direcao(p.direcao) <> " " <> p.estacao)
      })
    Error(_) -> Nil
  }
  io.println("Escolha um comando e digite a linha inteira:")
  mostrar_comando("explorar()")
  mostrar_comando("consultar_inventario()")
  mostrar_comando("consultar_pistas()")
  list.each(local.saidas, fn(nome) {
    case verificar_acessibilidade(fase, nome) {
      Ok(True) -> mostrar_comando("mover_para(\"" <> nome <> "\")")
      _ -> Nil
    }
  })
  list.each(local.objetos, fn(obj) {
    case obj.estado {
      Indisponivel | Coletado -> Nil
      _ -> mostrar_comando("interagir_com(\"" <> obj.nome <> "\")")
    }
  })
  case radio_pronto_para_sintonizar(jogo) {
    True -> {
      io.println("Radio: substitua 100 pela frequencia desejada.")
      mostrar_comando("p1(100)")
    }
    False -> Nil
  }
  case gavetas_disponiveis(jogo) {
    True -> {
      io.println("Gavetas: substitua 1a pela coluna e linha desejadas.")
      mostrar_comando("g1(\"1a\")")
    }
    False -> Nil
  }
  mostrar_comando("exit()")
}

fn iniciar_jogo() -> Jogo {
  let jogo =
    Jogo(
      criar_jogador_fase1("Jogador"),
      [criar_fase1(30), criar_fase2(30), criar_fase3(30)],
      1,
      EmAndamento,
    )
  io.println("O Último Trem\n" <> criar_fase1(30).descricao)
  mostrar_menu(jogo)
  jogo
}

fn aplicar_acao(jogo: Jogo, acao: MainMenu) -> Jogo {
  case executar_opcao(jogo, acao) {
    Error(erro) -> {
      io.println(descrever_erro(erro))
      case jogo.situacao {
        EmAndamento -> mostrar_menu(jogo)
        _ -> Nil
      }
      jogo
    }
    Ok(#(novo, Encerrar)) -> {
      io.println(
        "Partida encerrada. Para recomeçar, digite let jogo = iniciar()",
      )
      Jogo(..novo, situacao: Encerrada)
    }
    Ok(#(novo, Mostrar(texto))) -> {
      io.println(texto)
      case novo.situacao {
        EmAndamento -> {
          case novo.fase_atual != jogo.fase_atual {
            True -> {
              let assert Ok(fase) = obter_fase_atual(novo)
              io.println(fase.descricao)
            }
            False -> Nil
          }
          mostrar_menu(novo)
        }
        Derrota -> {
          let assert Ok(fase) = obter_fase_atual(novo)
          case fase.tempo <= 0 {
            True -> io.println("O tempo acabou.")
            False -> Nil
          }
          io.println("Para recomeçar, digite let jogo = iniciar()")
        }
        _ -> io.println("Para recomeçar, digite let jogo = iniciar()")
      }
      novo
    }
  }
}

pub fn main() {
  io.println(
    "O Último Trem — no painel de interações, digite: let jogo = iniciar()",
  )
  io.println("O menu mostra os comandos disponíveis a cada jogada.")
}

// O console imprime o valor de cada comando. A função guarda o jogo
// e evita listar todos os objetos das três fases depois de cada ação.
pub opaque type Partida {
  Partida(continuar: fn(MainMenu) -> Partida)
}

fn guardar_partida(jogo: Jogo) -> Partida {
  Partida(fn(acao) { guardar_partida(aplicar_acao(jogo, acao)) })
}

pub fn iniciar() -> Partida {
  guardar_partida(iniciar_jogo())
}

pub fn jogar(partida: Partida, acao: MainMenu) -> Partida {
  partida.continuar(acao)
}
