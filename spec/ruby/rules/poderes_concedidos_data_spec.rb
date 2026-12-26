# frozen_string_literal: true

require_relative "../spec_helper"

# Poderes concedidos — Jogo do Ano, p. 132–135; Deuses de Arton, p. 42–47 (Tabela 1-2).
RSpec.describe "dados dos poderes concedidos" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r.is_a?(Hash) && r["sub_type"] == "hard" }

  let(:poderes) { Tormenta20::Models::Poder.where(type: "poder_concedido").to_a }
  let(:maiores) { Tormenta20::Models::Divindade.all.reject { |d| d.rank.to_s == "menor" }.map(&:id) }

  it "são 150: 72 do Jogo do Ano e 78 do Deuses de Arton" do
    expect(poderes.size).to eq(150)
    expect(poderes.count { |p| p.livro_id.to_s == "deuses_de_arton" }).to eq(78)
  end

  it "cada deus maior concede quatro poderes do Jogo do Ano e quatro ou cinco do Deuses de Arton" do
    expect(maiores.size).to eq(20)
    maiores.each do |deus|
      lista = Tormenta20::Models::Poder.by_deity(deus)
      expect(lista.count { |p| p.livro_id.to_s != "deuses_de_arton" }).to eq(4), deus
      expect(lista.count { |p| p.livro_id.to_s == "deuses_de_arton" }).to be_between(4, 5), deus
    end
    expect(%w[gwendolynn mauziell tibar].map { |deus| Tormenta20::Models::Poder.by_deity(deus).map(&:id) })
      .to eq([%w[liberdade_irrestrita], %w[guardei_para_voce], %w[incentivador_da_economia]])
  end

  it "os deuses de cada poder existem" do
    expect(poderes.flat_map { |p| Array(p.deities) }.uniq - Tormenta20::Models::Divindade.pluck(:id)).to be_empty
    expect(poder("coragem_total").deities).to match_array(%w[arsenal khalmyr lin_wu valkaria])
    expect(poder("terror_profundo").deities).to match_array(%w[kallyadranoch megalokk thwor])
  end

  it "textos do Jogo do Ano" do
    expect(poder("aura_de_paz").description).to include("aura de paz com alcance curto")
    expect(poder("aura_restauradora").description).to include("aliados em alcance curto")
    expect(poder("fe_guerreira").description).to include("pode gastar 2 PM para substituir um teste de perícia (exceto testes de ataque)")
    expect(poder("sorte_dos_loucos").description).to eq("Você pode pagar 1 PM para rolar novamente um teste recém realizado. " \
                                                         "Se ainda assim falhar no teste, você perde 1d6 PM.")
  end

  it "pré-requisitos além da devoção, sem texto solto" do
    expect(poderes.flat_map { |p| Array(p.prerequisites) }.reject { |r| r.is_a?(Hash) }).to be_empty
    expect(poderes.select { |p| hard(p.id).any? }.map(&:id)).to match_array(%w[dom_da_imortalidade dom_da_ressurreicao exaltar_honra teurgista_mistico])
    expect(hard("dom_da_imortalidade")).to eq([{ "type" => "class", "sub_type" => "hard", "class" => %w[paladino] },
                                               { "type" => "feature_absent", "sub_type" => "hard", "id" => "dom_da_ressurreicao" }])
    expect(hard("dom_da_ressurreicao").first).to include("class" => %w[clerigo frade])
    expect(hard("exaltar_honra").first["id"].reject { |id| poder(id) }).to be_empty
    expect(hard("teurgista_mistico")).to eq([{ "type" => "class_feature", "sub_type" => "hard", "id" => "magias" }])
  end

  it "magias que o poder ensina existem; 'pode aprender' não ensina" do
    ensinam = poderes.select { |p| p.effects.is_a?(Hash) && p.effects["grants_spell"].is_a?(String) }
    expect(ensinam.map(&:id)).to include("chamado_monstruoso", "trilha_desimpedida", "palavra_de_poder", "manto_ardiloso", "dom_da_profecia")
    expect(ensinam.reject { |p| Tormenta20::Models::Magia.find_by(name: p.effects["grants_spell"]) }.map(&:id)).to be_empty
    %w[caricia_sombria sopro_do_mar].each do |id|
      expect(poder(id).effects).to include("learnable_spell")
      expect(poder(id).effects).not_to include("grants_spell")
    end
  end
end
