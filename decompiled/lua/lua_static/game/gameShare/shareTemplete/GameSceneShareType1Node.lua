--[[
Description: 分享界面拼接模版类型1
Author: HanXiaoQiang
Date: 2020-09-07 16:37:56
LastEditTime: 2020-09-09 16:26:16
LastEditors: HanXiaoQiang
--]]

local GameSceneShareType1Node = class("GameSceneShareType1Node",cc.Node)

function GameSceneShareType1Node:ctor(sceneKey)
    self.sceneKey = sceneKey
    utils.getExtendClass( "Template_ui" ):create(self,"GameSceneShareType1Node.ccbi",0,nil,true,{})
    self.ctl = require("game.gameShare.GameSceneShareController").getInstance()
    self:initNode()
end

function GameSceneShareType1Node:initNode()
    local props = self.ctl:getScenePropsByKey(self.sceneKey)
    self.ui.m_descLabel:setString(getLang(props.descDialog))
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local name = playerInfo:getProperty("name")
    local sid = playerInfo:getProperty("selfServerId")
    --682644={0}服，{1}
    self.ui.m_nameLabel:setString(getLang("682644",sid,name))
    local headIcon = self.ctl:getPlayerHeadPicNode()
    self.ui.m_playerNode:addChild(headIcon)
    --如果是放在界面上方调整背景图
    if props.combineMode == 2 or props.combineMode == 3 then
        self.ui.m_spriteBG1:setFlipY(false)
        self.ui.m_spriteBG1:setPositionY(-40)
        self.ui.m_spriteBG2:setFlipY(false)
        self.ui.m_spriteBG2:setPositionY(-40)
        local oldY = self.ui.m_rootNode:getPositionY()
        self.ui.m_rootNode:setPositionY(oldY+40)
    end
end


return GameSceneShareType1Node