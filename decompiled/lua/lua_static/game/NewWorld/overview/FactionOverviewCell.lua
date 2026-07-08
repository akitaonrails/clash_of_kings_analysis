-- 总览轮次列表cell
local FactionOverviewCell = class("FactionOverviewCell", function()
    return cc.Layer:create()
end)

local SprTbl = {
    'icon_xiuxi.png',
    'icon_xuanzhan.png',
    'icon_gongshi.png',
    'icon_fenzheng.png',
    'icon_jiesuan.png',
    'icon_chongci.png',
    'icon_duihuan.png',
}

function FactionOverviewCell:create(idx)
    local ret = FactionOverviewCell.new()
    utils.getExtendClass( "Template_ui" ):create(ret,"FactionOverviewCell.ccbi",0,nil,true)
    ret.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    return ret
end

function FactionOverviewCell:refreshCell(info, idx)
    self.ui.m_dayTxt:setString(info.dayInfo)
    local curTurn = self.m_ctrl.factionCurTurn
    local maxTurn = self.m_ctrl.factionMaxTurn
    local curFactionState = self.m_ctrl:getFactionState()
    -- local curTurn = 10
    -- local maxTurn = 10

    local tmpIdx = idx + 1
    if info.selectTurn > maxTurn then
        tmpIdx = tmpIdx + 5
    end 
    
    self.ui.m_turnTxt:setString(self.m_ctrl:getClashStepsName(tmpIdx))
    local sprName = SprTbl[tmpIdx]
    local picFrame = utils.getSafeSpriteFrame( sprName, "icon_xiuxi.png" )
    if picFrame then
        self.ui.m_spr:setSpriteFrame(picFrame)
    end
    local bgPicName = "icon_bg_01.png"
    if curTurn == info.selectTurn or info.selectTurn > maxTurn then
        if curFactionState == tmpIdx then
            bgPicName = "icon_bg_02.png"
            self.ui.m_process:setString(getLang("681896"))
            self.ui.m_process:setColor(cc.c3b(132,233,170))
        elseif curFactionState < tmpIdx then
            self.ui.m_process:setString(getLang("4249603"))
            self.ui.m_process:setColor(cc.c3b(255,205,102))
        else
            self.ui.m_process:setString(getLang("4249604"))
            self.ui.m_process:setColor(cc.c3b(222,0,0))
        end
    else
        local prcessTxt = curTurn > info.selectTurn and getLang("4249604") or getLang("4249603")
        local color = curTurn > info.selectTurn and cc.c3b(222,0,0) or cc.c3b(255,205,102)
        self.ui.m_process:setString(prcessTxt)
        self.ui.m_process:setColor(color)
    end

    local bgPicFrame = CCLoadSprite:call("getSF", bgPicName) 
    if bgPicFrame then
        self.ui.m_bg:setSpriteFrame(bgPicFrame)
    end
end

return FactionOverviewCell