--[[
Description: 剑身部件升星、洗练、属性升级界面
Author: HanXiaoQiang
Date: 2020-08-13 16:24:31
LastEditTime: 2020-08-13 16:26:00
LastEditors: HanXiaoQiang
--]]

local SOKHPartUpgradeView = class("SOKHPartUpgradeView",PopupBaseView)
local CONST_DATA = Drequire("game.swordOfKnight.models.SwordOfKnightConstData")
local SwordPartNode = Drequire("game.swordOfKnight.main.SwordPartIconNode")

function SOKHPartUpgradeView:ctor(info)
    self.m_info = info
    utils.getExtendClass( "Template_ui" ):create(self,"SOKHPartUpgradeView.ccbi",0,nil,true,{"onClickClose","onClickTipsBtn","onClickPurify","onClickActivity"})
    self:initView()    
end

function SOKHPartUpgradeView:initView()
    self.ui.m_titleLabel:setString("biaoti")
    local process = 999
    local target = 10000
    self.ui.m_expTxt:setString(CC_CMDITOA(process).."/"..CC_CMDITOA(target))
    self.ui.m_expBar:setScaleX(process/target)
    local icon = SwordPartNode.new(1)
    self.ui.m_partIconNode:addChild(icon)
    self:addMetrailNode()
end

function SOKHPartUpgradeView:addMetrailNode()
    self.ui.m_metraiNode:removeAllChildren()
    local icon_left = SwordPartNode.new(2)
    icon_left:setPosition(ccp(-150,0))
    self.ui.m_metraiNode:addChild(icon_left)

    local icon_right = SwordPartNode.new(2)
    icon_right:setPosition(ccp(150,0))
    self.ui.m_metraiNode:addChild(icon_right)
end

function SOKHPartUpgradeView:onEnter()

end

function SOKHPartUpgradeView:onExit()

end

function SOKHPartUpgradeView:onClickClose()
    self:call("closeSelf")
end

function SOKHPartUpgradeView:onClickTipsBtn()
    --TODO
end

--净化
function SOKHPartUpgradeView:onClickPurify()

end

--激活
function SOKHPartUpgradeView:onClickActivity()

end

return SOKHPartUpgradeView

