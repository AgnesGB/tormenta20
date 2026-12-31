# frozen_string_literal: true

require_relative "../spec_helper"

# Armas, armaduras e escudos conferidos com as tabelas dos livros: Jogo do Ano (3-3 e 3-5, p. 144–153),
# Heróis de Arton (3-1 e 3-3, p. 218–224) e Ameaças de Arton (3-1 e 3-2, p. 394–395).
RSpec.describe "dados de armas, armaduras e escudos" do
  # id => [preço, dano, crítico, alcance, empunhadura]
  armas_do_livro = {
    "acoite_finntroll" => [30, "1d8", "x2", nil, "uma_mao"],
    "adaga" => [2, "1d4", "19", "curto", "leve"],
    "adaga_oposta" => [12, "1d4", "19", nil, "leve"],
    "agulha_de_ahlen" => [10, "1d4", "19", nil, "leve"],
    "alabarda" => [10, "1d10", "x3", nil, "duas_maos"],
    "alfange" => [75, "2d4", "18", nil, "duas_maos"],
    "arcabuz" => [800, "2d10", "19/x3", "medio", "duas_maos"],
    "arco_curto" => [30, "1d6", "x3", "medio", "duas_maos"],
    "arco_de_guerra" => [200, "1d12", "x3", "medio", "duas_maos"],
    "arco_longo" => [100, "1d8", "x3", "medio", "duas_maos"],
    "arco_montado" => [45, "1d6", "x3", "medio", "duas_maos"],
    "arpao" => [30, "1d10", "x3", "curto", "uma_mao"],
    "azagaia" => [1, "1d6", "x2", "medio", "uma_mao"],
    "bacamarte" => [450, "4d6", "19/x3", "especial", "duas_maos"],
    "balestra" => [180, "1d12", "19", "medio", "duas_maos"],
    "bastao_ludico" => [5, "1d6", "x2", nil, "leve"],
    "besta_de_mao" => [30, "1d6", "19", "curto", "uma_mao"],
    "besta_de_repeticao" => [250, "1d8", "19", "medio", "duas_maos"],
    "besta_dupla" => [125, "1d8", "19", "medio", "duas_maos"],
    "besta_leve" => [35, "1d8", "19", "medio", "uma_mao"],
    "besta_pesada" => [50, "1d12", "19", "medio", "duas_maos"],
    "bico_de_corvo" => [15, "1d8", "x3", nil, "duas_maos"],
    "boleadeira" => [12, "1d4", "x2", "curto", "uma_mao"],
    "bordao" => [0, "1d6/1d6", "x2", nil, "duas_maos"],
    "canhao_portatil" => [3000, "4d10", "19/x3", "curto", "duas_maos"],
    "chakram" => [15, "1d6", "x3", "curto", "uma_mao"],
    "chicote" => [2, "1d3", "x2", nil, "uma_mao"],
    "cimitarra" => [15, "1d6", "18", nil, "uma_mao"],
    "cinquedea" => [18, "1d4", "19", nil, "leve"],
    "clava" => [0, "1d6", "x2", nil, "uma_mao"],
    "clava_grao" => [90, "1d6", "x2", nil, "uma_mao"],
    "corrente_de_espinhos" => [25, "2d4/2d4", "19", nil, "duas_maos"],
    "desmontador" => [20, nil, nil, nil, "duas_maos"],
    "dirk" => [15, "1d4", "19", nil, "leve"],
    "espada_bastarda" => [35, "1d10/1d12", "19", nil, "uma_mao"],
    "espada_calibre" => [1000, "1d8", "19", nil, "uma_mao"],
    "espada_canora" => [50, "1d6", "19", nil, "uma_mao"],
    "espada_curta" => [10, "1d6", "19", nil, "leve"],
    "espada_de_execucao" => [75, "2d6", "18/x4", nil, "duas_maos"],
    "espada_gadanho" => [40, "1d6", "18", nil, "uma_mao"],
    "espada_larga" => [8, "2d4", "x2", nil, "uma_mao"],
    "espada_longa" => [15, "1d8", "19", nil, "uma_mao"],
    "espada_vespa" => [75, "2d4", "18", nil, "uma_mao"],
    "espadim" => [300, "1d8", "20", nil, "uma_mao"],
    "florete" => [20, "1d6", "18", nil, "uma_mao"],
    "foice" => [4, "1d6", "x3", nil, "leve"],
    "funda" => [0, "1d4", "x2", "medio", "uma_mao"],
    "gadanho" => [18, "2d4", "x4", nil, "duas_maos"],
    "garrucha" => [250, "2d4", "19/x3", "curto", "leve"],
    "gladio" => [12, "1d6", "19/x3", nil, "uma_mao"],
    "katana" => [100, "1d8/1d10", "19", nil, "uma_mao"],
    "khopesh" => [20, "1d8", "19/x3", nil, "uma_mao"],
    "kimbata" => [12, "1d4", "18", nil, "leve"],
    "lanca" => [2, "1d6", "x2", "curto", "uma_mao"],
    "lanca_de_falange" => [15, "1d8", "x3", "curto", "uma_mao"],
    "lanca_de_fogo" => [1000, "1d10", "x3", nil, "duas_maos"],
    "lanca_de_justa" => [3, "1d8", "x2", nil, "duas_maos"],
    "lanca_montada" => [10, "1d8", "x3", nil, "duas_maos"],
    "maca" => [12, "1d8", "x2", nil, "uma_mao"],
    "maca_estrela" => [20, "2d4", "x2", nil, "uma_mao"],
    "machadinha" => [6, "1d6", "x3", "curto", "leve"],
    "machado_anao" => [30, "1d10", "x3", nil, "uma_mao"],
    "machado_de_batalha" => [10, "1d8", "x3", nil, "uma_mao"],
    "machado_de_guerra" => [20, "1d12", "x3", nil, "duas_maos"],
    "machado_de_haste" => [40, "1d8/1d10", "x3", nil, "uma_mao"],
    "machado_taurico" => [50, "2d8", "x3", nil, "duas_maos"],
    "malho" => [8, "1d10", "x2", nil, "duas_maos"],
    "mangual" => [8, "1d8", "x2", nil, "uma_mao"],
    "marrao" => [50, "4d4", "x2", nil, "duas_maos"],
    "marreta" => [20, "3d4", "x2", nil, "duas_maos"],
    "martelo_de_guerra" => [12, "1d8", "x3", nil, "uma_mao"],
    "martelo_leve" => [2, "1d4", "x4", "curto", "leve"],
    "martelo_longo" => [12, "2d4", "x4", nil, "duas_maos"],
    "montante" => [50, "2d6", "19", nil, "duas_maos"],
    "montante_cinetico" => [3000, "2d6", "19/x4", nil, "duas_maos"],
    "mordida_do_diabo" => [30, "1d4", "x2", nil, "uma_mao"],
    "mosquete" => [500, "2d8", "19/x3", "medio", "duas_maos"],
    "neko_te" => [10, "1d4", "19", nil, "leve"],
    "picareta" => [8, "1d6", "x4", nil, "uma_mao"],
    "pique" => [2, "1d8", "x2", nil, "duas_maos"],
    "pistola" => [250, "2d6", "19/x3", "curto", "leve"],
    "pistola_punhal" => [300, "1d6", "18", nil, "uma_mao"],
    "porrete" => [2, "1d6", "x2", nil, "leve"],
    "presa_de_serpente" => [1000, "1d8", "17", nil, "uma_mao"],
    "rapieira" => [50, "1d8", "18", nil, "uma_mao"],
    "rede" => [20, nil, nil, "curto", "uma_mao"],
    "serrilheira" => [25, "1d6", "19", nil, "uma_mao"],
    "shuriken" => [1, "1d4", "x2", "curto", "leve"],
    "sifao_caustico" => [600, "4d6", "x2", "especial", "duas_maos"],
    "tacape" => [0, "1d10", "x2", nil, "duas_maos"],
    "tai_tai" => [60, "2d4", "x2", "medio", "uma_mao"],
    "tan_korak" => [40, "1d8", "x2", nil, "duas_maos"],
    "tetsubo" => [20, "1d10", "x2", nil, "duas_maos"],
    "traque" => [75, "2d6", "19/x3", "curto", "leve"],
    "tridente" => [15, "1d8", "x2", "curto", "uma_mao"],
    "zarabatana" => [5, "1d3", "x2", "curto", "uma_mao"]
  }.freeze
  # id => [preço, bônus na Defesa, penalidade de armadura]
  protecoes_do_livro = {
    "armadura_acolchoada" => [5, 1, 0],
    "armadura_completa" => [3000, 10, -5],
    "armadura_de_chumbo" => [750, 7, -5],
    "armadura_de_couro" => [20, 2, 0],
    "armadura_de_engenhoqueiro_goblin" => [85, 3, -2],
    "armadura_de_folhas" => [75, 2, 0],
    "armadura_de_hussardo_alado" => [4500, 10, -6],
    "armadura_de_justa" => [1200, 9, -5],
    "armadura_de_ossos" => [120, 3, -2],
    "armadura_de_pedra" => [5500, 12, -5],
    "armadura_de_quitina" => [350, 7, -3],
    "armadura_sensual" => [55, 1, 0],
    "brigantina" => [75, 6, 0],
    "broquel" => [25, 0, -1],
    "brunea" => [50, 5, -2],
    "colete_fora_da_lei" => [750, 5, -5],
    "cota_de_malha" => [150, 6, -2],
    "cota_de_moedas" => [350, 4, -3],
    "couraca" => [500, 5, -4],
    "couro_batido" => [35, 3, -1],
    "escudo_de_couro" => [3, 1, -1],
    "escudo_de_vime" => [15, 2, -2],
    "escudo_leve" => [5, 1, -1],
    "escudo_pesado" => [15, 2, -2],
    "escudo_torre" => [45, 2, -4],
    "gibao_de_peles" => [25, 4, -3],
    "loriga_segmentada" => [250, 7, -3],
    "meia_armadura" => [600, 8, -4],
    "sagna" => [20, 2, -3],
    "veste_de_teia_de_aranha" => [3000, 4, 0]
  }.freeze

  it "as armas batem com as tabelas dos livros" do
    armas = Tormenta20::Models::Arma.all.to_h { |a| [a.id, [a.price.to_f, a.damage, a.critical, a.range, a.grip]] }
    expect(armas.keys.sort).to eq(armas_do_livro.keys.sort)
    armas_do_livro.each { |id, (preco, *resto)| expect(armas[id]).to eq([preco.to_f, *resto]), id }
  end

  it "as armaduras e os escudos batem com as tabelas dos livros" do
    protecoes = (Tormenta20::Models::Armadura.all.to_a + Tormenta20::Models::Escudo.all.to_a)
                .to_h { |p| [p.id, [p.price.to_f, p.defense_bonus.to_i, p.armor_penalty.to_i]] }
    expect(protecoes.keys.sort).to eq(protecoes_do_livro.keys.sort)
    protecoes_do_livro.each { |id, (preco, *resto)| expect(protecoes[id]).to eq([preco.to_f, *resto]), id }
  end

  it "categorias: 17 simples, 40 marciais, 31 exóticas e 8 de fogo; 12 armaduras leves e 11 pesadas" do
    expect(Tormenta20::Models::Arma.group(:category).count).to eq("simples" => 17, "marciais" => 40, "exoticas" => 31, "fogo" => 8)
    expect(Tormenta20::Models::Armadura.group(:category).count).to eq("leve" => 12, "pesada" => 11)
  end

  it "tipos de dano usam sempre a mesma grafia" do
    tipos = Tormenta20::Models::Arma.pluck(:damage_type).compact.flat_map { |t| t.start_with?("[") ? JSON.parse(t) : [t] }.uniq
    expect(tipos.sort).to eq(%w[acido corte impacto perfuracao])
  end
end
