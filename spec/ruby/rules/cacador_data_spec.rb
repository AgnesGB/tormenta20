# frozen_string_literal: true

require_relative "../spec_helper"

# Caçador — Tormenta20 Jogo do Ano, p. 49–51 (Tabela 1-9); Heróis de Arton, p. 38–40 (Seteiro) e 61–62.
RSpec.describe "dados do Caçador" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")
  def acao(id) = Array(poder(id).costs).map { |c| c["type"] } - ["PM"]
  def requisito(id) = hard(id).map { |r| r["id"] || r["skill"] || r["attr"]&.then { |a| "#{a} #{r["value"]}" } || r["value"] }

  let(:cacador) { Tormenta20::Models::Classe.find_by(id: "cacador") }
  let(:seteiro) { Tormenta20::Models::ClasseVariante.find_by(id: "seteiro") }
  let(:armadilhas) { %w[armadilha_arataca armadilha_espinhos armadilha_laco armadilha_rede] }

  it "lista os 23 poderes do livro básico e os 22 do Heróis de Arton, todos existentes" do
    expect(cacador.powers.size).to eq(45)
    expect(cacador.powers.uniq.size).to eq(45)
    expect(cacador.powers.reject { |id| poder(id) }).to be_empty
    expect(cacador.powers).to include("armadilheiro", "explorador_viajado", "ultimo_sangue")
    expect(cacador.powers).not_to include("marca_da_presa", "rastreador", "explorador", "mestre_cacador")
  end

  it "pré-requisitos do Jogo do Ano" do
    expect(requisito("ambidestria")).to eq(["des 2"])
    expect(requisito("arqueiro_cacador")).to eq(["sab 1"])
    expect(requisito("bote")).to eq(["ambidestria", 6])
    expect(requisito("camuflagem")).to eq([6])
    expect(requisito("chuva_de_laminas")).to eq(["des 4", "ambidestria", 12])
    expect(requisito("companheiro_animal_cacador")).to eq(["car 1", "adestramento"])
    expect(requisito("elo_com_a_natureza")).to eq(["sab 1", 3])
    expect(requisito("emboscar_cacador")).to eq(["furtividade"])
    expect(requisito("escaramuca")).to eq(["des 2", 6])
    expect(requisito("escaramuca_superior")).to eq(["escaramuca", 12])
    expect(%w[espreitar impeto inimigo_de_criatura olho_do_falcao ponto_fraco_cacador ervas_curativas].map { |id| hard(id) }).to all(be_empty)
  end

  it "Armadilheiro: um poder de armadilha e 5º nível; soma a Sabedoria no dano e na CD" do
    expect(requisito("armadilheiro")).to eq([armadilhas, 5])
    expect(poder("armadilheiro").description).to include("Você soma sua Sabedoria no dano e na CD de suas armadilhas")
  end

  it "armadilhas: 3 PM e ação completa, com os números do Jogo do Ano" do
    armadilhas.each { |id| expect([pm(id), acao(id)]).to eq([3, ["acao_completa"]]) }
    expect(poder("armadilha_arataca").description).to include("2d6", "Força ou Acrobacia (CD Sab)")
    expect(poder("armadilha_espinhos").description).to include("6d6")
    expect(poder("armadilha_rede").description).to include("Força ou Acrobacia (CD 25)")
  end

  it "custos: PM e ação" do
    expect(%w[bote camuflagem chuva_de_laminas emboscar_cacador impeto].map { |id| pm(id) }).to eq([1, 2, 2, 2, 1])
    expect([pm("marca_da_presa"), acao("marca_da_presa")]).to eq([1, ["acao_de_movimento"]])
    expect([pm("ervas_curativas"), acao("ervas_curativas")]).to eq(["a_sua_escolha_limitado_pela_sabedoria", ["acao_completa"]])
    expect(Array(poder("mestre_cacador").costs)).to be_empty
    expect([pm("pega"), acao("pega")]).to eq([1, ["acao_de_movimento"]])
    expect([pm("sombra_dos_ermos"), acao("sombra_dos_ermos")]).to eq([1, ["acao_de_movimento"]])
    expect([pm("rajada_de_flechas"), acao("rajada_de_flechas")]).to eq([2, ["acao_completa"]])
    expect(%w[avanco_do_predador sequencia_dilaceradora sequencia_do_predador tiro_trespassante].map { |id| pm(id) }).to eq([1, 1, 1, 1])
  end

  it "Marca da Presa: dados da Tabela 1-9" do
    efeito = poder("marca_da_presa").effects.first
    expect(efeito["by_level"]).to eq("1" => "1d4", "5" => "1d8", "9" => "1d12", "13" => "2d8", "17" => "2d10")
    expect(poder("mestre_cacador").description).to include("pode pagar 5 PM")
    expect(poder("mestre_cacador").effects.find { |e| e["type"] == "critical_range_improvement" }).to include("value" => 2, "extra_pm" => 5)
  end

  it "Explorador: terrenos do Jogo do Ano, com a Tormenta, e um novo a cada quatro níveis" do
    explorador = poder("explorador")
    expect(explorador.description).to include("Sabedoria (mínimo +1)", "A cada quatro níveis")
    expect(explorador.prerequisites.find { |r| r["type"] == "character_lvl" }["value"]).to eq([3, 7, 11, 15, 19])
    expect(explorador.prerequisites.find { |r| r["type"] == "terrain_type" }["terrain"]).to include("urbano", "tormenta")
    expect(explorador.effects.map { |e| e["requirement"] }.uniq).to eq(["terreno_escolhido"])
  end

  it "efeitos lidos pela ficha: Rastreador, Elo com a Natureza e os bônus que não entram sempre" do
    expect(poder("rastreador").effects).to eq([{ "type" => "skill_improvement", "skill" => "sobrevivencia", "value" => 2 }])
    expect(poder("elo_com_a_natureza").effects).to eq(
      [{ "type" => "learn_magic", "magic" => "caminhos_da_natureza", "attribute_key" => "sab" }, { "type" => "add_attr_PM", "attr" => "sab" }]
    )
    expect(poder("laminas_guardias").effects.map { |e| e["requirement"] }.uniq).to eq(["empunhando_duas_armas_corpo_a_corpo"])
    expect(poder("primeiro_sangue").effects.map { |e| e["duration"] }.uniq).to eq(["primeira_rodada_de_combate"])
    expect(poder("lanceiro").effects.map { |e| e["type"] }.uniq).to eq(["weapon_group_bonus"])
    expect(%w[escaramuca escaramuca_superior].flat_map { |id| Array(poder(id).effects).map { |e| e["type"] } }).not_to include("attack_improvement")
  end

  it "pré-requisitos do Heróis de Arton" do
    expect(requisito("armadilha_alquimica")).to eq(["armadilheiro"])
    expect(requisito("avanco_do_predador")).to eq(["impeto", 11])
    expect(requisito("curandeiro_dos_ermos")).to eq(["ervas_curativas"])
    expect(requisito("elo_com_a_natureza_maior")).to eq(["elo_com_a_natureza"])
    expect(requisito("laminas_guardias")).to eq(["ambidestria", 5])
    expect(requisito("pega")).to eq(["companheiro_animal_cacador"])
    expect(requisito("primeiro_sangue")).to eq(["emboscar_cacador"])
    expect(requisito("tempestade_de_laminas")).to eq(["chuva_de_laminas", 17])
    expect(requisito("tiro_de_abate")).to eq(["sab 1", "espreitar"])
    expect(%w[golpe_do_predador tocaia_habilidosa batedor_marcial identificar_presas lanceiro].map { |id| hard(id) }).to all(be_empty)
  end

  it "Seteiro: Tabela 1-13 do Heróis de Arton" do
    diffs = seteiro.diffs.to_h { |d| [d["nivel"], [d["remove"], d["adiciona"].map { |a| a["id"] }]] }
    expect(diffs).to eq(
      1 => [["rastreador"], %w[caminho_do_atirador tiro_de_supressao]], 3 => [["explorador"], ["evasao_seteiro"]],
      5 => [["caminho_do_explorador"], ["disparo_constritor"]], 10 => [[], ["rajada_de_flechas"]],
      13 => [[], ["evasao_aprimorada_seteiro"]], 15 => [[], ["sentinela"]], 20 => [["mestre_cacador"], ["mestre_do_disparo"]]
    )
    expect(poder("tiro_de_supressao").effects.first).to include("type" => "damage_penalty", "value" => -1, "cumulative" => true)
  end
end
