local FactionKingdomFallingStoneView = class("FactionKingdomFallingStoneView", function() return PopupBaseView:create() end)

function FactionKingdomFallingStoneView.create(data)
    local view = FactionKingdomFallingStoneView.new()
    Drequire("game.NewWorld.FactionKingdomFallingStoneView_ui"):create(view, 0)
    if view:initView(data) then
        return view
    end
end

function FactionKingdomFallingStoneView:initView(param)
    self.ui.m_btnOK:setVisible(true)
    LuaScriptGuideController:getInstance():addUI("Clash_Kingdom_FadeIn_Btn", self.ui.m_btnOK)
	self.m_ani =  self:createAnimation("sk_huoyanjunzhuguochangani.atlas", "huoyanjunzhuguochangani.json")
	self.ui.m_nodeAni:addChild(self.m_ani)
	local size = self.ui.m_nodeBg:getContentSize()
	-- self.m_ani:setPosition(cc.p(size.width/2, size.height/2))
	-- self.m_ani:setAnimation(0, "ani_123", false) 
	self.m_ani:addAnimation(0, "ani_3_loop", true)
	-- self.m_ani:registerSpineEventHandler(
    --         function(event) 
	-- 			if event.animation == "ani_123" then
	-- 				self.ui.m_btnOK:setVisible(true)
	-- 			end
    --         end, spEventType.SP_ANIMATION_COMPLETE)
	return true
end

-- function FactionKingdomFallingStoneView:onEnter()
--     LuaScriptGuideController:getInstance():addUI("Clash_Kingdom_FadeIn_Btn", self.ui.m_btnOK)
-- end

function FactionKingdomFallingStoneView:onClickBtnOK()
    if self.m_close then
        return
    end
    self.m_close = true
    local function callBack()
        self:closeSelf()
    end
    local func = cc.CallFunc:create(callBack)
    local sequence = cc.Sequence:create(cc.DelayTime:create(0.5), func)
    self.ui.m_btnOK:runAction(sequence)
end

function FactionKingdomFallingStoneView:createAnimation(fileName, jsonName)
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local atlas = rootPath .. fileName
    local json = rootPath .. "skinparticle/" .. jsonName
    
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then         
            return animationObj
        end
    end
    return nil
end

return FactionKingdomFallingStoneView