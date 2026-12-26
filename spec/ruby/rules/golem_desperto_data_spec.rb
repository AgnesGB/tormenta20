# frozen_string_literal: true

require_relative "../spec_helper"

# Golens despertos (Ameaças de Arton, p. 134–135) e o chassi mashin (p. 160–161).
RSpec.describe "dados do golem desperto de Ameaças de Arton" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)

  # [atributos do chassi, deslocamento, deslocamento não reduzido por armadura]
  chassis = {
    "chassi_de_barro" => [{ "constituicao" => 2 }, 9, nil],
    "chassi_de_bronze" => [{ "chosen" => 2 }, 9, true],
    "chassi_de_carne" => [{ "constituicao" => 2, "forca" => 1, "carisma" => -1 }, 6, true],
    "chassi_de_espelhos" => [{ "carisma" => 2, "sabedoria" => 1, "constituicao" => -1 }, 9, nil],
    "chassi_de_gelo_eterno" => [{ "constituicao" => 2 }, 6, true],
    "chassi_de_pedra" => [{ "constituicao" => 2 }, 6, true],
    "chassi_de_sucata" => [{ "forca" => 1, "constituicao" => 1 }, 6, true],
    "chassi_mashin" => [{ "chosen" => 2 }, 9, nil]
  }

  chassis.each do |id, (atributos, deslocamento, sem_reducao)|
    it "#{id}: atributos e deslocamento do livro" do
      efeitos = poder(id).effects
      expect([poder(id).type, efeitos["chassis_attributes"], efeitos["movement"], efeitos["movement_unaffected_by_armor"]])
        .to eq(["habilidade_de_raca", atributos, deslocamento, sem_reducao])
    end
  end

  it "o chassi de ferro do Jogo do Ano continua como estava" do
    expect(poder("chassi").effects.slice("movement", "defense_bonus", "armor_penalty")).to eq("movement" => 6, "defense_bonus" => 2, "armor_penalty" => -2)
  end

  it "imunidades e reduções de dano dos chassis" do
    expect(poder("chassi_de_carne").effects["immunities"]).to eq(%w[metamorfose trevas])
    expect(poder("chassi_de_gelo_eterno").effects.slice("immunities", "damage_reduction")).to eq("immunities" => %w[frio], "damage_reduction" => { "fogo" => 10 })
    expect(poder("chassi_de_pedra").effects["damage_reduction"]).to eq("corte" => 5, "fogo" => 5, "perfuracao" => 5)
  end

  it "fontes de energia que o chassi proíbe" do
    expect(poder("chassi_de_carne").effects["forbidden_energy_sources"]).to eq(%w[elemental_agua elemental_fogo vapor])
    expect(poder("chassi_de_gelo_eterno").effects["forbidden_energy_sources"]).to eq(%w[elemental_fogo vapor])
  end

  it "fontes de energia além da elemental" do
    expect(poder("fonte_alquimica").effects["consume_alchemical_item"]).to eq("action" => "padrão", "recover_pm" => 1)
    expect(poder("fonte_sagrada").effects["spell_choice"]).to eq("type" => "divina", "circle" => 1, "attribute" => "sabedoria")
    expect(poder("fonte_a_vapor").effects["immunities"]).to eq(%w[fogo])
    expect(poder("fonte_a_vapor").effects["steam_jet"]).to include("damage_per_pm" => "1d6", "save_dc_attribute" => "constituicao")
  end

  it "as dez maravilhas mecânicas do mashin" do
    maravilhas = %w[adaptacao_elemental arma_acoplada arma_elemental auxilio_de_mira caminho_da_perfeicao canalizar_reparos canhao_energetico
                    dinamo_de_mana pernas_aprimoradas reservatorio_alquimico]
    expect(maravilhas.map { |id| poder(id)&.type }.uniq).to eq(["habilidade_de_raca"])
    expect(poder("pernas_aprimoradas").effects).to eq("cost_pm" => 2, "scene_bonus" => { "movement" => 6, "atletismo" => 5 })
    expect(poder("canalizar_reparos").effects["heal_per_pm"]).to eq(5)
    expect(poder("auxilio_de_mira").effects).to eq("cost_pm" => 1, "ranged_crit_range_bonus" => 2)
  end
end
