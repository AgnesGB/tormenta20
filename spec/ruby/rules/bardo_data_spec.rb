# frozen_string_literal: true

require_relative "../spec_helper"

# Bardo — Tormenta20 Jogo do Ano, p. 43–45 e Heróis de Arton, p. 57–59.
RSpec.describe "dados do Bardo" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }
  def nivel(valor) = { "type" => "character_lvl", "sub_type" => "hard", "value" => valor }
  def requer(id) = { "type" => "feature", "sub_type" => "hard", "id" => id }
  def atributo(attr, valor) = { "type" => "attr_value", "sub_type" => "hard", "attr" => attr, "value" => valor }
  def treinado(pericia) = { "type" => "skill_training", "sub_type" => "hard", "skill" => pericia }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")

  let(:bardo) { Tormenta20::Models::Classe.find_by(id: "bardo") }
  let(:musicas) do
    %w[fascinar cancao_assustadora melodia_curativa musica_marcha_vitoriosa musica_requiem_sombrio musica_sonata_da_distracao]
  end

  it "lista os 20 poderes do Jogo do Ano e os 20 do Heróis de Arton, todos existentes" do
    expect(bardo.powers.size).to eq(40)
    expect(bardo.powers).to include("mago_vermelho", "acorde_mistico", "ressoar", "musica_requiem_sombrio")
    expect(bardo.powers.reject { |id| poder(id) }).to be_empty
  end

  it "as Músicas têm o nome do livro, custam 1 PM e uma ação padrão" do
    expect(poder("fascinar").name).to eq("Música: Balada Fascinante")
    musicas.each do |id|
      expect(poder(id).name).to start_with("Música: ")
      expect(pm(id)).to eq(1)
      expect(poder(id).costs).to include("value" => 1, "type" => "acao_padrao")
    end
  end

  it "pré-requisitos de nível" do
    expect(hard("estrelato")).to eq([nivel(6)])
    expect(hard("prestidigitacao")).to eq([nivel(6)])
    expect(hard("inspiracao_espirituosa")).to eq([nivel(11)])
    expect(hard("danca_das_laminas")).to contain_exactly(requer("esgrima_magica"), nivel(10))
    expect(hard("manipular_em_massa")).to contain_exactly(requer("fascinar_em_massa"), requer("manipular"), nivel(10))
    expect(hard("musica_marcha_vitoriosa")).to contain_exactly(requer("inspiracao_marcial"), nivel(5))
  end

  it "pré-requisitos de poder, atributo e perícia" do
    expect(hard("fascinar_em_massa")).to eq([requer("fascinar")])
    expect(hard("manipular")).to eq([requer("fascinar")])
    expect(hard("golpe_magico")).to eq([requer("esgrima_magica")])
    expect(hard("golpe_elemental")).to eq([requer("golpe_magico")])
    expect(hard("melodia_restauradora")).to eq([requer("melodia_curativa")])
    expect(hard("lendas_e_historias")).to eq([atributo("int", 1)])
    expect(hard("mestre_dos_sussurros")).to contain_exactly(atributo("car", 1), treinado("enganacao"), treinado("investigacao"))
    expect(hard("musica_requiem_sombrio")).to eq([{ "type" => "magic_school", "sub_type" => "hard", "school" => "necro" }])
  end

  it "poderes do Heróis de Arton ligados à Inspiração não exigem a habilidade (o Magimarcialista pode escolhê-los)" do
    %w[apresentacao_impactante inspiracao_resoluta inspiracao_revigorante].each { |id| expect(hard(id)).to be_empty }
  end

  it "Arte Mágica continua condicionada à Inspiração" do
    expect(poder("arte_magica").prerequisites).to include(a_hash_including("type" => "fearute_actived", "skill" => "inspiracao"))
    expect(poder("arte_magica").description).to include("habilidades de bardo")
  end

  it "custos em PM" do
    { "fascinar_em_massa" => 2, "golpe_elemental" => 1, "lendas_e_historias" => 1, "manipular" => 1, "manipular_em_massa" => 2,
      "melodia_restauradora" => 2, "parodia" => 1, "danca_das_laminas" => 1, "celebridade_artoniana" => 3, "ressoar" => 2 }.each do |id, custo|
      expect(pm(id)).to eq(custo), id
    end
    %w[arte_magica esgrima_magica golpe_magico inspiracao_marcial estrelato prestidigitacao mago_vermelho].each { |id| expect(pm(id)).to be_nil, id }
  end

  it "textos do Jogo do Ano" do
    expect(poder("melodia_curativa").description).to include("Para cada PM extra, aumente a cura em +1d6 PV")
    expect(poder("cancao_assustadora").description).to include("teste de Atuação oposto")
    expect(poder("melodia_restauradora").description).to include("enfeitiçado").and include("pasmo")
    expect(poder("prestidigitacao").description).to include("ação completa ou menor")
    expect(poder("aumentar_repertorio").description).to include("quantas vezes quiser")
    expect(poder("inspiracao").description).to include("A cada quatro níveis, pode gastar +2 PM para aumentar o bônus em +1")
  end

  it "efeitos que não mexem nos totais da ficha" do
    expect(poder("aumento_de_atributo_bardo").effects.map { |e| e["type"] }).to eq(["attribute_increase"])
    expect(poder("golpe_magico").effects.map { |e| e["type"] }).to eq(["resource_gain"])
    expect(poder("melodia_curativa").effects.map { |e| e["type"] }).to eq(["healing"])
  end
end
