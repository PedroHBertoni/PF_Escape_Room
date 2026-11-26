
import gleam/io

import fase1
import fase2
import fase3
import unico

pub fn main() {
  // Tempo inicial de cada fase
  let tempo_por_fase = 30

  // Cria o jogador na localização inicial da Fase 1
  let jogador_inicial = fase1.criar_jogador("Jogador")

  // Inicializa as três fases
  let fases = [
    fase1.criar_fase1(tempo_por_fase),
    fase2.criar_fase2(tempo_por_fase),
    fase3.criar_fase3(tempo_por_fase),
  ]

  // Cria o jogo
  let jogo_inicial = unico.Jogo(
    jogador: jogador_inicial,
    fases: fases,
    fase_atual: 1,
    situacao: unico.EmAndamento,
  )

  // Apresenta o ambiente inicial
  io.println("Bem-vindo a O Ultimo Trem!")

  case unico.explorar_atual(jogo_inicial) {
    Ok(descricao) -> io.println(descricao)
    Error(erro) -> io.println(unico.descrever_erro(erro))
  }

  // Apresenta as opções disponíveis
  unico.display_main_menu(jogo_inicial)
}
