--[[
Description: 分享界面拼接模版类型2
Author: HanXiaoQiang
Date: 2020-09-07 16:37:56
LastEditTime: 2020-09-09 16:27:02
LastEditors: HanXiaoQiang
--]]

local GameSceneShareType2Node = class("GameSceneShareType2Node",cc.Node)

function GameSceneShareType2Node:ctor(sceneKey)
    self.sceneKey = sceneKey
    utils.getExtendClass( "Template_ui" ):create(self,"GameSceneShareType2Node.ccbi",0,nil,true,{})
    self.ctl = require("game.gameShare.GameSceneShareController").getInstance()
    self:initNode()
end

function GameSceneShareType2Node:initNode()
    local props = self.ctl:getScenePropsByKey(self.sceneKey)
    self.ui.m_descLabel:setString(getLang(props.descDialog))
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local name = playerInfo:getProperty("name")
    local sid = playerInfo:getProperty("selfServerId")
    self.ui.m_nameLabel:setString(getLang("682644",sid,name))
    
    --如果是放在界面上方调整背景图
    if props.combineMode == 2 or props.combineMode == 3 then
        self.ui.m_spriteBG1:setScaleY(1)
        self.ui.m_spriteBG1:setPositionY(-30)
        self.ui.m_spriteBG2:setScaleY(1)
        self.ui.m_spriteBG2:setPositionY(-30)
        local oldY = self.ui.m_rootNode:getPositionY()
        self.ui.m_rootNode:setPositionY(oldY+30)
    end
end


return GameSceneShareType2Node