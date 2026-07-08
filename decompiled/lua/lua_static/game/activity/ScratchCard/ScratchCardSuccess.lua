local ScratchCardSuccess = class("ScratchCardSuccess", function( )
	  return PopupBaseView:create()
end)
ScratchCardSuccess.__index = ScratchCardSuccess

function ScratchCardSuccess:create(data)
	local view = ScratchCardSuccess.new()
	Drequire("game.activity.ScratchCard.ScratchCardSuccess_ui"):create(view, 0)
	if view:initNode(data) then return view end
end

function ScratchCardSuccess:initNode(data)
	self.m_mgrIns = require("game.activity.ScratchCard.ScratchCardMgr").getInstance()
	self.data = data
	if table.isNilOrEmpty(data) or table.isNilOrEmpty(data.goodsObj) then return false end
	local goodObj = data.goodsObj
	-- dump(goodObj, " ScratchCardSuccess goodObj")
	self:playBigReward(goodObj)

	local resCount = ToolController:call("getToolInfoByIdForLua", tonumber(goodObj.itemId)):call("getCNT") or 0
	Dprint("goodObj.itemId:", goodObj.itemId, "resCount:", resCount)
    local picName = CCCommonUtilsForLua:getPropByIdGroup("goods", goodObj.itemId, "icon") .. ".png"
    local frame = CCLoadSprite:call("createSprite", picName)
    CCCommonUtilsForLua:call("setSpriteMaxSize", frame, 90, true)
    self.ui.m_reward:removeAllChildren()
    self.ui.m_reward:addChild(frame)
    self.ui.m_lbMultiple:setString("x".. goodObj.addNum)

	goodObj.rewardAdd = goodObj.addNum
	local data = {{type = "7",value = goodObj}}
	createTableFlyReward(data)
    return true
end

function ScratchCardSuccess:playBigReward(goodObj)
	local bigmultiple = self.m_mgrIns:getBigMultiple()
	if tonumber(goodObj.addNum) >= tonumber(bigmultiple) then
		local atlasfile = "sk_guaguale_bigwin.atlas"
    	local jsonfile = "guaguale_tx_bigwin.json"
    	local anim = utils.createSpineAnimation(atlasfile, jsonfile)
		local animtime = 0
		self.ui.m_getBtn:setEnabled(false)
		self.ui.m_reward:setVisible(false)
		self.ui.m_lbTitle:setVisible(false)
		self.ui.m_lbMultiple:setVisible(false)
    	if anim then
			self.ui.m_aniNode:removeAllChildren()
        	self.ui.m_aniNode:addChild(anim)
        	anim:setAnimation(0, "1_ani", false)
    	end
		if animtime == 0 then 
			animtime = anim:call("getAnimationDuration", "1_ani")
		end
		anim:runAction(utils.getDelayAction(animtime, function (  )
			--anim:removeFromParent()
			animtime = 0
			anim:setAnimation(0,"2_loop",true)
			animtime = anim:call("getAnimationDuration", "2_loop")
			anim:runAction(utils.getDelayAction(animtime, function (  )
				anim:removeFromParent()
				self.ui.m_getBtn:setEnabled(true)
				self.ui.m_reward:setVisible(true)
				self.ui.m_lbTitle:setVisible(true)
				self.ui.m_lbMultiple:setVisible(true)
			end))
		end))
	end
end

function ScratchCardSuccess:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeLayer, x, y) then
		return true
	end
	return false
end

function ScratchCardSuccess:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeLayer, x, y) then
		PopupViewController:call("removePopupView", self)
	end
end

function ScratchCardSuccess:onClickSure( ... )
	if self.data.okFunc then
		self.data.okFunc()
	end
	PopupViewController:call("removePopupView", self)
end

return ScratchCardSuccess
