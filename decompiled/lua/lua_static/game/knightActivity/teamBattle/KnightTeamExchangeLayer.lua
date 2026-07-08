--@Description: 申请位置交换弹窗
--@Author: HanXiaoQiang
--@Date: 2020-07-30 14:10:27
--@LastEditTime: 2020-07-30 15:05:22
--@LastEditors: HanXiaoQiang

local KnightTeamExchangeLayer = class("KnightTeamExchangeLayer",cc.Layer)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")
local ChangeCell = Drequire("game.knightActivity.teamBattle.KnightTeamExchangeCell")
local offsetY = 100

function KnightTeamExchangeLayer:ctor(controller)    
    utils.getExtendClass( "Template_ui" ):create(self,"KnightTeamExchangeLayer.ccbi",0,nil,true,
    {"onClickClose"})
    self.controller = controller
    self.m_data = self.controller.m_reqExchangeRecordData
    self:initView()
end

function KnightTeamExchangeLayer:initView()
    self.ui.m_titleLabel:setString(getLang("682055"))
    self:setReqCellData()
end

function KnightTeamExchangeLayer:setReqCellData()
    self.ui.m_listNode:removeAllChildren()
    for index, info in pairs(self.m_data or {}) do
        local cell = ChangeCell.new(self.controller,self,info,index)
        self.ui.m_listNode:addChild(cell)
        cell:setTag(index)
        cell:setPositionY((1-index)*offsetY)
    end
end

function KnightTeamExchangeLayer:onEnter()
    -- registerScriptObserver(self,self.onClickClose,KnightActConstData.NOTIFI.battlePlayerUpdate)
end

function KnightTeamExchangeLayer:onExit()
    -- unregisterScriptObserver(self,KnightActConstData.NOTIFI.battlePlayerUpdate)
end

function KnightTeamExchangeLayer:removeCellByIndex(index)
    self.ui.m_listNode:removeChildByTag(index)
    if self.m_data[index] then
        table.remove(self.m_data,index)
    end
    local children = self.ui.m_listNode:getChildren()
    if children and #children > 0 then
        self:setReqCellData()
    else
        --清空下数据
        self.m_data = {}
        self:removeFromParent()
    end
end

function KnightTeamExchangeLayer:onClickClose( )
    -- self:removeFromParent()
end

return KnightTeamExchangeLayer