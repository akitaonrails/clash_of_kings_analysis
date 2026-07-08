-- s11冠军场组小格分组联盟cell
local DragonBattleS11ChampionGroupNodeCell = class("DragonBattleS11ChampionGroupNodeCell", function()
    return cc.Layer:create()
end)

function DragonBattleS11ChampionGroupNodeCell:create()
    local view = DragonBattleS11ChampionGroupNodeCell.new()
    Drequire("game.dragonBattle.S11.DragonBattleS11ChampionGroupNodeCell_ui"):create(view, 0)
    view:initView()
    return view
end

function DragonBattleS11ChampionGroupNodeCell:initView()
    self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
    return true
end

function DragonBattleS11ChampionGroupNodeCell:refreshCell(data, idx)
    self.info = data
	self.idx = idx
    if data and not table.isNilOrEmpty(data.alliance) then 
        local info = data.alliance
        self.ui.m_indexTxt:setString(info.dragonBattleRank)
        self.ui.m_kingdomLabel:setString(string.format("#%s %s", info.serverId, info.abbr))

        local playerInfo = GlobalData:call("getPlayerInfo")
        local kingdomLabelColor = (playerInfo:call("getAllianceId") == info.allianceId) and cc.c3b(231, 215, 193) or cc.c3b(193, 226, 231)
        self.ui.m_kingdomLabel:setColor(kingdomLabelColor)
    else
        self.ui.m_kingdomLabel:setString("-")
    end
end

return DragonBattleS11ChampionGroupNodeCell