# frozen_string_literal: true

require_relative "../spec_helper"

# Frade — Deuses de Arton, p. 37–41.
RSpec.describe "dados do Frade" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")
  def acao(id) = Array(poder(id).costs).map { |c| c["type"] } - ["PM"]

  let(:frade) { Tormenta20::Models::Classe.find_by(id: "frade") }
  let(:sacrarios) { frade.powers.grep(/\Asacrario_/) }

  it "lista os 29 poderes do livro, todos existentes, sem a Autoridade Eclesiástica por divindade" do
    expect(frade.powers.size).to eq(29)
    expect(frade.powers).not_to include("autoridade_eclesiastica_divina")
    expect(frade.powers.reject { |id| poder(id) }).to be_empty
  end

  it "todo sacrário custa uma ação padrão e 3 PM" do
    expect(sacrarios.size).to eq(8)
    expect(sacrarios.map { |id| [pm(id), acao(id)] }.uniq).to eq([[3, ["acao_padrao"]]])
  end

  it "custo e ação dos demais poderes ativos" do
    expect([pm("acelerar_sacrario"), acao("acelerar_sacrario")]).to eq([2, []])
    expect([pm("canto_monastico"), acao("canto_monastico")]).to eq([1, ["acao_padrao"]])
    expect([pm("sermao_da_egide"), acao("sermao_da_egide")]).to eq([3, ["acao_padrao"]])
    expect([pm("sermao_da_celeridade"), acao("sermao_da_celeridade")]).to eq([5, []])
    expect([pm("teologia_aplicada"), acao("teologia_aplicada")]).to eq([1, []])
    expect([pm("transferir_sacrario"), acao("transferir_sacrario")]).to eq([1, ["acao_de_movimento"]])
    expect([pm("dadiva_da_fe_frade"), acao("dadiva_da_fe_frade")]).to eq([nil, ["acao_de_movimento"]])
  end

  it "Bênção Fortalecedora pede a magia Bênção, não um poder" do
    expect(hard("bencao_fortalecedora")).to eq([{ "type" => "spell_known", "sub_type" => "hard", "spell" => "bencao" }])
  end
end
