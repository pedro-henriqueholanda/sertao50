@tool
extends EditorScript
## Sertão 50 — Mapa (Pessoa 4): gera o TileSet do chão automaticamente.
##
## COMO USAR: abra este script no editor do Godot e use File > Run (Ctrl+Shift+X).
## Resultado: res://mundo/tileset_chao.tres (tile 32x32, Physics Layer 1 pronta).
## Pode rodar de novo sempre que trocar/adicionar PNG em assets/tiles/ (ele sobrescreve).

const SAIDA := "res://mundo/tileset_chao.tres"
## Cada PNG vira uma fonte (source) do TileSet, na ordem abaixo:
##   source 0 = chao_terra, source 1 = chao_caatinga
const FOLHAS: Array[String] = [
	"res://assets/tiles/chao_terra.png",
	"res://assets/tiles/chao_caatinga.png",
]
const TAMANHO := Vector2i(32, 32)


func _run() -> void:
	var ts := TileSet.new()
	ts.tile_size = TAMANHO

	# Physics Layer 1 (mundo). Fica pronta para os tiles de parede/casa que bloqueiam.
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 1)

	var id := 0
	for caminho in FOLHAS:
		var tex := load(caminho) as Texture2D
		if tex == null:
			push_error("Não achei a imagem: " + caminho)
			return
		var fonte := TileSetAtlasSource.new()
		fonte.texture = tex
		fonte.texture_region_size = TAMANHO
		ts.add_source(fonte, id)

		var colunas := floori(tex.get_width() / float(TAMANHO.x))
		var linhas := floori(tex.get_height() / float(TAMANHO.y))
		for y in linhas:
			for x in colunas:
				fonte.create_tile(Vector2i(x, y))
		print("Fonte %d: %s (%d x %d tiles)" % [id, caminho, colunas, linhas])
		id += 1

	var erro := ResourceSaver.save(ts, SAIDA)
	if erro != OK:
		push_error("Falha ao salvar %s (erro %d). A pasta res://mundo/ existe?" % [SAIDA, erro])
		return
	EditorInterface.get_resource_filesystem().scan()
	print("TileSet salvo em ", SAIDA)
