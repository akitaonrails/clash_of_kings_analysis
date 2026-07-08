--@Description: 历史战绩cell
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-06-11 14:10:59
local TeamBattleHistoryCell = class("TeamBattleHistoryCell",function (  )
    return CCTableViewCell:new()
end)

function TeamBattleHistoryCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"TeamBattleHistoryCell.ccbi",0,nil,true,{})
    self:initCell()
end

function TeamBattleHistoryCell:initCell()
    self.ui.m_titleNode:setVisible(true)
    self.ui.m_playerNode:setVisible(false)
end

function TeamBattleHistoryCell:refreshCell(info,idx)
    self.type = info.type
    if self.type == 1 then
        self:showTitle(info)
    else
        self:showPlayer(info)
    end
end

function TeamBattleHistoryCell:showTitle(info)
    self.ui.m_titleNode:setVisible(true)
    self.ui.m_playerNode:setVisible(false)
    if not string.isNilOrEmpty(info.battleIcon) then
        local sf = utils.getSafeSpriteFrame(info.battleIcon..".png","blankFrame.png")
        self.ui.m_battleIcon:setSpriteFrame(sf)
    end
    self.ui.m_attackLbl:setString(info.att)
    self.ui.m_defenceLbl:setString(info.def)
    self.ui.m_positionLbl:setString(info.pos)
    self.ui.m_damageLbl:setString(info.dmg)
    self.ui.m_resultLbl:setString(info.result)
    self.ui.m_titleLbl:setString(info.round)
end

function TeamBattleHistoryCell:showPlayer(info)
    self.ui.m_titleNode:setVisible(false)
    self.ui.m_playerNode:setVisible(true)
    self.ui.m_playerBG1:setVisible(info.type == 2)
    self.ui.m_playerBG2:setVisible(info.type == 3)
    self.ui.m_headPicNode:removeAllChildren()
    local pInfo = info.data
    local picVer = tonumber(pInfo.picVer)
    local picfraId = pInfo.picfraId or ""
    local head = pInfo.pic
    if head == "" then
        head = "g044"
    end
    local headSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", pInfo.uid, head, picfraId, picVer, 55)
    self.ui.m_headPicNode:addChild(headSpr)
    self.ui.m_attackValue:setString(pInfo.att)
    self.ui.m_defenceValue:setString(pInfo.def)
    self.ui.m_positionValue:setString(pInfo.pos)
    self.ui.m_damageValue:setString(pInfo.dmg)
    self.ui.m_resultValue:setString(pInfo.isWin and getLang("115236") or getLang("115237"))
    self.ui.m_isMVP:setVisible(pInfo.isMVP)
    self.ui.m_damageValue:setColor(pInfo.isMVP and cc.c3b(245,20,20) or cc.c3b(236,220,170))
end

return TeamBattleHistoryCell
