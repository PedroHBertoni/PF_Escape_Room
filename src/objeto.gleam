import jogador.{type Jogador, adicionar_obj, adicionar_pista, possui_obj}

pub type Objeto {
  Objeto(
    nome: String,
    descricao: String,
    interacao: fn(jogador.Jogador) -> jogador.Jogador,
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
pub fn interagir(obj: Objeto, player: jogador.Jogador) -> jogador.Jogador {
  obj.interacao(player)
}

// Interação específica
// Coloca um *obj* no inventario do *player*
pub fn acao_coletar(nome_obj: String) -> fn(jogador.Jogador) -> jogador.Jogador {
  fn(player) { jogador.adicionar_obj(player, nome_obj) }
}

// Cria uma funcao de leitura de mensagem com *pista*
pub fn acao_ler_mensagem(pista: String) -> fn(jogador.Jogador) -> jogador.Jogador {
  fn(player) { jogador.adicionar_pista(player, pista) }
}

// Interação específica
// Faz um *obj* quebrado se tornar Disponivel
pub fn consertar(obj: Objeto, player: jogador.Jogador) -> Objeto {
  case obj.estado {
    Quebrado(ferramenta, novo_estado) -> {
      case jogador.possui_obj(player, ferramenta) {
        True -> atualizar_estado(obj, novo_estado)
        False -> obj
      }
    }
    _ -> obj
  }
}
