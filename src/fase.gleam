import gleam/list
import ambiente.{type Ambiente}

pub type Fase {
  Fase(
    id: Int,
    tempo: Int,
    descricao: String,
    ambiente_inicial: String,
    ambientes: List(ambiente.Ambiente),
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
  EstadoFase1(
    bifurcacao_atual: Int,
    estacao_atual: String,
  )
}

pub type EstadoFase3 {
  EstadoFase3(
    destino_atual: Int,
    bifurcacao_atual: Int,
    estacao_atual: String,
  )
}

// Mostra a descricao da *fase* e suas opcoes de redirecionamento
pub fn explorar_fase(fase: Fase) -> String {
  "==== FASE " <> string.from_int(fase.id) <> " ====  \n \"" <> fase.descricao <> "\""
}

// Diminui o tempo limite da *fase*
pub fn gastar_tempo(fase: Fase) -> Fase {
  case fase.tempo > 0 {
    True -> Fase(..fase, tempo: fase.tempo - 1)
    False -> fase
  }
}

// Encontra se um ambiente esta entre *ambientes*
pub fn buscar_ambiente(fase: Fase, nome: String) -> Result(ambiente.Ambiente, Nil) {
  buscar_ambiente_fase(fase.ambientes, nome)
}

pub fn buscar_ambiente_fase(ambientes: List(ambiente.Ambiente), nome: String) -> Result(ambiente.Ambiente, Nil) {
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
pub fn atualizar_ambiente(fase: Fase, novo_ambiente: ambiente.Ambiente) -> Result(Fase, Nil) {
  case buscar_ambiente(fase, novo_ambiente.nome) {
    Error(Nil) -> Error(Nil)

    Ok(_) -> {
      let novos_ambientes = list.map(
        fase.ambientes,
        fn(ambiente) {
          case ambiente.nome == novo_ambiente.nome {
            True -> novo_ambiente
            False -> ambiente
          }
        },
      )

      Ok(Fase(..fase, ambientes: novos_ambientes))
    }
  }
}

pub fn concluir_fase(fase: Fase) -> Fase {
  Fase(..fase, concluida: True)
}
