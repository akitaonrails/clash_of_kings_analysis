--[[ 
    领主死斗结果界面
    2020-3-16   Awen
 ]]
local FightDeathResultView = class("FightDeathResultView", function() return PopupBaseView:create() end)
--[[ 
    result: [1:胜利 2:失败]
 ]]
function FightDeathResultView.create(result)
    local view = FightDeathResultView.new()
    Drequire("game.fightDeath.FightDeathResultView_ui"):create(view, 0)
    if view:initView(result) then
        return view
    end
end

function FightDeathResultView:initView(result)
    -- Dprint("FightDeathResultView:initView", result)

    local FileUtils = cc.FileUtils:getInstance()
	local animName = (result == 1 and "victory" or "deffat")
    for i = 1, 2 do
        local plistPath = string.format("%sdresource/skinparticle/fightdeath_%s%d.plist", FileUtils:getWritablePath(), animName, i)
        if FileUtils:isFileExist(plistPath) then
            local particle = ParticleController:call("createParticleForLua", plistPath)
            if particle then
                self.ui.m_node:addChild(particle)
            end
        end
    end
    
    local json = string.format("%sdresource/skinparticle/fightdeath_result.json", FileUtils:getWritablePath())
    local atlas = string.format("%sdresource/sk_FightDeathResult_face.atlas", FileUtils:getWritablePath())
	if FileUtils:isFileExist(json) and FileUtils:isFileExist(atlas) then
        local spine = IFSkeletonAnimation:call("create", json, atlas)
        if spine then
			self.ui.m_node:addChild(spine)
			spine:setAnimation(0, animName, false)
			local function CallBack(event)
				Dprint("AncestralTrialResultView:initView anim complete ",event.animation)
                if event.animation == animName then
                    self:closeSelf()
				end
			end
            spine:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
            return true
		end
    end

    return false
end

return FightDeathResultView