--[[
Description: 用于创建分享截图按钮，参数：纹理贴图,尺寸,位置,sceneKey
Author: HanXiaoQiang
Date: 2020-09-09 09:54:32
LastEditTime: 2020-09-09 11:19:29
LastEditors: HanXiaoQiang
--]]

local GameSceneShareBtn = class("GameSceneShareBtn", cc.Node)

--params:spriteName,buttonSize,position,sceneKey
function GameSceneShareBtn:ctor(params)
    -- dump(params,"hxq GameSceneShareBtn: params are: ")
    --加载图集
    CCLoadSprite:call("loadDynamicResourceByName", "Common_share_face")
    local GameSceneShareController = require("game.gameShare.GameSceneShareController").getInstance()
    self._sceneKey = params.sceneKey
    local clickBtn = cc.ControlButton:create(getLang("180189"), "Helvetica", 16)
    self:addChild(clickBtn)
    self:setPosition(params.position)
    clickBtn:setPreferredSize(params.buttonSize or cc.size(96, 33))
    local spriteName = params.spriteName
    local sf = CCLoadSprite:call("getSF",spriteName)
    if sf == nil then
        spriteName = "BTN_lvanniu.png"
    end

    local _BIKey = params.biKey
	clickBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", spriteName), CCControlStateNormal)
    clickBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", spriteName), CCControlStateHighlighted)

    clickBtn:addHandleOfControlEvent(function(eventName, sender)
        clickBtn:setEnabled(false)
        --防止频繁点击
        performWithDelay(self, function() clickBtn:setEnabled(true) end, 1)

        if _BIKey and  _BIKey ~= "" then 
            LogController:postEventLog(_BIKey,{uid = utils.getSelfUid()})
        end 
		GameSceneShareController:recordSceneWithKey(self._sceneKey)
	end, CCControlEventTouchUpInside) 
end

return GameSceneShareBtn