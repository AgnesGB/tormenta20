# frozen_string_literal: true

require_relative "../spec_helper"

# Raças do Jogo do Ano, p. 19–31.
RSpec.describe "dados das raças do Jogo do Ano" do
  def raca(id) = Tormenta20::Models::Raca.find_by(id: id)
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)

  # [atributos fixos, deslocamento, tamanho, habilidades]
  livro = {
    "humano" => [{}, 9, "médio", %w[versatil]],
    "anao" => [{ "constituicao" => 2, "sabedoria" => 1, "destreza" => -1 }, 6, "médio",
               %w[conhecimento_das_rochas devagar_e_sempre duro_como_pedra tradicao_de_heredrimm]],
    "dahllan" => [{ "sabedoria" => 2, "destreza" => 1, "inteligencia" => -1 }, 9, "médio", %w[amiga_das_plantas armadura_de_allihanna empatia_selvagem_dahllan]],
    "elfo" => [{ "inteligencia" => 2, "destreza" => 1, "constituicao" => -1 }, 12, "médio", %w[graca_de_glorienn sangue_magico sentidos_elficos]],
    "goblin" => [{ "destreza" => 2, "inteligencia" => 1, "carisma" => -1 }, 9, "pequeno", %w[engenhoso espelunqueiro peste_esguia rato_das_ruas]],
    "lefou" => [{ "carisma" => -1 }, 9, "médio", %w[cria_da_tormenta deformidade]],
    "minotauro" => [{ "forca" => 2, "constituicao" => 1, "sabedoria" => -1 }, 9, "médio", %w[chifres couro_rigido faro medo_de_altura]],
    "qareen" => [{ "carisma" => 2, "inteligencia" => 1, "sabedoria" => -1 }, 9, "médio", %w[desejos resistencia_elemental tatuagem_mistica]],
    "golem" => [{ "forca" => 2, "constituicao" => 1, "carisma" => -1 }, 6, "médio", %w[chassi criatura_artificial fonte_elemental proposito_de_criacao]],
    "hynne" => [{ "destreza" => 2, "carisma" => 1, "forca" => -1 }, 6, "pequeno", %w[arremessador pequeno_e_rechonchudo sorte_salvadora]],
    "kliren" => [{ "inteligencia" => 2, "carisma" => 1, "forca" => -1 }, 9, "médio", %w[hibrido engenhosidade ossos_frageis vanguardista]],
    "medusa" => [{ "destreza" => 2, "carisma" => 1 }, 9, "médio", %w[cria_de_megalokk natureza_venenosa olhar_atordoante]],
    "osteon" => [{ "constituicao" => -1 }, 9, "médio", %w[armadura_ossea memoria_postuma natureza_esqueletica preco_da_nao_vida]],
    "sereia_tritao" => [{}, 9, "médio", %w[cancao_dos_mares mestre_do_tridente transformacao_anfibia]],
    "silfide" => [{ "carisma" => 2, "destreza" => 1, "forca" => -2 }, 9, "minúsculo", %w[asas_de_borboleta espirito_da_natureza magia_das_fadas]],
    "aggelus" => [{ "sabedoria" => 2, "carisma" => 1 }, 9, "médio", %w[heranca_divina luz_sagrada]],
    "sulfure" => [{ "destreza" => 2, "inteligencia" => 1 }, 9, "médio", %w[heranca_divina sombras_profanas]],
    "trog" => [{ "constituicao" => 2, "forca" => 1, "inteligencia" => -1 }, 9, "médio", %w[mau_cheiro mordida reptiliano sangue_frio]]
  }

  livro.each do |id, (atributos, deslocamento, tamanho, habilidades)|
    it "#{id}: atributos, deslocamento, tamanho e habilidades" do
      r = raca(id)
      expect(r.attribute_bonuses).to eq(atributos)
      expect([r.movement, r.size]).to eq([deslocamento, tamanho])
      expect(r.racial_abilities).to match_array(habilidades)
      expect(habilidades.reject { |h| poder(h) }).to be_empty
    end
  end

  it "Natureza Venenosa: movimento e 1 PM para envenenar a arma" do
    expect(poder("natureza_venenosa").effects["activated"]).to include("action" => "movimento", "cost_pm" => 1, "poison_damage" => "1d12")
  end

  it "Conhecimento das Rochas: o +2 só vale no subterrâneo" do
    expect(poder("conhecimento_das_rochas").effects["skill_bonus"].map { |b| b.values_at("skill", "value", "condition") })
      .to eq([["percepcao", 2, "subterraneo"], ["sobrevivencia", 2, "subterraneo"]])
  end
end
