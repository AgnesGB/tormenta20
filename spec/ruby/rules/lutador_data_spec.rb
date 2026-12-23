# frozen_string_literal: true

require_relative "../spec_helper"

# Lutador — Tormenta20 Jogo do Ano, p. 75–77 (Tabela 1-16); Heróis de Arton, p. 24–25 (Atleta, Tabela 1-4) e 73–74.
RSpec.describe "dados do Lutador" do
  def poder(id) = Tormenta20::Models::Poder.find_by(id: id)
  def hard(id) = Array(poder(id).prerequisites).select { |r| r["sub_type"] == "hard" }
  def pm(id) = Array(poder(id).costs).find { |c| c["type"] == "PM" }&.dig("value")
  def acao(id) = Array(poder(id).costs).map { |c| c["type"] } - ["PM"]
  def requisito(id) = hard(id).map { |r| r["id"] || r["skill"] || r["prefix"] || (r["attr"] ? [r["attr"], r["value"]] : r["value"]) }
  def efeitos(id) = Array(poder(id).effects).map { |e| e["type"] }

  let(:lutador) { Tormenta20::Models::Classe.find_by(id: "lutador") }
  let(:atleta) { Tormenta20::Models::ClasseVariante.find_by(id: "atleta") }
  let(:herois) do
    %w[aquecimento caminhar_pelas_paredes caminho_suave combinacao_boca_do_estomago combinacao_chute_circular
       combinacao_chute_no_joelho combinacao_esquiva_tecnica combinacao_quebra_guarda combinacao_um_dois
       combinacao_tecnica_de_sacrificio corpo_fechado danca_marcial gingado_elusivo invencivel jogo_de_pernas
       mestre_das_combinacoes rilhar_os_dentes rolamento_escapatorio ruas_furiosas sequencia_defensiva]
  end

  it "lista os 23 poderes do livro básico e os 20 do Heróis de Arton, todos existentes" do
    expect(lutador.powers.size).to eq(43)
    expect(lutador.powers.uniq.size).to eq(43)
    expect(lutador.powers.reject { |id| poder(id) }).to be_empty
    expect(lutador.powers).to include("arma_improvisada", "valentao_lutador", "voadora", *herois)
    expect(lutador.powers).not_to include("briga", "golpe_relampago", "casca_grossa", "facanha_atletica", "corpo_ideal")
    expect(herois.map { |id| poder(id).livro_id }.uniq).to eq(["herois_de_arton"])
  end

  it "características: PV, PM, perícias e proficiências" do
    expect(lutador.hit_points).to include("initial" => 20, "per_level" => 5)
    expect(lutador.mana_points).to include("per_level" => 3)
    expect(lutador.skills["mandatory"].map { |s| s["name"] }).to eq(%w[Fortitude Luta])
    expect(lutador.skills["choose_amount"]).to eq(4)
    expect(lutador.skills["choose_from"].size).to eq(11)
    expect(lutador.proficiencies).to include("weapons" => [], "armors" => [], "shields" => false)
  end

  it "Tabela 1-16: habilidades de classe e níveis" do
    niveis = lutador.progression.to_h { |p| [p["level"], p["abilities"] - ["poder_de_lutador"]] }.reject { |_, v| v.empty? }
    expect(niveis).to eq(1 => %w[briga golpe_relampago], 3 => ["casca_grossa"], 5 => ["golpe_cruel"], 9 => ["golpe_violento"], 20 => ["dono_da_rua"])
    expect(lutador.progression.select { |p| p["abilities"].include?("poder_de_lutador") }.map { |p| p["level"] }).to eq((2..20).to_a)
    expect(lutador.abilities).to eq(%w[briga golpe_relampago casca_grossa golpe_cruel golpe_violento dono_da_rua])
    expect(lutador.abilities.reject { |id| poder(id) }).to be_empty
  end

  it "Briga: dano desarmado por nível e por tamanho" do
    briga = poder("briga").effects.first
    expect(briga).to include("type" => "unarmed_damage", "lethal" => "letal_ou_nao_letal")
    expect(briga["damage_by_level"]).to eq("1" => "1d6", "5" => "1d8", "9" => "1d10", "13" => "2d6", "17" => "2d8")
    expect(briga["size_steps"]).to eq("minusculo" => -1, "grande" => 1, "enorme" => 1, "colossal" => 2)
    expect(poder("briga").prerequisites.first).to include("sub_type" => "soft", "value" => [1, 5, 9, 13, 17])
    expect(poder("dono_da_rua").effects.last).to include("type" => "damage_improvement", "value" => "2d10")
  end

  it "Casca Grossa, Golpe Cruel e Golpe Violento" do
    expect(poder("casca_grossa").prerequisites.first).to include("sub_type" => "soft", "value" => [3, 7, 11, 15, 19])
    expect(poder("casca_grossa").effects.first).to include("type" => "add_defense_attr", "attr" => "con", "limit" => "nivel_do_personagem")
    expect(poder("casca_grossa").effects.last).to include("type" => "defense_improvement", "value" => 1, "levels" => [7, 11, 15, 19])
    expect(poder("casca_grossa").effects.last["requirement"]).to be_present
    expect(poder("golpe_cruel").effects.first).to include("type" => "critical_improvement", "value" => 1, "weapon" => "desarmado")
    expect(poder("golpe_violento").effects.first).to include("type" => "critical_damage_improvement", "value" => 1, "weapon" => "desarmado")
    expect([requisito("golpe_cruel"), requisito("golpe_violento"), requisito("dono_da_rua")]).to eq([[5], [9], [20]])
  end

  it "pré-requisitos do Jogo do Ano" do
    expect(requisito("chave")).to eq([["int", 1], "lutador_de_chao", 4])
    expect(requisito("confianca_dos_ringues")).to eq([8])
    expect(requisito("imobilizacao")).to eq(["chave", 8])
    expect(requisito("lingua_dos_becos")).to eq([["for", 1], "intimidacao"])
    expect(requisito("nome_na_arena")).to eq([11])
    expect(requisito("punhos_de_adamante")).to eq([8])
    expect(requisito("sarado")).to eq([["for", 3]])
    expect(requisito("sequencia_destruidora")).to eq(["trocacao", 12])
    expect(requisito("trincado")).to eq([["con", 3], "sarado", 10])
    expect(requisito("trocacao")).to eq([6])
    expect(requisito("trocacao_tumultuosa")).to eq(["trocacao", 8])
    livres = %w[arma_improvisada ate_acertar aumento_de_atributo_lutador bracos_calejados cabecada convencido golpe_baixo
                golpe_imprudente lutador_de_chao rasteira valentao_lutador voadora]
    expect(livres.map { |id| hard(id) }).to all(be_empty)
  end

  it "pré-requisitos do Heróis de Arton" do
    expect(requisito("caminhar_pelas_paredes")).to eq(["atletismo"])
    expect(requisito("caminho_suave")).to eq([["sab", 1]])
    expect(requisito("combinacao_um_dois")).to eq(["jogo_de_pernas"])
    expect(requisito("danca_marcial")).to eq(%w[acrobacia atuacao])
    expect(requisito("gingado_elusivo")).to eq(["danca_marcial", 7])
    expect(requisito("invencivel")).to eq(["nome_na_arena", 17])
    expect(requisito("jogo_de_pernas")).to eq([["des", 1]])
    expect(requisito("rolamento_escapatorio")).to eq(["acrobacia"])
    # Os poderes de Combinação pedem outro poder da família: prefixo, e não um id inventado.
    chute = { "type" => "any_feature_prefix", "sub_type" => "hard", "prefix" => "combinacao_", "count" => 1, "except" => "combinacao_chute_circular" }
    expect(hard("combinacao_chute_circular")).to eq([chute])
    expect(hard("combinacao_esquiva_tecnica").first).to include("prefix" => "combinacao_", "count" => 1, "except" => "combinacao_esquiva_tecnica")
    expect(hard("mestre_das_combinacoes")).to eq([{ "type" => "any_feature_prefix", "sub_type" => "hard", "prefix" => "combinacao_", "count" => 2 }])
    todos = lutador.powers.flat_map { |id| hard(id) }.select { |r| r["type"] == "feature" }.flat_map { |r| Array(r["id"]) }
    expect(todos.reject { |id| poder(id) }).to be_empty
    livres = %w[aquecimento combinacao_boca_do_estomago combinacao_chute_no_joelho combinacao_quebra_guarda
                combinacao_tecnica_de_sacrificio corpo_fechado rilhar_os_dentes ruas_furiosas sequencia_defensiva]
    expect(livres.map { |id| hard(id) }).to all(be_empty)
  end

  it "custos em PM e ações" do
    expect(%w[golpe_relampago cabecada golpe_baixo rasteira voadora lingua_dos_becos].map { |id| pm(id) }).to eq([1, 2, 2, 2, 2, 1])
    expect(%w[sequencia_destruidora trocacao_tumultuosa disciplina_atletica corpo_fechado rilhar_os_dentes].map { |id| pm(id) }).to eq([2, 2, 2, 1, 1])
    expect(%w[combinacao_boca_do_estomago combinacao_chute_circular combinacao_chute_no_joelho combinacao_esquiva_tecnica].map { |id| pm(id) })
      .to eq([1, 2, 1, 2])
    expect(%w[combinacao_quebra_guarda combinacao_um_dois combinacao_tecnica_de_sacrificio danca_marcial gingado_elusivo].map { |id| pm(id) })
      .to eq([1, 1, 1, 2, 2])
    expect(poder("facanha_atletica").costs.first.values_at("value", "limit")).to eq(%w[a_sua_escolha forca])
    expect(poder("caminho_suave").costs.first.values_at("value", "limit")).to eq(%w[a_sua_escolha sabedoria])
    expect(pm("trocacao")).to eq("1_por_ataque_ja_realizado_no_turno")
    expect([acao("nome_na_arena"), acao("imobilizacao"), acao("aquecimento"), acao("danca_marcial")])
      .to eq([["acao_completa"], ["acao_completa"], ["acao_completa"], ["acao_de_movimento"]])
    expect(%w[briga casca_grossa golpe_cruel golpe_violento dono_da_rua sarado trincado convencido].map { |id| poder(id).costs }).to all(be_nil.or(be_empty))
  end

  it "textos do Jogo do Ano (e não os da edição anterior)" do
    expect(poder("golpe_relampago").description).to include("ação agredir")
    expect(poder("dono_da_rua").description).to include("ação agredir", "2d10")
    expect(poder("trocacao_tumultuosa").description).to include("ação agredir", "gastar 2 PM")
    expect(poder("arma_improvisada").description).to include("conta como fazer um ataque desarmado")
    expect(poder("confianca_dos_ringues").description).to include("2 PM temporários (cumulativos)", "igual ao seu nível")
    expect(poder("convencido").description).to include("resistência a medo e mental +5")
    expect(poder("nome_na_arena").description).to include("ação completa", "Luta (CD 10)", "+2 para cada 10 pontos")
    expect(poder("punhos_de_adamante").description).to include("redução de dano")
    expect(poder("sarado").description).to include("em Fortitude", "testes de Diplomacia")
    expect(poder("sequencia_destruidora").description).to include("bônus cumulativo de +4")
    expect(poder("golpe_baixo").description).to include("CD For", "apenas uma vez por cena")
    expect(poder("rasteira").description).to include("até uma categoria de tamanho maior")
    descricoes = (lutador.powers + lutador.abilities).map { |id| poder(id).description }
    expect(descricoes.grep(/ação atacar|modificador de|bônus de (Força|Constituição)|resistência a dano/)).to be_empty
  end

  it "efeitos lidos pela ficha" do
    expect(poder("sarado").effects.map { |e| [e["type"], e["attr"], e["skill"]] })
      .to eq([["add_PV_attr", "for", nil], %w[add_attr_to_skill for fortitude], %w[switch_skill_attr for diplomacia]])
    expect(poder("bracos_calejados").effects.first).to include("type" => "add_defense_bonus_attr", "attr" => "for", "limit" => "nivel_do_personagem")
    expect(poder("trincado").effects.first).to include("type" => "add_damage_attr", "attr" => "con", "weapon" => "desarmado")
    expect(poder("punhos_de_adamante").effects.first).to include("type" => "ignore_RD", "value" => 10)
    expect(poder("convencido").effects.first).to include("value" => 5, "resistence" => %w[medo mental])
    expect(poder("confianca_dos_ringues").effects.first).to include("type" => "temporary_PM", "value" => 2, "limit_per_scene" => "nivel_do_personagem")
    expect(poder("cabecada").effects.first).to include("condition" => "desprevenido")
    expect(poder("rasteira").effects.first).to include("condition" => "caido")
    expect(efeitos("aumento_de_atributo_lutador")).to eq(["attribute_improvement"])
    # O bônus do Gingado Elusivo só vale contra o efeito hostil: não pode entrar em Reflexos o tempo todo.
    expect(poder("gingado_elusivo").effects.select { |e| e["value"] == 5 }.map { |e| e["requirement"] }).to all(be_present)
    expect(poder("nome_na_arena").effects.first).to include("value" => 2, "duration" => "cena", "test" => { "skill" => "luta", "cd" => 10 })
  end

  it "Atleta: Tabela 1-4 do Heróis de Arton" do
    diffs = atleta.diffs.to_h { |d| [d["nivel"], [d["remove"], d["adiciona"].map { |a| a["id"] }]] }
    expect(diffs).to eq(
      1 => [["golpe_relampago"], ["facanha_atletica"]], 2 => [[], %w[arremesso_atletico poderio_muscular]],
      5 => [["golpe_cruel"], ["mais_alto_e_mais_rapido"]], 9 => [["golpe_violento"], ["disciplina_atletica"]],
      20 => [["dono_da_rua"], ["corpo_ideal"]]
    )
    proprias = diffs.values.flat_map(&:last)
    expect(proprias.reject { |id| poder(id) }).to be_empty
    expect(proprias.map { |id| poder(id).livro_id }.uniq).to eq(["herois_de_arton"])
    expect(atleta.diffs.flat_map { |d| d["adiciona"] }.map { |a| a["description"] }).to eq(proprias.map { |id| poder(id).description })
    expect(poder("mais_alto_e_mais_rapido").effects.first).to eq("type" => "move_improvement", "value" => 3)
    expect(poder("poderio_muscular").effects.first).to include("type" => "grant_spell", "spell" => "primor_atletico", "simulated" => true)
    expect(poder("arremesso_atletico").prerequisites.first).to include("sub_type" => "soft", "value" => [2, 10])
    expect(poder("arremesso_atletico").description).to include("de curto para médio e de médio para longo", "A partir do 10º nível")
    expect(poder("corpo_ideal").effects.map { |e| e["type"] }).to eq(%w[immunity RD_improvement damage_improvement])
    expect(poder("corpo_ideal").effects.first["immunity"]).to eq(%w[cansaco metabolismo veneno])
    expect(poder("disciplina_atletica").effects.first).to include("type" => "reroll", "skill" => "atletismo")
  end
end
