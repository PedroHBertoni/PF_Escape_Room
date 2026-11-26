//// Modulo responsavel pelos objetos, ambientes e estado inicial da Fase 3
import ambiente
import bifurcacao
import fase
import jogador
import objeto

// ----------------- Cadastro dos personagens -----------------

// Cria personagens que apresentam dialogos e registram suas falas como pistas
fn personagem(nome: String, descricao: String, mensagem: String) -> objeto.Objeto {
  objeto.Objeto(
    nome: nome,
    descricao: descricao,
    interacao: objeto.acao_ler_mensagem(mensagem),
    estado: objeto.Interagivel(mensagem),
  )
}

// ----------------- Cadastro das bifurcacoes -----------------

fn criar_placa(direcao: bifurcacao.Direcao, estacao: String, tipo: bifurcacao.TipoRota) -> bifurcacao.Placa {
  bifurcacao.Placa(direcao: direcao, estacao: estacao, tipo: tipo)
}

// Destino 1: Água Clara
fn bifurcacao_1_1() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 1,
    placas: [
      criar_placa(bifurcacao.Frente, "Morro Verde", bifurcacao.SemSaida),
      criar_placa(bifurcacao.Direita, "Cerro Azul", bifurcacao.Segura),
    ],
  )
}

fn bifurcacao_1_2() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 2,
    placas: [
      criar_placa(bifurcacao.Esquerda, "Rio Braco", bifurcacao.Segura),
      criar_placa(bifurcacao.Frente, "Bairro Moraes", bifurcacao.SemSaida),
      criar_placa(bifurcacao.Direita, "Indigo Sul", bifurcacao.SemSaida),
    ],
  )
}

fn bifurcacao_1_3() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 3,
    placas: [
      criar_placa(bifurcacao.Esquerda, "Rodrigo Alves", bifurcacao.SemSaida),
      criar_placa(bifurcacao.Frente, "Praca Verde", bifurcacao.Segura),
      criar_placa(bifurcacao.Direita, "Bom Amigo", bifurcacao.SemSaida),
    ],
  )
}

fn bifurcacao_1_4() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 4,
    placas: [
      criar_placa(bifurcacao.Frente, "Campo Belo", bifurcacao.SemSaida),
      criar_placa(bifurcacao.Direita, "Agua Clara", bifurcacao.Segura),
    ],
  )
}

// Destino 2: Trevo Urbano
fn bifurcacao_2_1() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 1,
    placas: [
      criar_placa(bifurcacao.Esquerda, "Praca Verde", bifurcacao.SemSaida),
      criar_placa(bifurcacao.Frente, "Ouro Branco", bifurcacao.Segura),
    ],
  )
}

fn bifurcacao_2_2() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 2,
    placas: [
      criar_placa(bifurcacao.Esquerda, "Morro Baixo", bifurcacao.SemSaida),
      criar_placa(bifurcacao.Frente, "Centro Industrial", bifurcacao.SemSaida),
      criar_placa(bifurcacao.Direita, "Ouro Branco", bifurcacao.Segura),
    ],
  )
}

fn bifurcacao_2_3() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 3,
    placas: [
      criar_placa(bifurcacao.Esquerda, "Porteira Leste", bifurcacao.SemSaida),
      criar_placa(bifurcacao.Frente, "Ferreira Costa", bifurcacao.Segura),
    ],
  )
}

fn bifurcacao_2_4() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 4,
    placas: [
      criar_placa(bifurcacao.Esquerda, "Porteira Leste", bifurcacao.SemSaida),
      criar_placa(bifurcacao.Frente, "Sitio Baixo", bifurcacao.SemSaida),
      criar_placa(bifurcacao.Direita, "Cortez Montes", bifurcacao.Segura),
    ],
  )
}

fn bifurcacao_2_5() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 5,
    placas: [
      criar_placa(bifurcacao.Esquerda, "Centro Industrial", bifurcacao.SemSaida),
      criar_placa(bifurcacao.Frente, "Trevo Urbano", bifurcacao.Segura),
      criar_placa(bifurcacao.Direita, "Vila Nova", bifurcacao.SemSaida),
    ],
  )
}

// Destino 3: Estacao Acara
fn bifurcacao_3_1() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 1,
    placas: [
      criar_placa(bifurcacao.Esquerda, "Palmeiras", bifurcacao.SemSaida),
      criar_placa(bifurcacao.Frente, "Aurora", bifurcacao.Segura),
      criar_placa(bifurcacao.Direita, "Esperanca", bifurcacao.SemSaida),
    ],
  )
}

fn bifurcacao_3_2() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 2,
    placas: [
      criar_placa(bifurcacao.Frente, "Horizonte", bifurcacao.Segura),
      criar_placa(bifurcacao.Direita, "Sao Miguel", bifurcacao.SemSaida),
    ],
  )
}

fn bifurcacao_3_3() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 3,
    placas: [
      criar_placa(bifurcacao.Esquerda, "Estacao Central", bifurcacao.Segura),
      criar_placa(bifurcacao.Frente, "Parque das Aguas", bifurcacao.SemSaida),
      criar_placa(bifurcacao.Direita, "Vila Industrial", bifurcacao.SemSaida),
    ],
  )
}

fn bifurcacao_3_4() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 4,
    placas: [
      criar_placa(bifurcacao.Frente, "Estacao Flores", bifurcacao.Segura),
      criar_placa(bifurcacao.Direita, "Novo Horizonte", bifurcacao.SemSaida),
    ],
  )
}

fn bifurcacao_3_5() -> bifurcacao.Bifurcacao {
  bifurcacao.Bifurcacao(
    numero: 5,
    placas: [
      criar_placa(bifurcacao.Esquerda, "Acara", bifurcacao.Segura),
      criar_placa(bifurcacao.Frente, "Sao Bento", bifurcacao.SemSaida),
      criar_placa(bifurcacao.Direita, "Estacao Industrial", bifurcacao.SemSaida),
    ],
  )
}

pub fn criar_bifurcacoes() -> List(bifurcacao.Bifurcacao) {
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
fn encontrar_bifurcacao(bifurcacoes: List(bifurcacao.Bifurcacao), destino: Int, numero: Int) -> Result(bifurcacao.Bifurcacao, Nil) {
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

fn encontrar_por_indice(bifurcacoes: List(bifurcacao.Bifurcacao), indice: Int) -> Result(bifurcacao.Bifurcacao, Nil) {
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
fn encontrar_placa(placas: List(bifurcacao.Placa), direcao: bifurcacao.Direcao) -> Result(bifurcacao.Placa, Nil) {
  case placas {
    [] -> Error(Nil)
    [atual, ..restantes] ->
      case atual.direcao == direcao {
        True -> Ok(atual)
        False -> encontrar_placa(restantes, direcao)
      }
  }
}

// Mecanica de escolha das rotas
pub type ResultadoRota {
  RotaCorreta(estado: fase.EstadoFase3, mensagem: String)
  RotaIncorreta(mensagem: String)
  RotaNaoMapeada(mensagem: String)
}

// Nomeia as alavancas da locomotiva
pub fn nome_alavanca(direcao: bifurcacao.Direcao) -> String {
  case direcao {
    bifurcacao.Esquerda -> "Alavanca Esquerda"
    bifurcacao.Frente -> "Alavanca Frente"
    bifurcacao.Direita -> "Alavanca Direita"
  }
}

// Identifica a direcao a partir do nome da alavanca
pub fn direcao_da_alavanca(nome: String) -> Result(bifurcacao.Direcao, Nil) {
  case nome {
    "Alavanca Esquerda" -> Ok(bifurcacao.Esquerda)
    "Alavanca Frente" -> Ok(bifurcacao.Frente)
    "Alavanca Direita" -> Ok(bifurcacao.Direita)
    _ -> Error(Nil)
  }
}

// Cria as alavancas utilizadas nas bifurcacoes.
pub fn alavanca(direcao: bifurcacao.Direcao) -> objeto.Objeto {
  objeto.Objeto(
    nome: nome_alavanca(direcao),
    descricao: "Uma alavanca utilizada para escolher a direcao dos trilhos.",
    interacao: fn(player) { player },
    estado: objeto.Reutilizavel,
  )
}

// Consulta a bifurcacao atual e verifica a direcao escolhida.
pub fn escolher_direcao(estado: fase.EstadoFase3, direcao: bifurcacao.Direcao) -> ResultadoRota {
  case encontrar_bifurcacao(criar_bifurcacoes(), estado.destino_atual, estado.bifurcacao_atual) {
    Error(Nil) -> RotaNaoMapeada("Nao existe uma bifurcacao cadastrada para essa posicao.")
    Ok(bifurcacao_atual) ->

    case encontrar_placa(bifurcacao_atual.placas, direcao) {
      Error(Nil) -> RotaNaoMapeada("Nao existe uma placa nessa direcao.")
      Ok(placa) ->
        case placa.tipo {
          bifurcacao.Segura -> {
            let limite = limite_bifurcacao(estado.destino_atual)
            let novo_estado = case estado.bifurcacao_atual == limite {
                True ->
                  case estado.destino_atual {
                    1 -> fase.EstadoFase3(destino_atual: 2, bifurcacao_atual: 1, estacao_atual: placa.estacao)
                    2 -> fase.EstadoFase3(destino_atual: 3, bifurcacao_atual: 1, estacao_atual: placa.estacao)
                    _ -> fase.EstadoFase3(destino_atual: 3, bifurcacao_atual: 6, estacao_atual: placa.estacao)
                  }

                False -> fase.EstadoFase3(..estado, bifurcacao_atual: estado.bifurcacao_atual + 1, estacao_atual: placa.estacao)
              }

              RotaCorreta(novo_estado, "Voce avancou para " <> placa.estacao <> ".")
            }

            bifurcacao.Alagada -> RotaIncorreta("Este caminho esta alagado! Voce precisou retornar a bifurcacao.")
            bifurcacao.SemSaida -> RotaIncorreta("Este caminho nao e seguro! Voce precisou retornar a bifurcacao.")
          }
      }
  }
}

// ----------------- Destino 1 -----------------
pub fn jovem_perdido() -> objeto.Objeto {
  personagem(
    "Jovem Perdido",
    "Um homem jovem e relativamente calmo. Ele parece meio perdido sobre onde estamos indo.",
    "Aonde estamos indo? Agua Clara? Ah... eu sempre pegava a menor via quando pequeno. Minha mae me ensinou uma cantiga para eu nao me perder nas conexoes: ceu azul, nuvens brancas, grama verde e agua clara. E tudo tao lindo que nunca acaba!",
  )
}

pub fn senhora_preocupada() -> objeto.Objeto {
  personagem(
    "Senhora Preocupada",
    "Uma mulher idosa com semblante gentil. Ela parece estar preocupada com alguma coisa.",
    "Ai meu Senhor, me prometa que vamos sair daqui com seguranca! Meus netos... estou tao preocupada com eles! Meus docinhos so pegaram o trem de resgate por Praca Verde horas atras, antes da agua tomar tudo por la... mas mesmo assim meu coracao nao se aquieta!",
  )
}

pub fn jovem_desatenta() -> objeto.Objeto {
  personagem(
    "Jovem Desatenta",
    "Uma mulher jovem e meio confusa sobre a situacao atual.",
    "Eu vim da regiao de Bom Amigo para pegar esse trem e me encontrar com alguns amigos que se refugiaram. Se eu sei de algo? Acho que vi algo na TV sobre o Centro Industrial estar suuuper alagado antes de eu vir aqui. Ah, essa regiao se passa depois de Agua Clara, ne? Perdão, ainda estou um pouco confusa. Inclusive, a minha regiao esta bem por enquanto!",
  )
}

pub fn cachorro() -> objeto.Objeto {
  personagem(
    "Cachorro",
    "Um cachorro esta parado em meio a multidao. Ele nao parece ter dono e olha para voce.",
    "AU AU! AU! AU AU AU! AU AU!",
  )
}

// ----------------- Destino 2 -----------------
pub fn senhora_confusa() -> objeto.Objeto {
  personagem(
    "Senhora Confusa",
    "Uma senhora de boas vestimentas.",
    "Meu filho mora perto da Praca Verde. Ele disse que os trens voltaram a passar normalmente por la depois de uma interdicao! Ele me disse que era para trocar os trilhos. Mas, pensando bem, nao me lembro se estava falando de antes ou depois das obras. Faz meses que nao o vejo.",
  )
}

pub fn trabalhador_cansado() -> objeto.Objeto {
  personagem(
    "Trabalhador Cansado",
    "Um homem com ar de exausto. Ele parece nao ter dormido por dias.",
    "Eu estava numa manutencao de trilho numa regiao aqui perto ontem a noite. Com o tanto de chuva, a gente nao conseguiu consertar o trecho. Isso ja vai fazer semanas. Droga, eu nao aguento mais ter que viajar ate la todo dia!",
  )
}

pub fn mulher_calma() -> objeto.Objeto {
  personagem(
    "Mulher Calma",
    "Uma mulher com um semblante calmo, apesar da situacao.",
    "Hm, eu nao sei nada sobre ferrovias. So comecei a andar de trem recentemente, antes de todo esse desastre de chuvas e alagamentos. So fui descobrir que podia entrar no Centro Industrial pela Porteira Leste ha pouco tempo! Eu teria poupado tempo se soubesse disso antes. As duas estacoes sao grudadas uma na outra, entao nao tenho certeza.",
  )
}

pub fn senhor_observador() -> objeto.Objeto {
  personagem(
    "Senhor Observador",
    "Um homem idoso que parece ter uma otima intuicao.",
    "Passei pelo Morro Baixo hoje cedo e vi gente pela estacao! Todos estavam bem dispostos, mas nao pareciam esperar nenhum trem. Tambem tinha algumas maquinas e caminhoes, uma baita movimentacao... ninguem podia chegar perto de la.",
  )
}

pub fn homem_informado() -> objeto.Objeto {
  personagem(
    "Homem Informado",
    "Um homem que parece estudioso e muito bem informado.",
    "Voce ouviu falar que o terreno proximo a Vila Nova vem tendo movimentacoes no solo? Nao houve desmoronamento completo, mas ha risco de acontecer. Aquela regiao e extremamente sensivel a infiltracao de agua.",
  )
}

pub fn homem_confuso() -> objeto.Objeto {
  personagem(
    "Homem Confuso",
    "Um homem meio assustado pelo desastre. Parece que ja se locomoveu bastante pela regiao.",
    "Eu estava indo para Cortez Montes, mas me mandaram esperar. Depois, um funcionario disse que a linha estava funcionando. Nao sei se era a linha de ida ou de volta. So sei que vi o trem seguindo pela direita dele.",
  )
}

pub fn mae_exausta() -> objeto.Objeto {
  personagem(
    "Mãe Exausta",
    "Uma mulher tentando acalmar seu bebe. Ela parece muito cansada e preocupada.",
    "BUAAAAAH! BUAAAAAH! Ai, ceus... me perdoe! Nao estou conseguindo acalmar meu bebe. Essa situacao esta muito estressante para nos!",
  )
}

// ----------------- Destino 3 -----------------
pub fn mulher_tensa() -> objeto.Objeto {
  personagem(
    "Mulher Tensa",
    "Uma mulher um pouco tensa. Ao seu lado esta uma garotinha que se esconde por timidez.",
    "Sabe, minha filha estuda perto da Vila Esperanca. A escola mandou todo mundo embora mais cedo, mas os funcionarios estavam preocupados mesmo era com a avenida que passa atras do predio. Sempre que chove muito, aquela parte fica cheia de agua. Dessa vez, parece que nem deu tempo de esperar a chuva passar.",
  )
}

pub fn trabalhador_ferroviario() -> objeto.Objeto {
  personagem(
    "Trabalhador Ferroviario",
    "Um homem de baixa estatura. Ele parece ter trazido bastante equipamento.",
    "Eu fazia manutencao perto da Estacao Sao Miguel. Tinha um pessoal trabalhando por la quando comecou a chover forte. Um colega comentou que os trilhos daquele trecho ja estavam apresentando problemas. A agua comecou a subir muito rapido, e ninguem conseguiu terminar o servico.",
  )
}

pub fn senhor_sorridente() -> objeto.Objeto {
  personagem(
    "Senhor Sorridente",
    "Um homem idoso com uma expressao serena e amavel.",
    "Meu irmao mora perto do Jardim das Palmeiras. Ele sempre pega aquele trem que passa pela linha da esquerda, mas hoje me ligou dizendo que precisou sair de casa as pressas. A agua ja tinha passado da altura do portao. A rua de acesso a estacao tambem estava ficando complicada.",
  )
}

pub fn estudante_universitaria() -> objeto.Objeto {
  personagem(
    "Estudante Universitaria",
    "Uma jovem estudante universitaria.",
    "Meu namorado mora perto do Parque das Aguas. Ele me mandou uma mensagem dizendo que conseguiu sair antes de a ponte ficar interditada. A mae dele ficou para tras porque nao queria abandonar a casa. Ele disse que estava tentando chegar a estacao, mas nao sabia se ainda dava para passar por la.",
  )
}

pub fn adolescente() -> objeto.Objeto {
  personagem(
    "Estudante Adolescente",
    "Um adolescente meio afobado, acompanhado pelos pais.",
    "Ontem ouvi de um amigo que o nivel da agua ia aumentar perigosamente em Horizonte... ou era Novo Horizonte? Nao lembro qual delas. Antes de vir aqui, estava conversando com minha amiga que mora perto da Vila Industrial. Ela disse que logo teria que evacuar porque os niveis mais baixos ja foram alagados por aquela regiao.",
  )
}

pub fn passageiro_atento() -> objeto.Objeto {
  personagem(
    "Passageiro Atento",
    "Um jovem atento aos arredores. Parece que se preparou bem antes de vir para ca.",
    "Ainda bem que ouvi os alertas ontem e ja arrumei todas as minhas coisas! Me mudei recentemente da Estacao Industrial. Aquela regiao e muito baixa, e as estradas eram muito esquisitas. Espero que a enchente nao destrua elas!",
  )
}

// ----------------- Evento: Reunir a familia -----------------

pub fn mae_desesperada() -> objeto.Objeto {
  personagem(
    "Mãe Desesperada",
    "Uma mulher desesperada procurando por alguem em meio aos passageiros.",
    "Ola, condutor... por acaso voce viu o meu filho? Eu embarquei com ele, mas conforme a movimentacao aqui aumentava, acabei perdendo ele de vista! Nao estou achando ele e nao sei mais o que fazer. Poderia me ajudar a encontra-lo, por favor?",
  )
}

pub fn crianca_perdida() -> objeto.Objeto {
  objeto.Objeto(
    nome: "Crianca Perdida",
    descricao: "Um garotinho choroso esta sozinho, assustado e procurando pela mae.",
    interacao: objeto.acao_coletar("Crianca Perdida"),
    estado: objeto.Coletavel,
  )
}

// ----------------- Criacao -----------------
pub fn vagao_agua_clara() -> ambiente.Ambiente {
  ambiente.Ambiente(
    nome: "Vagao Agua Clara",
    descricao: "O primeiro vagao esta cheio de passageiros que conseguiram embarcar durante o resgate. Converse com eles para descobrir quais trilhos estao seguros.",
    objetos: [
      jovem_perdido(),
      senhora_preocupada(),
      jovem_desatenta(),
      cachorro(),
      alavanca(bifurcacao.Esquerda),
      alavanca(bifurcacao.Frente),
      alavanca(bifurcacao.Direita),
    ],
    saidas: ["Vagao Trevo Urbano"],
    acessivel: True,
  )
}

pub fn vagao_trevo_urbano() -> ambiente.Ambiente {
  ambiente.Ambiente(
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
      alavanca(bifurcacao.Esquerda),
      alavanca(bifurcacao.Frente),
      alavanca(bifurcacao.Direita),
    ],
    saidas: ["Vagao Agua Clara", "Vagao Estacao Acara"],
    acessivel: True,
  )
}

pub fn vagao_estacao_acara() -> ambiente.Ambiente {
  ambiente.Ambiente(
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
      alavanca(bifurcacao.Esquerda),
      alavanca(bifurcacao.Frente),
      alavanca(bifurcacao.Direita),
    ],
    saidas: ["Vagao Trevo Urbano"],
    acessivel: True,
  )
}

pub fn criar_ambientes() -> List(ambiente.Ambiente) {
  [
    vagao_agua_clara(),
    vagao_trevo_urbano(),
    vagao_estacao_acara(),
  ]
}

// ----------------- Criacao da fase -----------------

pub fn estado_inicial_fase3() -> fase.EstadoFase3 {
  fase.EstadoFase3(
    destino_atual: 1,
    bifurcacao_atual: 1,
    estacao_atual: "Salvador",
  )
}

pub fn criar_fase3(tempo: Int) -> fase.Fase {
  let dados = estado_inicial_fase3()

  fase.Fase(
    id: 3,
    tempo: tempo,
    descricao: "Os sobreviventes lotaram a locomotiva, voce precisa conduzi-los ate um abrigo seguro. Converse com os passageiros, deduza as condicoes das regioes e escolha cuidadosamente as rotas. Uma escolha errada ja basta...",
    ambiente_inicial: "Vagao Agua Clara",
    ambientes: criar_ambientes(),
    concluida: False,
    dados: fase.DadosFase3(dados),
  )
}

pub fn criar_jogador(nome: String) -> jogador.Jogador {
  jogador.Jogador(
    nome: nome,
    local: "Vagao Agua Clara",
    inventario: [],
    pistas: [],
  )
}
