--[[
Description: 分享界面拼接模版类型3
Author: HanXiaoQiang
Date: 2020-09-07 16:37:56
LastEditTime: 2020-09-11 17:34:06
LastEditors: HanXiaoQiang
--]]

local GameSceneShareType3Node = class("GameSceneShareType3Node",cc.Node)

function GameSceneShareType3Node:ctor(sceneKey)
    self.sceneKey = sceneKey
    utils.getExtendClass( "Template_ui" ):create(self,"GameSceneShareType3Node.ccbi",0,nil,true,{})
    self.ctl = require("game.gameShare.GameSceneShareController").getInstance()
    self:initNode()
end

function GameSceneShareType3Node:initNode()
    local props = self.ctl:getScenePropsByKey(self.sceneKey)
    self.ui.m_descLabel:setString(getLang(props.descDialog))
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local name = playerInfo:getProperty("name")
    local sid = playerInfo:getProperty("selfServerId")
    self.ui.m_nameLabel:setString(getLang("682644",sid,name))
    local bust = self.ctl:getPlayerMiddlePicNode()
    bust:setScale(0.4)
    self.ui.m_playerNode:addChild(bust)
end


return GameSceneShareType3Node