import gleam/list
import gleam/string
import objeto.{type Objeto, examinar}


pub type Ambiente {
  Ambiente(
    nome: String,
    descricao: String,
    objetos: List(objeto.Objeto),
    saidas: List(String),
    acessivel: Bool,
  )
}

// Enumera cada string de uma *lista*
fn enumera(lista: List(String), index: Int) -> List(String) {
  case lista {
    [] -> []
    [prim, ..resto] -> ["  " <> string.from_int(index) <> ". " <> prim] ++ enumera(resto, index + 1)
  }
}

// Apresenta as informacoes gerais de um *ambi*
pub fn explorar_ambiente(ambiente: Ambiente) -> String {
  let obj_descricoes = list.map(ambiente.objetos, fn(obj) {objeto.examinar(obj)})
  let obj_formatados = case obj_descricoes {
    [] -> "Nenhum objeto aparente."
    _ -> " \n Objetos: " <> string.join(enumera(obj_descricoes, 1), "\n")
  }
  let saidas_formatados = enumera(ambiente.saidas, 1)
  string.join(
    ["---- " <> ambiente.nome <> " ----",
    "\"" <> ambiente.descricao <> "\"",
    obj_formatados,
    " \n Saidas: " <> string.join(saidas_formatados, "\n")], "\n",
  )
}

// Retorna um objeto com *nome* se ele estiver presente no ambiente
pub fn buscar_objeto(ambiente: Ambiente, nome: String) -> Result(objeto.Objeto, Nil) {
  buscar_objeto_lista(ambiente.objetos, nome)
}

fn buscar_objeto_lista(objetos: List(objeto.Objeto), nome: String) -> Result(objeto.Objeto, Nil) {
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
pub fn atualizar_objeto(ambiente: Ambiente, novo_objeto: objeto.Objeto) -> Result(Ambiente, Nil) {
  case buscar_objeto(ambiente, novo_objeto.nome) {
    Error(Nil) -> Error(Nil)

    Ok(_) -> {
      let novos_objetos = list.map(
        ambiente.objetos,
        fn(objeto) {
          case objeto.nome == novo_objeto.nome {
            True -> novo_objeto
            False -> objeto
          }
        },
      )

      Ok(Ambiente(..ambiente, objetos: novos_objetos))
    }
  }
}