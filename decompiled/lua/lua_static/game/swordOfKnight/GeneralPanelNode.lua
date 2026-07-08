--[[
Description: 骑士之剑领主面板上的入口
Author: HanXiaoQiang
Date: 2020-08-11 14:58:16
LastEditTime: 2020-08-13 15:36:37
LastEditors: HanXiaoQiang
--]]
local GeneralPanelNode = class("GeneralPanelNode",cc.Node)
function GeneralPanelNode:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"SOKGeneralPanelNode.ccbi",0,nil,true,{"onClickOpenBtn"})    
    self.controller = require("game.swordOfKnight.SwordOfKnightController").getInstance()
    self:initNode()
end

function GeneralPanelNode:initNode()
    self.ui.m_nameLbl:setString(getLang('52015001'))--52015001=骑士之剑
    self.ui.m_btnLbl:setString(getLang("350274"))--350274=提升
end

function GeneralPanelNode:onClickOpenBtn()
    self.controller:openMainView()
end

return GeneralPanelNode