class_name DadosFase
extends Resource

@export var nome: String = "Fase"
@export var cor_fundo: Color = Color("#14102b")
@export var cor_estrelas: Color = Color("#c9d6ff")
## Camadas do cenário, da mais distante para a mais próxima. Vazio = fundo de estrelas em código.
@export var camadas_do_cenario: Array[DadosCamadaCenario] = []
## Frase curta de história mostrada quando a fase começa (na tela de transição).
@export_multiline var frase_de_abertura: String = ""
## Quanto tempo, em segundos, os inimigos comuns continuam surgindo antes de o chefe entrar.
@export var duracao_segundos: float = 60.0
## Intervalo entre um inimigo e o próximo no começo e no fim da fase (o ritmo acelera aos poucos).
@export var intervalo_inicial_segundos: float = 1.4
@export var intervalo_final_segundos: float = 0.8
## Quem pode surgir, em posição aleatória. Cada tipo aparece tantas vezes quanto o seu peso na lista.
@export var inimigos_sorteados: Array[DadosInimigo] = []
## Poderes que podem cair dos inimigos nesta fase.
@export var poderes: Array[DadosPoder] = []
@export var chefe: PackedScene
@export var musica: AudioStream
@export var musica_chefe: AudioStream
