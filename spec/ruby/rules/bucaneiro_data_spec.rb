# frozen_string_literal: true

require_relative "../spec_helper"

# Bucaneiro — Tormenta20 Jogo do Ano, p. 46–48 (Tabela 1-8); Heróis de Arton, p. 27–29 (Duelista) e 59–61.
RSpec.describe "dados do Bucaneiro" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")
  def acao(id) = Array(poder(id).costs).map { |c| c["type"] } - ["PM"]

  let(:bucaneiro) { Tormenta20::Models::Classe.find_by(id: "bucaneiro") }
  let(:duelista) { Tormenta20::Models::ClasseVariante.find_by(id: "duelista") }

  it "lista os 19 poderes do livro básico e os 21 do Heróis de Arton, todos existentes" do
    expect(bucaneiro.powers.size).to eq(40)
    expect(bucaneiro.powers.reject { |id| poder(id) }).to be_empty
    expect(bucaneiro.powers).to include("ardil_afiado", "remise", "sucesso_atrai_sucesso")
    expect(bucaneiro.powers).not_to include("audacia", "insolencia", "esquiva_sagaz", "panache")
  end

  it "números do Jogo do Ano: Esquiva Sagaz em Reflexos, Bravata Audaz, Apostador, Amigos no Porto" do
    expect(poder("esquiva_sagaz").description).to include("+1 na Defesa e em Reflexos")
    expect(poder("bravata_audaz").description).to include("+2 por nível de bucaneiro")
    expect(poder("apostador").description).to include("T$ 200 (CD 20)", "T$ 1.600 (CD 35)")
    expect(poder("amigos_do_porto").name).to eq("Amigos no Porto")
    expect(poder("amigos_do_porto").description).to include("parceiro veterano")
    expect(pm("amigos_do_porto")).to be_nil
    expect(poder("aparar").description).to include("bônus igual ao seu nível")
    expect(poder("foliao").description).to include("+2 em testes de perícias de Carisma")
    expect(poder("presenca_paralisante").description).to include("ação padrão extra na primeira rodada")
  end

  it "pré-requisitos do Jogo do Ano" do
    expect(hard("amigos_do_porto").map { |r| r["value"] }).to eq([1, 6])
    expect(hard("presenca_paralisante").map { |r| r["value"] }).to eq([1, 4])
    expect(hard("esgrimista")).to eq([{ "type" => "attr_value", "sub_type" => "hard", "attr" => "int", "value" => 1 }])
    expect(hard("foliao")).to eq([{ "type" => "attr_value", "sub_type" => "hard", "attr" => "car", "value" => 1 }])
    expect(hard("ripostar").map { |r| r["id"] || r["value"] }).to eq(["aparar", 12])
    expect(hard("touche").map { |r| r["id"] || r["value"] }).to eq(["esgrimista", 10])
    expect(hard("grudar_o_cano").map { |r| r["id"] || r["skill"] }).to eq(%w[pistoleiro luta])
    expect(hard("abusar_dos_fracos").map { |r| r["id"] }).to eq(["flagelo_dos_mares"])
  end

  it "custos: PM e ação" do
    expect(%w[audacia aparar ripostar touche aventureiro_avido sorte_de_nimb].map { |id| pm(id) }).to eq([2, 1, 1, 2, 5, 5])
    expect([pm("en_garde"), acao("en_garde")]).to eq([1, ["acao_de_movimento"]])
    expect([pm("cobrir_de_polvora"), acao("cobrir_de_polvora")]).to eq([1, ["acao_de_movimento"]])
    expect([pm("pirouette"), acao("pirouette")]).to eq([nil, ["acao_de_movimento"]])
    expect(%w[remise estocada_no_flanco golpe_humilhante passo_das_ondas sucesso_atrai_sucesso].map { |id| pm(id) }).to eq([2, 2, 2, 2, 2])
  end

  it "efeitos lidos pela ficha: Pernas do Mar e Presença Paralisante" do
    expect(poder("pernas_do_mar").effects.map { |e| e.values_at("type", "skill", "value") })
      .to eq([["skill_improvement", "acrobacia", 2], ["skill_improvement", "atletismo", 2]])
    expect(poder("presenca_paralisante").effects).to eq([{ "type" => "add_attr_to_skill", "attr" => "car", "skill" => "iniciativa" }])
  end

  it "Duelista: Tabela 1-6 do Heróis de Arton" do
    diffs = duelista.diffs.to_h { |d| [d["nivel"], [d["remove"], d["adiciona"].map { |a| a["id"] }]] }
    expect(diffs).to eq(
      1 => [["audacia"], ["duelo"]], 2 => [["evasao_bucaneiro"], ["escola_de_duelo"]], 4 => [[], ["truques_de_capa"]],
      5 => [["panache"], []], 10 => [["evasao_aprimorada"], ["tecnica_avancada"]], 20 => [["sorte_de_nimb"], ["duelista_lendario"]]
    )
    duelo = duelista.diffs.first["adiciona"].first["description"]
    expect(duelo).to include("A cada cinco níveis, você pode gastar +1 PM")
    expect(duelo).not_to include("17º")
    custos = duelista.diffs.flat_map { |d| d["adiciona"] }.to_h { |a| [a["id"], a["costs"]] }.compact
    expect(custos).to eq("duelo" => [{ "value" => 2, "type" => "PM" }], "truques_de_capa" => [{ "value" => 2, "type" => "PM" }])
  end
end
