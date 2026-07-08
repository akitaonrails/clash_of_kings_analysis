local DragonBattleS12TeamPlayerRankViewCell = class("DragonBattleS12TeamPlayerRankViewCell", cc.TableViewCell)

function DragonBattleS12TeamPlayerRankViewCell:create()
    local cell = DragonBattleS12TeamPlayerRankViewCell.new()
    Drequire("game.dragonBattle.S12.DragonBattleS12TeamPlayerRankViewCell_ui"):create(cell, 0)
    return cell
end

function DragonBattleS12TeamPlayerRankViewCell:refreshCell(param)
    local info_pic      = param.pic or ""
    local info_picVer   = tonumber(param.picVer)
    local info_uid      = param.uid or ""
    local info_picfraId = param.picfraId or ""
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 65)
    self.ui.m_icon:removeAllChildren()
    self.ui.m_icon:addChild(headIcon)

    local nameStr = param.name or ""
    -- if string.len(nameStr) > 8 then
    --     nameStr = CCCommonUtilsForLua:call("subStrByUtf8", nameStr, 0, 8)
    --     nameStr = nameStr .. "..."
    -- end
    if not string.isNilOrEmpty(param.abbr) then
        nameStr = string.format("(%s)%s", param.abbr, param.name)
    end
    self.ui.m_nameTxt:setString(nameStr)

    self.ui.m_lbRanking:setString(param.rank)
    self.ui.m_lbContribution:setString(param.contribution)
    self.ui.m_lbJoinCount:setString(param.joinCount)
    self.ui.m_lbScore:setString(param.score)
end

function DragonBattleS12TeamPlayerRankViewCell:round(num)
    return math.floor(num + 0.5)
end

return DragonBattleS12TeamPlayerRankViewCell