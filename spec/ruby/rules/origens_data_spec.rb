# frozen_string_literal: true

require_relative "../spec_helper"

# Origens (Jogo do Ano, p. 84–95; Heróis de Arton, p. 46–53; Atlas de Arton, p. 470–479).
RSpec.describe "dados das origens" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)

  it "são 35 do Jogo do Ano, 30 de Heróis de Arton e 66 do Atlas de Arton" do
    livros = Tormenta20::Models::Origem.all.group_by(&:livro_id).transform_values(&:size)
    expect(livros.values_at("herois_de_arton", "atlas_de_arton")).to eq([30, 66])
    expect(livros.values.sum).to eq(131)
  end

  it "todo poder único existe e é habilidade de origem" do
    Tormenta20::Models::Origem.all.each do |origem|
      next if origem.unique_power.to_s.empty?

      expect(poder(origem.unique_power)&.type).to eq("habilidade_unica_origem"), origem.id
    end
  end

  it "Rede de Contatos interroga em uma hora; Confissão, em um minuto" do
    expect(poder("rede_de_contatos").description).to include("sem custo e em uma hora")
    expect(poder("confissao").description).to include("sem custo e em um minuto")
  end

  it "Palpite Fundamentado e Cultura Exótica seguem o texto do Jogo do Ano" do
    expect(poder("palpite_fundamentado").description).to include("gastar 2 PM para substituir um teste de qualquer perícia")
    expect(poder("cultura_exotica").description).to include("gastar 1 PM para fazer um teste de perícia somente treinada")
  end

  it "Guardião Glacial e Recruta da Fênix têm a redução de dano no formato lido pela ficha" do
    expect(poder("guardiao_glacial").effects["reducao_de_dano"]).to eq("frio" => 5)
    expect(poder("recruta_da_fenix").effects["reducao_de_dano"]).to eq("fogo" => 5)
  end
end
