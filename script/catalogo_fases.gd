class_name CatalogoFases
extends RefCounted

## Configuração de cada fase, seguindo o GDD (introduzir -> combinar -> testar).
## Os inimigos surgem em posições aleatórias. Para balancear, mexa na duração, no ritmo
## (intervalo entre inimigos) e nos pesos do sorteio de cada fase.

const BATEDOR := preload("res://data/batedor.tres")
const SERPENTE := preload("res://data/serpente.tres")
const BASTIAO := preload("res://data/bastiao.tres")
const ASTEROIDE := preload("res://data/asteroide.tres")
const ASTEROIDE_MEDIO := preload("res://data/asteroide_medio.tres")
const ASTEROIDE_GRANDE := preload("res://data/asteroide_grande.tres")

const TIRO_DUPLO := preload("res://data/tiro_duplo.tres")
const TIRO_TRIPLO := preload("res://data/tiro_triplo.tres")
const ESCUDO := preload("res://data/escudo.tres")
const AJUDANTE := preload("res://data/ajudante.tres")

const SENTINELA := preload("res://scenes/sentinela.tscn")
const CEIFADOR := preload("res://scenes/ceifador.tscn")
const COLMEIA := preload("res://scenes/colmeia.tscn")

const CENARIOS := "res://assets/arte/06_cenarios/"
## Velocidades das camadas (px/s): fundo distante, camada do meio, camada mais próxima.
const VELOCIDADE_FUNDO := 20.0
const VELOCIDADE_MEIO := 50.0
const VELOCIDADE_PERTO := 110.0

const MUSICA_FASE_1 := preload("res://assets/audio/musicas/fase_1.wav")
const MUSICA_FASE_2 := preload("res://assets/audio/musicas/fase_2.wav")
const MUSICA_FASE_3 := preload("res://assets/audio/musicas/fase_3.wav")
const MUSICA_CHEFE := preload("res://assets/audio/musicas/chefe.wav")


## Órbita da Terra: só Batedores. Ensina a mover, atirar e desviar.
static func fase_1() -> DadosFase:
	var fase := DadosFase.new()
	fase.nome = "Fase 1: Órbita da Terra"
	fase.cor_fundo = Color("#0d1b3a")
	fase.cor_estrelas = Color("#9fc5ff")
	fase.camadas_do_cenario.assign(_cenario("fase1_fundo", "fase1_estrelas_longe", "fase1_estrelas_perto"))
	fase.frase_de_abertura = "A defesa orbital caiu.\nO último caça decola."
	fase.poderes.assign([TIRO_DUPLO, TIRO_TRIPLO])
	fase.chefe = SENTINELA
	fase.musica = MUSICA_FASE_1
	fase.musica_chefe = MUSICA_CHEFE
	fase.duracao_segundos = 115.0
	fase.intervalo_inicial_segundos = 1.4
	fase.intervalo_final_segundos = 0.8
	fase.inimigos_sorteados.assign(_sorteio({BATEDOR: 100}))
	return fase


## Cinturão de asteroides: Batedores e Serpentes. Ensina o movimento lateral.
## Asteroides em 3 tamanhos (pequeno, médio e grande: mais vida e pontos) atravessam o caminho como perigo extra.
static func fase_2() -> DadosFase:
	var fase := DadosFase.new()
	fase.nome = "Fase 2: Cinturão de asteroides"
	fase.cor_fundo = Color("#2a1a12")
	fase.cor_estrelas = Color("#ffcf9f")
	fase.camadas_do_cenario.assign(_cenario("fase2_fundo", "fase2_estrelas_longe", "fase2_rochas"))
	fase.frase_de_abertura = "A frota recua para o cinturão\nde asteroides e se esconde\nentre as rochas."
	fase.poderes.assign([ESCUDO, AJUDANTE])
	fase.chefe = CEIFADOR
	fase.musica = MUSICA_FASE_2
	fase.musica_chefe = MUSICA_CHEFE
	fase.duracao_segundos = 165.0
	fase.intervalo_inicial_segundos = 1.2
	fase.intervalo_final_segundos = 0.6
	fase.inimigos_sorteados.assign(_sorteio({
		BATEDOR: 54, SERPENTE: 42,
		ASTEROIDE: 2, ASTEROIDE_MEDIO: 1, ASTEROIDE_GRANDE: 1,
	}))
	return fase



## Nave-Mãe: os três inimigos. Ensina tiros inimigos e prioridade de alvos:
## os Bastiões (lentos, 3 de vida, atiram) surgem no meio de Batedores e Serpentes rápidos.
static func fase_3() -> DadosFase:
	var fase := DadosFase.new()
	fase.nome = "Fase 3: Nave-Mãe"
	fase.cor_fundo = Color("#2b0d24")
	fase.cor_estrelas = Color("#ff9fd8")
	fase.camadas_do_cenario.assign(_cenario("fase3_fundo", "fase3_estrelas_longe", "fase3_estruturas"))
	fase.frase_de_abertura = "A Nave-Mãe Colmeia\nse aproxima da Terra.\nÉ agora ou nunca."
	fase.poderes.assign([TIRO_DUPLO, TIRO_TRIPLO, ESCUDO, AJUDANTE])
	fase.chefe = COLMEIA
	fase.musica = MUSICA_FASE_3
	fase.musica_chefe = MUSICA_CHEFE
	fase.duracao_segundos = 150.0
	fase.intervalo_inicial_segundos = 1.3
	fase.intervalo_final_segundos = 0.7
	fase.inimigos_sorteados.assign(_sorteio({BATEDOR: 50, SERPENTE: 20, BASTIAO: 30}))
	return fase


## Monta as 3 camadas do cenário a partir dos nomes dos SVGs em assets/arte/06_cenarios/.
static func _cenario(arquivo_fundo: String, arquivo_meio: String, arquivo_perto: String) -> Array[DadosCamadaCenario]:
	var camadas: Array[DadosCamadaCenario] = []
	for par in [[arquivo_fundo, VELOCIDADE_FUNDO], [arquivo_meio, VELOCIDADE_MEIO], [arquivo_perto, VELOCIDADE_PERTO]]:
		var camada := DadosCamadaCenario.new()
		camada.textura = load(CENARIOS + par[0] + ".svg")
		camada.velocidade_px_por_segundo = par[1]
		camadas.append(camada)
	return camadas


## Monta a lista do sorteio: cada tipo entra tantas vezes quanto o seu peso.
## Aqui os pesos de cada fase somam 100, então valem como porcentagem de chance.
static func _sorteio(pesos: Dictionary) -> Array[DadosInimigo]:
	var lista: Array[DadosInimigo] = []
	for tipo: DadosInimigo in pesos:
		for _repeticao in int(pesos[tipo]):
			lista.append(tipo)
	return lista
