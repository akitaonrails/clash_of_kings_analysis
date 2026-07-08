-- 巨龙预热龙动画
local DragonBattleS10WarmUpAni = class("DragonBattleS10WarmUpAni", PopupBaseView)

function DragonBattleS10WarmUpAni:create()
    local view = DragonBattleS10WarmUpAni.new()
    Drequire("game.dragonBattle.S10.warmUp.DragonBattleS10WarmUpAni_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function DragonBattleS10WarmUpAni:initView()
    self:setEnterAni()
    
    return true
end

function DragonBattleS10WarmUpAni:setEnterAni()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. "julongyure_2.json"
	local atlas = rootPath .. "sk_julongyure_2.atlas"
	if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
		local animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if animationObj then
			animationObj:setToSetupPose()
			animationObj:setAnimation(0, "animation", false)
			self.ui.m_nodeAni:addChild(animationObj)
			animationObj:setScaleY(1)
			animationObj:setPosition(ccp(0,0))
			animationObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)

		end
	end
	SoundController:call("playEffects", "dragonWarmUp")
end

function DragonBattleS10WarmUpAni:spineEventHandler(event)
    if event ~= nil and event.type == "complete" then
		local ani_name = event.animation
		if ani_name == "animation" then
			local dt1 = cc.DelayTime:create(0.5)
			local cb1= function ()
				PopupViewController:call("removePopupView", self)
			end
			self:runAction(cc.Sequence:create(dt1, cc.CallFunc:create(cb1)))
		end
	end
end


function DragonBattleS10WarmUpAni:onEnter()

end

function DragonBattleS10WarmUpAni:onExit()

end

function DragonBattleS10WarmUpAni:onCloseClick()
    PopupViewController:call("removePopupView", self)
end

return DragonBattleS10WarmUpAni