# frozen_string_literal: true

require_relative "../spec_helper"

# Raças de Ameaças de Arton.
RSpec.describe "dados das raças de Ameaças de Arton" do
  def raca(id) = Tormenta20::Models::Raca.find_by(id: id)
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)

  # [atributos fixos, deslocamento, tamanho, habilidades]
  livro = {
    "bugbear" => [{ "forca" => 2, "destreza" => 1, "carisma" => -1 }, 9, "médio", %w[empunhadura_poderosa_de_bugbear saborear_pavor sentidos_de_predador]],
    "centauro" => [{ "sabedoria" => 2, "forca" => 1, "inteligencia" => -1 }, 12, "grande", %w[avantajado cascos ginete_natural medo_de_altura_centauro]],
    "ceratops" => [{ "constituicao" => 2, "forca" => 1, "destreza" => -1, "inteligencia" => -1 }, 9, "grande",
                   %w[chifres_de_ceratops papel_tribal paquidermico medo_de_altura_ceratops]],
    "elfo_do_mar" => [{ "destreza" => 2, "constituicao" => 1, "inteligencia" => -1 }, 9, "médio", %w[arsenal_do_oceano cria_das_aguas dependencia_de_agua]],
    "finntroll" => [{ "inteligencia" => 2, "constituicao" => 1, "forca" => -1 }, 9, "médio",
                    %w[corpo_vegetal_finntroll presenca_arcana_finntroll regeneracao_vegetal_finntroll intolerancia_a_luz_finntroll]],
    "gnoll" => [{ "constituicao" => 2, "sabedoria" => 1, "inteligencia" => -1 }, 9, "médio", %w[faro_de_gnoll mordida_de_gnoll oportunista_gnoll rendicao]],
    "harpia" => [{ "destreza" => 2, "carisma" => 1, "inteligencia" => -1 }, 9, "médio", %w[asas_de_abutre cria_de_masmorra grito_aterrorizante pes_rapinantes]],
    "hobgoblin" => [{ "constituicao" => 2, "destreza" => 1, "carisma" => -1 }, 9, "médio", %w[arte_da_guerra metalurgia_hobgoblin taticas_de_guerrilha]],
    "kaijin" => [{ "forca" => 2, "constituicao" => 1, "carisma" => -2 }, 9, "médio", %w[couraca_rubra cria_da_tormenta disforme terror_vivo]],
    "kallyanach" => [{}, 9, "médio", %w[ajuste_de_atributo_kallyanach heranca_draconica bencao_de_kallyadranoch]],
    "kappa" => [{ "destreza" => 2, "constituicao" => 1, "carisma" => -1 }, 9, "médio", %w[alma_da_agua carapaca_kappa cura_das_aguas tigela_dagua]],
    "kobold" => [{ "destreza" => 2, "forca" => -1 }, 9, "médio", %w[ajuntamento_escamoso praga_monstruosa sensibilidade_a_luz]],
    "meio_orc" => [{ "forca" => 2 }, 9, "médio", %w[adaptavel criatura_das_profundezas sangue_orc]],
    "minauro" => [{ "forca" => 1 }, 9, "médio", %w[ajuste_de_atributo_minauro faro mente_aberta plurivalente]],
    "moreau" => [{}, 9, "médio", []],
    "nagah" => [{}, 9, "médio", %w[ajuste_de_atributo_nagah cauda_nagah inocencia_dissimulada presentes_de_sszzaas fraquezas_ofidicas]],
    "nezumi" => [{ "constituicao" => 2, "destreza" => 1, "inteligencia" => -1 }, 9, "pequeno",
                 %w[empunhadura_poderosa_de_nezumi pequeno_mas_nao_metade roedor sentidos_murideos]],
    "ogro" => [{ "forca" => 3, "constituicao" => 2, "inteligencia" => -1, "carisma" => -1 }, 9, "grande",
               %w[quanto_maior_o_tamanho maior_a_porrada camada_de_ingenuidade]],
    "orc" => [{ "forca" => 2, "constituicao" => 1, "inteligencia" => -1 }, 9, "médio", %w[feroz habitante_das_cavernas vigor_brutal]],
    "pteros" => [{ "sabedoria" => 2, "destreza" => 1, "inteligencia" => -1 }, 9, "médio",
                 %w[ligacao_natural maos_rudimentares pes_rapinantes_pteros senhor_dos_ceus_pteros sentidos_rapinantes]],
    "soterrado" => [{ "constituicao" => -1 }, 9, "médio", %w[natureza_esqueletica preco_da_nao_vida abraco_gelido esquife_de_gelo_soterrado]],
    "tabrachi" => [{ "constituicao" => 2, "forca" => 1, "carisma" => -1 }, 9, "médio", %w[batraquio linguarudo saltador]],
    "tengu" => [{ "destreza" => 2, "inteligencia" => 1 }, 9, "médio", %w[asas_desorientadoras caminhante_do_ceu espirito_corvino]],
    "trog_anao" => [{ "constituicao" => 2, "forca" => 1, "inteligencia" => -1, "destreza" => -1 }, 6, "médio", %w[mau_cheiro mordida sangue_frio quase_anao]],
    "velocis" => [{ "destreza" => 2, "sabedoria" => 1, "inteligencia" => -1 }, 12, "médio", %w[atraves_de_espinheiros sentidos_selvagens velocista_da_planicie]],
    "voracis" => [{ "destreza" => 2, "constituicao" => 1, "inteligencia" => -1 }, 9, "médio", %w[garras_de_voracis rainha_da_selva sentidos_selvagens]],
    "yidishan" => [{ "carisma" => -2 }, 9, "médio", %w[hibrido_mecanico natureza_organica pecas_metalicas]]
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

  it "atributos à escolha: meio-orc (um, menos Carisma) e yidishan (três, menos Carisma)" do
    expect(raca("meio_orc").chosen_attribute_bonus).to include("count" => 1, "exclude" => ["carisma"])
    expect(raca("yidishan").chosen_attribute_bonus).to include("count" => 3, "exclude" => ["carisma"])
  end

  it "kallyanach, kobold e moreau escolhem habilidades de uma lista" do
    quantidades = %w[kallyanach kobold moreau].to_h { |id| [id, [raca(id).chosen_abilities_amount, raca(id).available_chosen_abilities.size]] }
    expect(quantidades).to eq("kallyanach" => [2, 6], "kobold" => [2, 10], "moreau" => [1, 12])
    expect(%w[kallyanach kobold moreau].flat_map { |id| raca(id).available_chosen_abilities }.reject { |h| poder(h) }).to be_empty
  end

  it "moreau: cada herança dá +1 em um atributo e +1 em dois à escolha" do
    fixos = raca("moreau").available_chosen_abilities.to_h { |id| [id.sub(/heranca_d[ao]_/, ""), poder(id).effects["attribute_bonus"]] }
    expect(fixos.values.map { |bonus| bonus["chosen"] }.uniq).to eq([{ "count" => 2, "value" => 1 }])
    expect(fixos.transform_values { |bonus| bonus.except("chosen").keys.first }).to eq(
      "coruja" => "sabedoria", "hiena" => "sabedoria", "raposa" => "inteligencia", "serpente" => "inteligencia", "bufalo" => "forca", "coelho" => "destreza",
      "crocodilo" => "constituicao", "gato" => "carisma", "leao" => "forca", "lobo" => "carisma", "morcego" => "destreza", "urso" => "constituicao"
    )
  end

  it "Inocência Dissimulada: +2 em Enganação e a troca de perícia por 2 PM" do
    efeitos = poder("inocencia_dissimulada").effects
    expect(efeitos["skill_bonus"]).to eq("enganacao" => 2)
    expect(efeitos["skill_substitution"]).to include("substitute" => "enganacao", "pm" => 2)
    expect(poder("inocencia_dissimulada").description).to include("+2 em Enganação", "2 PM")
  end

  it "armas naturais: dano do livro" do
    dano = lambda do |id, grupo = nil|
      efeitos = poder(id).effects
      (grupo ? efeitos[grupo] : efeitos).then { |e| e["natural_weapon"] || e["arma_natural"] }.values_at("damage", "dano").compact.first
    end
    expect(%w[cascos chifres_de_ceratops mordida_de_gnoll pes_rapinantes linguarudo roedor cauda_nagah garras_de_voracis].map { |id| dano.call(id) })
      .to eq(%w[1d8 1d8 1d6 1d6 1d4 1d6 1d6 1d6])
    expect([dano.call("heranca_do_leao", "mordida"), dano.call("heranca_do_urso", "mordida"), dano.call("heranca_do_lobo", "mordida")]).to eq(%w[1d8 1d8 1d6])
  end
end
