# frozen_string_literal: true

require_relative "../spec_helper"

# Poderes gerais de combate — Jogo do Ano, p. 124–128; Heróis de Arton, p. 78–80; Ameaças de Arton.
RSpec.describe "dados dos poderes de combate" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")

  let(:poderes) { Tormenta20::Models::Poder.where(type: "poder_combate").to_a }

  it "são 67, com os nomes do livro" do
    expect(poderes.size).to eq(67)
    expect(%w[estilo_de_arremeso carga_de_cavalaria finta_aprimorada].map { |id| poder(id).name })
      .to eq(["Estilo de Arremesso", "Carga de Cavalaria", "Finta Aprimorada"])
  end

  it "pré-requisitos só nos formatos que a ficha valida" do
    tipos = poderes.flat_map { |p| Array(p.prerequisites).select { |r| r["sub_type"] == "hard" }.map { |r| r["type"] } }.uniq
    expect(tipos).to match_array(%w[attr_value character_lvl skill_training feature proficiency])
  end

  it "atributos na escala do Jogo do Ano" do
    valores = poderes.flat_map { |p| Array(p.prerequisites).select { |r| r["type"] == "attr_value" }.map { |r| r["value"] } }
    expect(valores.max).to eq(3)
    expect(hard("empunhadura_poderosa")).to eq([{ "type" => "attr_value", "sub_type" => "hard", "attr" => "for", "value" => 3 }])
    expect(hard("estilo_de_duas_armas").map { |r| r["value"] || r["skill"] }).to eq([2, "luta"])
  end

  it "poderes citados como pré-requisito existem" do
    ids = poderes.flat_map { |p| Array(p.prerequisites).select { |r| r["type"] == "feature" && r["sub_type"] == "hard" }.flat_map { |r| Array(r["id"]) } }.uniq
    expect(ids.reject { |id| poder(id) }).to be_empty
  end

  it "nível de personagem, perícias e proficiências" do
    niveis = poderes.to_h { |p| [p.id, hard(p.id).find { |r| r["type"] == "character_lvl" }&.dig("value")] }.compact
    expect(niveis).to eq("ataque_em_arco" => 4, "encastelado" => 5, "matador_de_monstros" => 5, "inexpugnavel" => 6,
                         "precisao_letal" => 11, "fanatico" => 12)
    expect(hard("sentinela_implacavel").select { |r| r["type"] == "skill_training" }.map { |r| r["skill"] }).to eq(%w[iniciativa percepcao])
    expect(hard("finta_aprimorada").map { |r| r["skill"] }).to eq(["enganacao"])
    expect(hard("encouracado").map { |r| r["proficiency"] }).to eq(["armaduras_pesadas"])
    expect(hard("estilo_de_arma_e_escudo").map { |r| r["proficiency"] || r["skill"] }).to eq(%w[luta escudos])
    expect(hard("catafractario").map { |r| r["id"] }).to eq(%w[encouracado ginete])
    expect(hard("disparo_rapido").map { |r| r["id"] }.compact).to eq(["estilo_de_disparo"])
  end

  it "custos em PM" do
    com_custo = poderes.to_h { |p| [p.id, pm(p.id)] }.compact
    expect(com_custo).to eq(
      "arremesso_devastador" => 1, "arremesso_multiplo" => 1, "ataque_com_escudo" => 1, "ataque_com_o_cabo" => 1, "ataque_em_arco" => 2,
      "ataque_pesado" => 1, "bloqueio_com_escudo" => 1, "briga_de_rua" => 1, "contra_ataque" => 2, "corte_lacerante" => 2,
      "derrubar_aprimorado" => 1, "desarmar_aprimorado" => 1, "escudo_heroico" => 1, "estocada_pungente" => 2, "firula_inspiradora" => 1,
      "na_mosca" => 1, "pancada_estonteante" => 2, "piqueiro" => 1, "presenca_aterradora" => 1, "quebrar_aprimorado" => 1,
      "sentinela_implacavel" => 2, "trespassar" => 1
    )
  end

  it "bônus de Defesa condicionais não são permanentes" do
    %w[encouracado estilo_de_uma_arma coragem_aguerrida defesa_armada].each do |id|
      efeito = poder(id).effects.find { |e| e["type"] == "defense_improvement" }
      expect(efeito["condition"]).to be_present, id
    end
  end

  it "texto do Jogo do Ano" do
    expect(poder("bloqueio_com_escudo").description).to start_with("Quando sofre dano, você pode gastar 1 PM para receber redução de dano")
    expect(poder("ataque_poderoso").description).to start_with("Sempre que faz um ataque corpo a corpo, você pode sofrer –2")
    expect(poder("estilo_de_arremeso").description).to include("+2 nas rolagens de dano")
    expect(poder("mira_apurada").description).to start_with("Quando usa a ação mirar")
  end
end
