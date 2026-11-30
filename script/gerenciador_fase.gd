class_name GerenciadorFase
extends Node

## Faz os inimigos comuns surgirem em posições aleatórias durante a fase.
## O ritmo começa devagar e acelera até o fim do tempo da fase; depois disso
## o chefe pode entrar (a cena principal espera a tela esvaziar).

signal spawn_solicitado(dados: DadosInimigo, posicao: Vector2)
signal roteiro_concluido  # o tempo de surgimento da fase acabou

const LARGURA_DA_TELA := 480.0
const MARGEM_LATERAL_MINIMA := 30.0
const ALTURA_DE_ENTRADA_EXTRA := 10.0
const ATRASO_DO_PRIMEIRO_INIMIGO_SEGUNDOS := 1.0

var _fase: DadosFase
var _tempo_decorrido_segundos: float = 0.0
var _segundos_ate_o_proximo: float = 0.0
var _ativo: bool = false


func iniciar(fase: DadosFase) -> void:
	_fase = fase
	_tempo_decorrido_segundos = 0.0
	_segundos_ate_o_proximo = ATRASO_DO_PRIMEIRO_INIMIGO_SEGUNDOS
	_ativo = true


func parar() -> void:
	_ativo = false


func _process(delta: float) -> void:
	if not _ativo:
		return

	if _fase.inimigos_sorteados.is_empty():
		push_warning("A fase '%s' não tem inimigos no sorteio." % _fase.nome)
		_encerrar()
		return

	_tempo_decorrido_segundos += delta
	if _tempo_decorrido_segundos >= _fase.duracao_segundos:
		_encerrar()
		return
	var margem_lateral := _margem_lateral_para(onda.tipo_inimigo)
	for posicao in Formacoes.calcular_posicoes(onda, margem_lateral):
		spawn_solicitado.emit(onda.tipo_inimigo, posicao)


	_segundos_ate_o_proximo -= delta
	if _segundos_ate_o_proximo <= 0.0:
		var progresso := _tempo_decorrido_segundos / _fase.duracao_segundos
		_segundos_ate_o_proximo = lerpf(_fase.intervalo_inicial_segundos, _fase.intervalo_final_segundos, progresso)
		_lancar_inimigo_aleatorio()


func _encerrar() -> void:
	_ativo = false
	roteiro_concluido.emit()


func _lancar_inimigo_aleatorio() -> void:
	var tipo: DadosInimigo = _fase.inimigos_sorteados.pick_random()
	var margem := _margem_lateral_para(tipo)
	var posicao_x := randf_range(margem, LARGURA_DA_TELA - margem)
	var posicao_y := -(tipo.tamanho.y / 2.0) - ALTURA_DE_ENTRADA_EXTRA
	spawn_solicitado.emit(tipo, Vector2(posicao_x, posicao_y))


## Inimigos largos ou que oscilam precisam de mais folga nas bordas para não sair da tela.
func _margem_lateral_para(tipo: DadosInimigo) -> float:
	var margem := maxf(MARGEM_LATERAL_MINIMA, tipo.tamanho.x / 2.0 + 10.0)
	if tipo.movimento == DadosInimigo.Movimento.ZIGZAG:
		margem += tipo.amplitude
	return margem
