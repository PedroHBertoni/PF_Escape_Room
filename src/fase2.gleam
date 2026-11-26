//// Modulo responsavel pelos objetos, ambientes e estado inicial da Fase 2
import ambiente
import fase
import jogador
import objeto


/// Cria objetos coletaveis que adicionam o proprio nome ao inventario
pub fn item_coletavel(nome: String, descricao: String) -> objeto.Objeto {
  objeto.Objeto(nome: nome, descricao: descricao, interacao: objeto.acao_coletar(nome), estado: objeto.Coletavel)
}

/// Cria objetos cuja interacao apresenta uma mensagem e nao altera o jogador
pub fn objeto_informativo(nome: String, descricao: String, mensagem: String) -> objeto.Objeto {
  objeto.Objeto(nome: nome, descricao: descricao, interacao: fn(player) { player }, estado: objeto.Interagivel(mensagem))
}

// ----------------- Plataforma -----------------
pub fn corda() -> objeto.Objeto {
  item_coletavel("Pedaco de Corda", "Uma corda largada sobre uma mesa de canto.",)
}

pub fn pe_de_cabra() -> objeto.Objeto {
  item_coletavel("Pe de Cabra", "Um pe de cabra largado sobre uma mesa de canto.")
}

pub fn placa_de_sinalizacao() -> objeto.Objeto {
  objeto_informativo("Placa de Sinalizacao", "Uma placa de sinalizacao, numa pilastra, acesa e meio solta.", "Voce joga agua na placa a desligando. Por que voce fez isso? Ninguem sabe.")
}

pub fn banco_rachado() -> objeto.Objeto {
  objeto_informativo("Banco Rachado", "É possível sentar nele, bem no cantinho.", "Ao se sentar bem no cantinho, voce ouve muitas batidas irritadas em uma porta proxima.")
}

pub fn luvas_de_borracha() -> objeto.Objeto {
  item_coletavel("Luvas de Borracha", "Um par de luvas de borracha deixado no chão pelo servico de limpeza.",)
}

/// A porta de madeira exige o pe de cabra e libera a Sala dos Funcionarios.
pub fn porta_de_madeira() -> objeto.Objeto {
  objeto.Objeto(
    nome: "Porta de Madeira",
    descricao: "Uma porta de madeira resistente impede a entrada na Sala dos Funcionarios.",
    interacao: fn(player) { player },
    estado: objeto.DesbloqueiaAmbiente("Pe de Cabra", "Sala dos Funcionarios", objeto.Indisponivel)
  )
}

pub fn porta_de_metal() -> objeto.Objeto {
  objeto.Objeto(
    nome: "Porta de Metal",
    descricao: "Uma porta de metal com uma fechadura antiga impede o acesso aos escombros.",
    interacao: fn(player) { player },
    estado: objeto.DesbloqueiaAmbiente("Chave Enferrujada", "Escombros", objeto.Indisponivel)
  )
}

pub fn plataforma() -> ambiente.Ambiente {
  ambiente.Ambiente(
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
pub fn fax() -> objeto.Objeto {
  let mensagem = "Por Deus que essa mensagem chegue a voce condutora, a chave para libertar os sobreviventes esta na gaveta 6f."
  let pista = "A chave esta na gaveta 6f."

  objeto.Objeto(
    nome: "Fax",
    descricao: "Um aparelho de fax antigo. Sua tomada esta desconectada e desencapada em uma poca no canto da sala.",
    interacao: objeto.acao_ler_mensagem(pista),
    estado: objeto.Quebrado("Luvas de Borracha", objeto.Interagivel(mensagem)),
  )
}

/// Para abrir uma gaveta, acesse pelo menu
pub fn gavetas() -> objeto.Objeto {
  objeto.Objeto(
    nome: "Gavetas",
    descricao: "Uma prateleira com 9 colunas numeradas de 1 a 9 e 6 linhas identificadas de a ate f.",
    interacao: fn(player) { player },
    estado: objeto.Reutilizavel,
  )
}

/// Processa o codigo informado. Na gaveta 6f coleta uma chave
pub fn abrir_gaveta(codigo: String, player: jogador.Jogador) -> #(jogador.Jogador, String) {
  case codigo {
    "6f" -> {
      case jogador.possui_obj(player, "Chave Enferrujada") {
        True -> #(player, "Voce ja coletou a chave enferrujada da gaveta 6f.")
        False -> #(jogador.adicionar_obj(player, "Chave Enferrujada"), "Na gaveta 6f, voce encontrou e coletou uma chave enferrujada.")
      }
    }
    _ -> #(player, "Apenas poeira e papelada.")
  }
}

pub fn computador() -> objeto.Objeto {
  objeto_informativo("Computador", "Um computador velho esta sobre uma mesa, talvez tenha algo importante nele.", "Depois de esperar o computador ligar, voce percebe que nao sabe a senha e decide desliga-lo.",
  )
}

pub fn sala_dos_funcionarios() -> ambiente.Ambiente {
  ambiente.Ambiente(
    nome: "Sala dos Funcionarios",
    descricao: "Seu interior parece estar praticamente seco, mas nao temos tempo de sobra.",
    objetos: [
      fax(),
      gavetas(),
      computador(),
    ],
    saidas: ["Plataforma"],
    acessivel: False,
  )
}

// ----------------- Escombros -----------------
pub fn janela() -> objeto.Objeto {
  objeto_informativo("Janela", "Uma janela completamente embacada esta na parede dos escombros.", "Voce tenta limpar a janela, mas ela continua completamente embacada.")
}

pub fn escombros() -> ambiente.Ambiente {
  ambiente.Ambiente(
    nome: "Escombros",
    descricao: "Voce pode ouvir um barulho ensurdecedor de batidas na porta.",
    objetos: [janela()],
    saidas: ["Plataforma"],
    acessivel: False,
  )
}

// ----------------- Criacao Ambientes -----------------
pub fn criar_ambientes() -> List(ambiente.Ambiente) {
  [plataforma(), sala_dos_funcionarios(), escombros()]
}

// ----------------- Criacao Fase -----------------
pub fn criar_fase2(tempo: Int) -> fase.Fase {
  fase.Fase(
    id: 2,
    tempo: tempo,
    descricao: "Voce chegou na estacao Salvador, mas nao consegue encontrar os cidadaos que veio resgatar da enchente. A agua embaixo dos seus pes esta subindo! Encontre-os e traga-os para o trem rapidamente!",
    ambiente_inicial: "Plataforma",
    ambientes: criar_ambientes(),
    concluida: False,
    dados: fase.DadosFase2,
  )
}
