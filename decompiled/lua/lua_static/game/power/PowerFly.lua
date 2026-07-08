local PowerFly = class("PowerFly",
    function()
        return cc.Layer:create()
    end
)

function PowerFly:create(power)
	local view = PowerFly.new()
   Drequire("game.power.PowerFly_ui"):create(view, 0)
	if view:initView(power) then
		return view
	end
	return nil
end

function PowerFly:initView(power)
    CCLoadSprite:call("loadDynamicResourceByName", "common_power_bg_face")
    self:showPowerAni(power)
    return true
end

function PowerFly:showPowerAni(power)
    local aniName = "common_power_up"
    if power >= 0 then
        self.ui.m_lbAddPower:setString("+"..CC_CMDITOA(power))
    else
        self.ui.m_lbAddPower:setString(CC_CMDITOA(power))
        aniName = "common_power_down"
    end
	
    self:addAni(self.ui.m_powerAni,aniName,false,true,function()
        self:removeFromParentAndCleanup(true)
    end)
end

function PowerFly:addAni(node,name,loop,isRemove,cbfun)
    if isRemove then
        node:removeAllChildren()
    end
    local aniObj = AvatarController:getInstance():createNodeByAvatarConfig(name, 0, 0, loop)
    if aniObj and aniObj.animationObj then
        node:addChild(aniObj)
        local function CallBack(event)
            node:removeChild(aniObj)
            if cbfun then cbfun() end
        end
        aniObj.animationObj:registerSpineEventHandler(CallBack,spEventType.SP_ANIMATION_COMPLETE)
    end
end

return PowerFly