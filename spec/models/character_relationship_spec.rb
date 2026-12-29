require 'rails_helper'

RSpec.describe CharacterRelationship, type: :model do
  let(:source_character) { create(:character) }
  let(:target_character) { create(:character) }

  let(:relationship) do
    build(
      :character_relationship,
      source_character: source_character,
      target_character: target_character
    )
  end
  describe "バリデーション" do
    describe "relation" do
      it "relationが存在すれば有効" do
        relationship.relation = "友人"

        expect(relationship).to be_valid
      end

      it "relationが空なら無効" do
        relationship.relation = nil

        expect(relationship).to be_invalid
      end
    end

    describe "source_to_target_impression" do
      it "10文字なら有効" do
        relationship.source_to_target_impression = "あ" * 10


        expect(relationship).to be_valid
      end

      it "11文字なら無効" do
        relationship.source_to_target_impression = "あ" * 11

        expect(relationship).to be_invalid
      end
    end

    describe "target_to_source_impression" do
      it "10文字なら有効" do
        relationship.target_to_source_impression = "あ" * 10

        expect(relationship).to be_valid
      end

      it "11文字なら無効" do
        relationship.target_to_source_impression = "あ" * 11


        expect(relationship).to be_invalid
      end
    end

    describe "characters_must_be_different" do
      it "本人と相手が別の人物なら有効" do
        expect(relationship).to be_valid
      end

      it "本人と相手が同じ人物なら無効" do
        relationship.target_character = source_character

        expect(relationship).to be_invalid
      end
    end

    describe "relationship_must_be_unique" do
      let(:another_character) { create(:character) }

      before do
        create(
          :character_relationship,
          source_character: source_character,
          target_character: target_character
        )
      end

      it "同じ向きの人物関係は重複して登録できない" do
        duplicate_relationship = build(
          :character_relationship,
          source_character: source_character,
          target_character: target_character
        )

        expect(duplicate_relationship).to be_invalid
      end

      it "逆向きの人物関係も重複して登録できない" do
        reverse_relationship = build(
          :character_relationship,
          source_character: target_character,
          target_character: source_character
        )

        expect(reverse_relationship).to be_invalid
      end

      it "別の人物との関係なら登録できる" do
        another_relationship = build(
          :character_relationship,
          source_character: source_character,
          target_character: another_character
        )

        expect(another_relationship).to be_valid
      end
    end
  end

  describe "scope" do
    let(:incident) { create(:incident) }
    let(:another_incident) { create(:incident) }

    let(:character_a) { create(:character, incident: incident) }
    let(:character_b) { create(:character, incident: incident) }
    let(:character_c) { create(:character, incident: incident) }

    let(:character_d) { create(:character, incident: another_incident) }
    let(:character_e) { create(:character, incident: another_incident) }

    let!(:relationship_ab) do
      create(
        :character_relationship,
        source_character: character_a,
        target_character: character_b
      )
    end

    let!(:relationship_bc) do
      create(
        :character_relationship,
        source_character: character_b,
        target_character: character_c
      )
    end

    let!(:relationship_de) do
      create(
        :character_relationship,
        source_character: character_d,
        target_character: character_e
      )
    end

    describe ".for_incident" do
      it "指定した事件の人物関係を取得できる" do
        expect(
          CharacterRelationship.for_incident(incident)
        ).to match_array([ relationship_ab, relationship_bc ])
      end

      it "別の事件の人物関係を取得しない" do
        expect(
          CharacterRelationship.for_incident(incident)
        ).not_to include(relationship_de)
      end
    end

    describe ".for_character" do
      it "指定した人物がsource_characterの場合に取得できる" do
        expect(
          CharacterRelationship.for_character(character_a)
        ).to include(relationship_ab)
      end

      it "指定した人物がtarget_characterの場合に取得できる" do
        expect(
          CharacterRelationship.for_character(character_c)
        ).to include(relationship_bc)
      end

      it "指定した人物と無関係な人物関係を取得しない" do
        expect(
          CharacterRelationship.for_character(character_a)
        ).to match_array([ relationship_ab ])
      end
    end

    describe "scopeの組み合わせ" do
      it "指定した事件と人物の両方で絞り込める" do
        expect(
          CharacterRelationship.for_incident(incident)
                              .for_character(character_b)
        ).to match_array([ relationship_ab, relationship_bc ])
      end

      it "別の事件に所属する人物の関係を取得しない" do
        expect(
          CharacterRelationship.for_incident(incident)
                              .for_character(character_d)
        ).to be_empty
      end
    end
  end

  describe "#other_character" do
    it "source_characterを渡すとtarget_characterを返す" do
      expect(relationship.other_character(source_character)).to eq(target_character)
    end

    it "target_characterを渡すとsource_characterを返す" do
      expect(relationship.other_character(target_character)).to eq(source_character)
    end
  end

  describe "#impression_from" do
    it "source_characterを渡すとsource_to_target_impressionを返す" do
      relationship.source_to_target_impression = "信頼している"

      expect(
        relationship.impression_from(source_character)
      ).to eq("信頼している")
    end

    it "target_characterを渡すとtarget_to_source_impressionを返す" do
      relationship.target_to_source_impression = "頼りになる"

      expect(
        relationship.impression_from(target_character)
      ).to eq("頼りになる")
    end
  end
end
