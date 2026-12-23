# frozen_string_literal: true

require_relative "../spec_helper"

# Nobre — Tormenta20 Jogo do Ano, p. 78–80 (Tabela 1-17); Heróis de Arton, p. 25–27 (Burguês, Tabela 1-5) e 74–76.
RSpec.describe "dados do Nobre" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")
  def acao(id) = Array(poder(id).costs).map { |c| c["type"] } - ["PM"]
  def requisito(id) = hard(id).map { |r| r["id"] || r["skill"] || (r["attr"] ? [r["attr"], r["value"]] : r["value"]) }

  let(:nobre) { Tormenta20::Models::Classe.find_by(id: "nobre") }
  let(:burgues) { Tormenta20::Models::ClasseVariante.find_by(id: "burgues") }
  let(:herois) do
    %w[agente_de_elite comandante_de_campo comitiva discurso_de_batalha fofocas_da_corte guarda_pessoal
       hedonismo_aristocratico instigar_violencia insuflar_investida legado_magico lider_energico lider_impiedoso
       linhagem_distinta ordens_agressivas ordens_encorajadoras palavras_de_efeito palavras_ressonantes
       protocolo_impecavel senescal voz_limpida]
  end

  it "lista os 18 poderes do livro básico e os 20 do Heróis de Arton, todos existentes" do
    expect(nobre.powers.uniq.size).to eq(38)
    expect(nobre.powers.size).to eq(38)
    expect(nobre.powers.reject { |id| poder(id) }).to be_empty
    expect(nobre.powers).to include("estrategia", "titulo_nobre", "voz_poderosa", *herois)
    expect(herois.map { |id| poder(id).livro_id }.uniq).to eq(["herois_de_arton"])
  end

  it "características e Tabela 1-17" do
    expect(nobre.hit_points).to include("initial" => 16, "per_level" => 4)
    expect(nobre.mana_points).to include("per_level" => 4)
    expect(nobre.skills["choose_amount"]).to eq(4)
    expect(nobre.skills["choose_from"].size).to eq(18)
    expect(nobre.proficiencies).to include("weapons" => ["marciais"], "armors" => ["pesadas"], "shields" => true)
    niveis = nobre.progression.to_h { |p| [p["level"], p["abilities"] - ["poder_de_nobre"]] }.reject { |_, v| v.empty? }
    expect(niveis).to eq(1 => %w[autoconfianca espolio orgulho], 2 => ["palavras_afiadas"], 3 => ["riqueza"],
                         4 => ["gritar_ordens"], 5 => ["presenca_aristocratica"], 20 => ["realeza"])
    expect(nobre.progression.select { |p| p["abilities"].include?("poder_de_nobre") }.map { |p| p["level"] }).to eq((2..20).to_a)
  end

  it "Autoconfiança e Armadura Brilhante trocam o atributo da Defesa e não têm pré-requisito indevido" do
    expect(requisito("autoconfianca")).to eq([1])
    expect(poder("autoconfianca").effects.first).to include("type" => "switch_defense_attr", "attr" => "car")
    expect(poder("armadura_brilhante").effects.first).to include("type" => "use_defense_attr", "attr" => "car")
  end

  it "Palavras Afiadas: dano por nível" do
    dano = poder("palavras_afiadas").effects.first
    expect(dano["damage_by_level"]).to eq("2" => "2d6", "6" => "4d6", "10" => "6d6", "14" => "8d6", "18" => "10d6")
    expect(dano).to include("damage_type" => "psiquico", "extra_pm_per_step" => 1)
  end

  it "custos em PM e ações" do
    custos = { "palavras_afiadas" => 1, "presenca_aristocratica" => 2, "autoridade_feudal_nobre" => 2, "favor" => 5,
               "inspirar_confianca" => 2, "inspirar_gloria" => 5, "jogo_da_corte" => 1, "liderar_pelo_exemplo" => 2,
               "lingua_de_ouro" => 4, "lingua_de_prata" => 2, "instigar_violencia" => 3, "protocolo_impecavel" => 2 }
    expect(custos.keys.to_h { |id| [id, pm(id)] }).to eq(custos)
    expect([acao("palavras_afiadas"), acao("estrategia"), acao("lingua_de_ouro")]).to all(eq(["acao_padrao"]))
    expect(acao("discurso_de_batalha")).to eq(["acao_completa"])
    expect(pm("grito_tiranico")).to be_nil
  end

  it "pré-requisitos dos poderes" do
    esperado = {
      "armadura_brilhante" => [8], "autoridade_feudal_nobre" => [6], "estrategia" => [["int", 1], "guerra", 6],
      "general" => ["estrategia", 12], "grito_tiranico" => [8], "inspirar_gloria" => ["inspirar_confianca", 8],
      "liderar_pelo_exemplo" => [6], "lingua_de_ouro" => ["lingua_de_prata", 8], "presenca_majestosa" => [16],
      "titulo_nobre" => ["autoridade_feudal_nobre", 10], "agente_de_elite" => ["titulo_nobre", 11],
      "comandante_de_campo" => [5], "comitiva" => [5], "fofocas_da_corte" => %w[intuicao investigacao],
      "guarda_pessoal" => [5], "instigar_violencia" => ["guerra", 11], "insuflar_investida" => ["estrategia"],
      "legado_magico" => [11], "lider_energico" => ["iniciativa"], "lider_impiedoso" => [5], "linhagem_distinta" => [17],
      "ordens_agressivas" => [5], "ordens_encorajadoras" => [5], "palavras_de_efeito" => [5],
      "palavras_ressonantes" => [5], "protocolo_impecavel" => %w[nobreza jogo_da_corte], "senescal" => [5]
    }
    expect(esperado.keys.to_h { |id| [id, requisito(id)] }).to eq(esperado)
    expect((nobre.powers - esperado.keys).reject { |id| hard(id).empty? }).to be_empty
  end

  it "Burguês: trocas da Tabela 1-5" do
    trocas = burgues.diffs.to_h { |d| [d["nivel"], [d["remove"], d["adiciona"].map { |a| a["id"] }]] }
    expect(trocas).to eq(
      1 => [%w[autoconfianca espolio], %w[meios_de_producao poder_monetario]], 2 => [["palavras_afiadas"], ["desmoralizar"]],
      3 => [["riqueza"], ["negociante_nato"]], 4 => [["gritar_ordens"], ["suborno"]],
      5 => [["presenca_aristocratica"], ["ostentacao"]], 9 => [[], ["novo_rico"]], 20 => [["realeza"], ["magnata"]]
    )
    burgues.diffs.flat_map { |d| d["adiciona"] }.each { |a| expect(a["description"]).to eq(poder(a["id"]).description) }
  end
end
