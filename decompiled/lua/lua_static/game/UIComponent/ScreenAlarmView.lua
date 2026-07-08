local ScreenAlarmView = class("ScreenAlarmView", cc.Layer)

------------------------------------------ ScreenAlarmView Start --------------------------------------------
function ScreenAlarmView:create(tbl)
    -- dump(tbl, "ScreenAlarmView:create")
	local view = ScreenAlarmView.new()
	if view:initView(tbl) then
		return view
	end
end

function ScreenAlarmView:initView(tbl)
    CCLoadSprite:call("loadDynamicResourceByName", "goods_03")
    registerNodeEventHandler(self)

    self.m_info = tbl
    dump(self.m_info, "ScreenAlarmView:initView")
    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_GUIDE)
    layer:addChild(self)

    self.spr_frame = CCLoadSprite:call("createSprite", "red_frame.png")
    
    local winSize = cc.Director:getInstance():getIFWinSize()
    self.spr_frame:setPosition(winSize.width / 2, winSize.height / 2)
    self:setContentSize(winSize)
    self:addChild(self.spr_frame)

    local size = self.spr_frame:getContentSize()
    local sx = winSize.width / size.width
    local sy = winSize.height / size.height
    self.spr_frame:setScaleX(sx)
    self.spr_frame:setScaleY(sy)

    self:runAnimation(tbl)

    return true
end

function ScreenAlarmView:runAnimation( tbl )
    if tbl.fadeType then
        self.spr_frame:setSpriteFrame(CCLoadSprite:call("loadResource", tbl.fadeType .. "_frame.png"))
    end
    local fadeIn   = cc.FadeIn:create(tonumber(tbl.fadeTime))
    local fadeOut  = cc.FadeOut:create(tonumber(tbl.fadeTime))
    local sequence = cc.Sequence:create(fadeIn, fadeOut)

    local action
    if tbl.fadeType == "green" then
        local repeatSeq = cc.Repeat:create(sequence, 2)
        local function selDelete() self:removeFromParent() end
        local func = cc.CallFunc:create(selDelete)
        action = cc.Sequence:create(repeatSeq, func)
    else
        action = cc.RepeatForever:create(sequence)
    end

    self.spr_frame:setOpacity(0)
    self.spr_frame:runAction(action)
end

function ScreenAlarmView:commonCB(  )
    Dprint("ScreenAlarmView removeFromParent")
    self:removeFromParent()
end

function ScreenAlarmView:onEnter()
    dump("ScreenAlarmView:onEnter")
    registerScriptObserver(self, self.commonCB, "screenAlarm_hide")
end

function ScreenAlarmView:onExit()
    dump("ScreenAlarmView:onExit")
    unregisterScriptObserver(self, "screenAlarm_hide")
end

return ScreenAlarmView