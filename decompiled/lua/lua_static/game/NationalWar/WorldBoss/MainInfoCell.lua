local MainInfoCell = class("MainInfoCell", cc.TableViewCell)

function MainInfoCell:create(idx)
    local cell = MainInfoCell.new()
    Drequire("game.NationalWar.WorldBoss.MainInfoCell_ui"):create(cell, 0)
    return cell
end

function MainInfoCell:refreshCell(info, idx)
    self.ui.m_numspr1:setVisible(false)
    self.ui.m_numspr2:setVisible(false)
    self.ui.m_numspr3:setVisible(false)
    self.ui.m_text1:setString("")

    local rank = tonumber(info.rank)
    if rank == 1 then
        self.ui.m_numspr1:setVisible(true)
    elseif rank == 2 then
        self.ui.m_numspr2:setVisible(true)
    elseif rank == 3 then 
        self.ui.m_numspr3:setVisible(true)
    else
        self.ui.m_text1:setString(tostring(rank))
    end

    self.ui.m_text2:setString(tostring(info.sid))
    self.ui.m_text3:setString(CC_CMDITOA(info.score))
    self.ui.m_text4:setString(info.aliName)

    -- 国旗
    self.ui.m_nodeCountry:removeAllChildren()
    local banner = info.cty
    if banner == nil or banner == "" then
        banner = "UN"
    end
    banner = banner .. ".png"
    local frame = CCLoadSprite:call("getSF", banner)
    if not frame then
        banner = "UN.png"
    end
    local spr = CCLoadSprite:call("createSprite", banner)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 60, true)
    self.ui.m_nodeCountry:addChild(spr)
end

function MainInfoCell:onEnter()

end

function MainInfoCell:onExit()

end

return MainInfoCell