# frozen_string_literal: true

require_relative "../spec_helper"

# Melhorias, materiais especiais e encantos conferidos com os livros: Jogo do Ano (Tabelas 3-8 e 3-9, p. 164–167, e
# encantos, p. 334–341), Heróis de Arton (Tabela 3-5 e encantos), Deuses de Arton (Tabela 1-4) e Ameaças de Arton
# (Tabela 3-4, p. 400). Os números abaixo são os que a ficha aplica.
RSpec.describe "dados de itens superiores" do
  efeito = lambda do |registro, tipo, campo = "value"|
    lista = registro.effects.is_a?(Hash) ? registro.effects.values.flatten : Array(registro.effects)
    lista.find { |e| e["type"] == tipo }&.fetch(campo, nil)
  end

  it "tem todas as melhorias, materiais e encantos dos quatro livros" do
    expect([Tormenta20::Models::Melhoria.count, Tormenta20::Models::MaterialEspecial.count, Tormenta20::Models::Encantamento.count])
      .to eq([48, 14, 161])
  end

  # id => [tipo do efeito, valor]
  melhorias_do_livro = {
    "certeira" => ["bonus_ataque", 1], "pungente" => ["bonus_ataque", 2], "cruel" => ["bonus_dano", 1], "atroz" => ["bonus_dano", 2],
    "equilibrada" => ["bonus_manobra", 2], "macica" => ["multiplicador_critico", 1], "precisa" => ["margem_ameaca", 1],
    "ajustada" => ["reducao_penalidade_armadura", 1], "sob_medida" => ["reducao_penalidade_armadura", 2],
    "delicada" => ["aplica_atributo_defesa", 1], "reforcada" => ["bonus_defesa", 1], "selada" => ["bonus_teste_resistencia", 1],
    "canalizador" => ["aumento_limite_pm", 1], "potencializador" => ["aumento_limite_pm", 2], "poderoso" => ["aumento_cd_magia", 1],
    "vigilante" => ["bonus_defesa", 2], "guarda" => ["bonus_defesa", 1], "discreto" => ["reducao_espacos", 1]
  }

  it "melhorias dão os valores das tabelas" do
    melhorias_do_livro.each do |id, (tipo, valor)|
      expect(efeito.call(Tormenta20::Models::Melhoria.find(id), tipo)).to eq(valor), id
    end
    expect(efeito.call(Tormenta20::Models::Melhoria.find("reforcada"), "aumento_penalidade_armadura")).to eq(1)
  end

  it "melhorias de aparência mexem nas perícias sociais" do
    pericias = lambda do |id|
      Tormenta20::Models::Melhoria.find(id).effects.select { |e| e["type"].include?("pericia") && e["condicao"].nil? }
                                                   .map { |e| [e["pericia"], e["value"]] }
    end
    expect(pericias.call("banhado_a_ouro")).to eq([["Diplomacia", 2]])
    expect(pericias.call("cravejado_de_gemas")).to eq([["Enganação", 2]])
    expect(pericias.call("macabro")).to eq([["Intimidação", 2], ["Diplomacia", -2]])
  end

  it "melhorias situacionais trazem a condição" do
    %w[polida pressurizada].each do |id|
      expect(Tormenta20::Models::Melhoria.find(id).effects.map { |e| e["condicao"] }.compact).not_to be_empty, id
    end
  end

  # id => [arma, armadura leve, armadura pesada, escudo, esotérico]; nil onde a tabela traz um traço.
  precos_do_livro = {
    "aco_rubi" => [6000, 3000, 6000, 3000, 6000], "adamante" => [3000, 6000, 18_000, 6000, 3000],
    "gelo_eterno" => [600, 1500, 3000, 1500, 3000], "madeira_tollon" => [1500, nil, nil, 1500, 1500],
    "materia_vermelha" => [1500, 6000, 18_000, 6000, 3000], "mitral" => [1500, 1500, 12_000, 1500, 3000],
    "casco_de_monstro" => [750, 750, 6000, 750, 6000], "lanajuste" => [600, 1500, 3000, 1500, 3000], "prata" => [600, 1500, 3000, 1500, 400]
  }

  it "preço adicional dos materiais especiais bate com as Tabelas 3-9 e 3-4" do
    precos_do_livro.each do |id, valores|
      precos = Tormenta20::Models::MaterialEspecial.find(id).price_modifier.to_h
      expect(precos.values_at("arma", "armadura_leve", "armadura_pesada", "escudo", "esoterico")).to eq(valores), id
    end
    raros = Tormenta20::Models::MaterialEspecial.where.not(id: precos_do_livro.keys)
    expect(raros.map { |m| m.price_modifier.to_h }).to all(be_empty)
  end

  it "materiais dão os efeitos do livro em cada tipo de item" do
    de = ->(id, tipo_item, tipo, campo = "value") { Array(Tormenta20::Models::MaterialEspecial.find(id).effects[tipo_item]).find { |e| e["type"] == tipo }&.fetch(campo) }

    expect([de.call("mitral", "arma", "margem_ameaca"), de.call("mitral", "armadura_leve", "reducao_penalidade_armadura"),
            de.call("mitral", "armadura_pesada", "aplica_atributo_defesa")]).to eq([1, 2, 2])
    expect(%w[armadura_leve armadura_pesada escudo].map { |t| de.call("adamante", t, "reducao_dano") }).to eq([2, 5, 2])
    expect(de.call("adamante", "arma", "aumento_passo_dano")).to eq(1)
    expect(%w[armadura_leve armadura_pesada escudo].map { |t| de.call("gelo_eterno", t, "reducao_dano") }).to eq([5, 10, 5])
    expect([de.call("gelo_eterno", "arma", "dano_extra"), de.call("materia_vermelha", "arma", "dano_extra", "dados")]).to eq([2, "1d6"])
    expect(%w[armadura_leve armadura_pesada].map { |t| de.call("quitina_razza", t, "bonus_percepcao_e_defesa", "defesa") }).to eq([1, 2])
  end

  # id => { tipo do efeito => valor }
  encantos_do_livro = {
    "formidavel" => { "bonus_ataque" => 2, "bonus_dano" => 2 }, "magnifica" => { "bonus_ataque" => 4, "bonus_dano" => 4 },
    "energetica" => { "bonus_ataque" => 4 }, "defensora" => { "bonus_defesa" => 2 }, "defensor" => { "bonus_defesa" => 2 },
    "guardiao" => { "bonus_defesa" => 4 }, "protetor" => { "bonus_teste_resistencia" => 2 }, "temeraria" => { "bonus_defesa" => -2 },
    "dilacerante" => { "dano_extra_critico" => 10 }, "abascanto" => { "resistencia_magia" => 5 }
  }

  it "encantos dão os valores do livro" do
    encantos_do_livro.each do |id, valores|
      valores.each { |tipo, valor| expect(efeito.call(Tormenta20::Models::Encantamento.find(id), tipo)).to eq(valor), "#{id} #{tipo}" }
    end
    expect(Tormenta20::Models::Encantamento.find("ameacadora").effects.map { |e| e["type"] }).to eq(["margem_ameaca_dobro"])
    dados = %w[flamejante congelante corrosiva eletrica tumular].map { |id| efeito.call(Tormenta20::Models::Encantamento.find(id), "dano_extra", "dados") }
    expect(dados).to eq(%w[1d6 1d6 1d6 1d6 1d8])
  end
end
