local TalentPointTip = class("TalentPointTip", Drequire("game.UIComponent.CommonTouchScaleNode"))

function TalentPointTip.create(nodeSize, contentSize)
	local view = TalentPointTip.new(nodeSize)
	if view:initView(nodeSize, contentSize) then
		return view
	end

	return false
end

function TalentPointTip:initView(nodeSize, contentSize)
	-- MyPrint("TalentPointTip:initView")
	self:setContentSize(nodeSize)
	self.m_contentSize = contentSize
	self:onEnterFrame()
	return true
end

function TalentPointTip:AniStart(num)
	-- dump("TalentPointTip:AniStart ~~~~~~`")
	self:setVisible(true)
	if self.m_spr == nil then
		local spr = CCLoadSprite:createSprite("unlock_tipPt.png")
		--spr:setScale(0.5)
		if getIsLowView() then
			self:setPosition(140, self.m_contentSize.height + 130)
			--spr:setScale(0.7)
		else
			self:setPosition(120, self.m_contentSize.height + 153)
		end
		self:addChild(spr)
		self.m_spr = spr

		if self.m_numLabel == nil then
			self.m_numLabel = cc.Label:create()
			self.m_numLabel:setSystemFontSize(15)
			self.m_numLabel:setColor(cc.c3b(255, 255, 255))
			self.m_spr:addChild(self.m_numLabel)
			self.m_numLabel:setPosition(self.m_spr:getContentSize().width / 2, self.m_spr:getContentSize().height / 2)
		end
	end

	if self.m_numLabel then
		self.m_numLabel:setString(tostring(num)) 
	end

	local mb1 = cc.MoveBy:create(0.2, cc.p(0, 5))
	local mb2 = cc.MoveBy:create(0.4, cc.p(0, -10))
	local mb3 = cc.MoveBy:create(0.2, cc.p(0, 5))
	local delay = cc.DelayTime:create(1)

	self:stopAllActions()
	self:runAction(cc.Sequence:create(mb1,mb2,mb3))
end

function TalentPointTip:AniEnd(  )
	-- dump("TalentPointTip:AniEnd ~~~~~~`")
	self:stopAllActions()
	self:setVisible(false)
end


function TalentPointTip:onEnter(  )
	self.m_entryId2 = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 5, false)
end

function TalentPointTip:onExit(  )
	-- self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	self:getScheduler():unscheduleScriptEntry(self.m_entryId2)
end

function TalentPointTip:onEnterFrame( dt )
	local mapSG = GlobalData:call("shared"):getProperty("generals") --map<string,GeneralInfo>
    local general = table.firstvalue(mapSG) --GeneralInfo
    local generalInfo = GlobalData:call("getSelfGeneralInfo")
    if nil == generalInfo then
		self:AniEnd()
    	return
    end
    local curMapIdx = generalInfo:getProperty("curMapIdx")
    if general ~= nil then
    	-- MyPrint("TalentPointTip:onEnterFrame2", (GeneralManager:call("getInstance"):call("getTotalFreeSkillPoint", general, curMapIdx)))
		local num = GeneralManager:call("getInstance"):call("getTotalFreeSkillPoint", general, curMapIdx)
		if num > 0 then
			self:AniStart(num)
		else
			self:AniEnd()
		end
	end
end

return TalentPointTip