# frozen_string_literal: true

require_relative "../spec_helper"

# Paladino — Tormenta20 Jogo do Ano, p. 81–84 e Heróis de Arton, p. 37–38 e 76–77.
RSpec.describe "dados do Paladino" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }
  def nivel(valor) = { "type" => "character_lvl", "sub_type" => "hard", "value" => valor }
  def requer(id) = { "type" => "feature", "sub_type" => "hard", "id" => id }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")
  def acao(id) = Array(poder(id).costs).map { |c| c["type"] } - ["PM"]

  let(:paladino) { Tormenta20::Models::Classe.find_by(id: "paladino") }
  let(:julgamentos) { paladino.powers.grep(/\Ajulgamento_divino_/) }

  it "lista os 23 poderes do Jogo do Ano e os 22 do Heróis de Arton, todos existentes" do
    expect(paladino.powers.size).to eq(45)
    expect(paladino.powers).to include("arma_juramentada", "hoste_celestial", "sacrificio", "virtude_paladinesca_paciencia")
    expect(paladino.powers.reject { |id| poder(id) }).to be_empty
  end

  it "nomes como no livro" do
    expect(poder("cura_pelas_maos").name).to eq("Cura pelas Mãos")
    expect(poder("bencao_da_justica").name).to eq("Bênção da Justiça")
    expect(poder("virtude_paladinesca_humildade").name).to eq("Virtude Paladinesca: Humildade")
  end

  it "habilidades de classe: custo e ação" do
    expect([pm("golpe_divino"), acao("golpe_divino")]).to eq([2, []])
    expect([pm("cura_pelas_maos"), acao("cura_pelas_maos")]).to eq([1, ["acao_de_movimento"]])
    expect([pm("aura_sagrada"), acao("aura_sagrada")]).to eq([1, []])
    expect([pm("vingador_sagrado"), acao("vingador_sagrado")]).to eq([10, ["acao_completa"]])
  end

  it "Aura Sagrada e Aura Poderosa trazem o raio do Jogo do Ano" do
    expect(poder("aura_sagrada").description).to include("9m de raio", "duração sustentada")
    expect(poder("aura_poderosa").description).to include("30m")
  end

  it "Vingador Sagrado mexe no Golpe Divino, sem somar Carisma no ataque" do
    expect(poder("vingador_sagrado").description).to include("custo reduzido à metade", "mais dois dados de dano")
    expect(poder("vingador_sagrado").description).not_to include("modificador de Carisma")
  end

  it "Bênção da Justiça: Égide Sagrada e Montaria Sagrada são poderes próprios, de movimento e 2 PM" do
    %w[egide_sagrada montaria_sagrada].each do |id|
      expect([pm(id), acao(id)]).to eq([2, ["acao_de_movimento"]])
    end
    expect(hard("escudo_fraterno")).to eq([requer("egide_sagrada")])
    expect(hard("investida_sagrada")).to contain_exactly(requer("montaria_sagrada"), nivel(10))
  end

  it "Mensagem de Paz (paladino de Marah, Deuses de Arton p. 30): ação padrão e 1 PM, fora da lista de poderes" do
    expect([pm("mensagem_de_paz"), acao("mensagem_de_paz")]).to eq([1, ["acao_padrao"]])
    expect(poder("mensagem_de_paz").description).to include("Diplomacia oposto ao teste de Vontade", "A cada quatro níveis")
    expect(paladino.powers).not_to include("mensagem_de_paz")
  end

  it "os 13 Julgamentos Divinos são ação de movimento" do
    expect(julgamentos.size).to eq(13)
    julgamentos.each { |id| expect(acao(id)).to eq(["acao_de_movimento"]), id }
  end

  it "Julgamento Divino: Iluminação não tem pré-requisito nem custo" do
    expect(hard("julgamento_divino_iluminacao")).to be_empty
    expect(pm("julgamento_divino_iluminacao")).to be_nil
  end

  it "Arma Sagrada e Arma Juramentada pedem devoção; Arma Sagrada exclui Lena e Marah" do
    expect(hard("arma_sagrada")).to eq([{ "type" => "devotee_of_divinity", "sub_type" => "hard", "divinity" => "qualquer", "except" => %w[lena marah] }])
    expect(hard("arma_juramentada")).to eq([{ "type" => "devotee_of_divinity", "sub_type" => "hard", "divinity" => "qualquer" }])
  end

  it "pré-requisitos de nível das auras" do
    { "aura_de_cura" => 6, "aura_poderosa" => 6, "aura_vingadora" => 8, "aura_ardente" => 10, "aura_antimagia" => 14,
      "aura_de_invencibilidade" => 18 }.each { |id, valor| expect(hard(id)).to eq([nivel(valor)]), id }
  end

  it "habilidades do Santo: custo e ação" do
    expect([pm("ladainha_de_combate"), acao("ladainha_de_combate")]).to eq([2, ["acao_padrao"]])
    expect(acao("santo_curandeiro")).to eq(["acao_de_movimento"])
    expect(acao("pira_santa")).to eq(["acao_de_movimento"])
    expect([pm("vaso_do_espirito"), acao("vaso_do_espirito")]).to eq([1, ["reacao"]])
    expect([pm("martir"), acao("martir")]).to eq([1, ["reacao"]])
    expect(pm("vingador_santificado")).to be_nil
  end
end
