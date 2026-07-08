local BaseCard = Drequire('game.dungeon.DungeonCard')
local ThemeGuideFightCard = class('ThemeGuideFightCard', BaseCard)
local Utils = Drequire('game.formationTrain.utils.Utils')

function ThemeGuideFightCard:create(monsterId)
    local card = ThemeGuideFightCard.new()
    CCBLoadFile('ThemeGuideFightCard', card)
    card:initView(monsterId)
    return card
end

return ThemeGuideFightCard