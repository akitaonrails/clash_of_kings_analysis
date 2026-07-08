----------------------------
-- Author: zhangtao
-- Date: 2019-12-06
-- 防沉迷相关提示界面
----------------------------

local AntiAddictionTipsView = class("AntiAddictionTipsView", function()
    return cc.Layer:create()
end
)
AntiAddictionTipsView.__index = AntiAddictionTipsView


------------------------------------------ AntiAddictionTipsView Start --------------------------------------------
function AntiAddictionTipsView.create(param)
    -- dump(param, "AntiAddictionTipsView:create param is:")
	local view = AntiAddictionTipsView.new()
    Drequire("game.AntiAddiction.AntiAddictionTipsView_ui"):create(view, 0)
	if view:initView(param) == false then
		return nil
	end
  	return view
end

function AntiAddictionTipsView:initView(param)
    -- dump(param, "AntiAddictionTipsView:initView param is:")
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE_FOREVIEW)
    layer:addChild(self)
    setLowViewScale(self)

    self.param = param
    if param.oneBtn then
        self.ui.m_rightBtn:setVisible(false)
        self.ui.m_leftBtn:setPositionX(self.ui.m_mainNode:getContentSize().width / 2)
    end

    if param.content then
        self.ui.m_content:setString(param.content)
    end
    return true
end

function AntiAddictionTipsView:onEnter()
    -- dump("AntiAddictionTipsView:onEnter")
end

function AntiAddictionTipsView:onExit()
    -- dump("AntiAddictionTipsView:onExit")
end

function AntiAddictionTipsView:onTouchBegan(x, y)
    return true
end

function AntiAddictionTipsView:onTouchMoved(x, y)
end

function AntiAddictionTipsView:onTouchEnded(x, y)
end

function AntiAddictionTipsView:closeSelf()
    self:removeFromParent()
end

function AntiAddictionTipsView:onClickLeftBtn()
    local callFunc = self.param._callBack
    self:closeSelf()
    if callFunc then
        callFunc(true)
    end
end

function AntiAddictionTipsView:onClickRightBtn()
    local callFunc = self.param._callBack
    self:closeSelf()
    if callFunc then
        callFunc(false)
    end
end


return AntiAddictionTipsView

