local MagicManager = require("game.magic.MagicManager")

MagicLuckDrawRewardView = class("MagicLuckDrawRewardView", function()
    return PopupBaseView:create()
end)
MagicLuckDrawRewardView.__index = MagicLuckDrawRewardView

------------------------------------------ MagicLuckDrawRewardView Start --------------------------------------------
-- isAssist：是否领主辅助一键抽卡
function MagicLuckDrawRewardView.create( dict,isAssist )
	local view = MagicLuckDrawRewardView.new()
	Drequire("game.magic.LuckDraw.MagicLuckDrawRewardView_ui"):create(view, 0)
	if view:initView( dict,isAssist ) == false then
		return nil
	end
  	return view
end

function MagicLuckDrawRewardView:initView( dict,isAssist )
	Dprint("MagicLuckDrawRewardView:initView",isAssist)
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	self.v_isAssist = isAssist
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    touchNode:call("setSwallowsTouches" , true)

    -- 获取当前拥有的卡数
	local infoNormal = ToolController:call("getToolInfoForLua", MagicLuckDrawController.ITEMID_NORMAL)
	if infoNormal then
		self.normalOwnCount = infoNormal:call("getCNT")
	else
		self.normalOwnCount  = 0
	end
	local infoSenior = ToolController:call("getToolInfoForLua", MagicLuckDrawController.ITEMID_SENIOR)
	if infoSenior then
		self.seniorOwnCount = infoSenior:call("getCNT")
	else
		self.seniorOwnCount = 0		
	end

    self.ui.m_drawTitle:setString(getLang('169943'))
    self.ui.m_cost:setString(tostring(MagicLuckDrawController.v_curNum))
    if MagicLuckDrawController.v_curNum == 10 then
    	self.ui.m_freeTitle:setVisible(false)
    	self.ui.m_free:setVisible(false)
    end
    if MagicLuckDrawController.v_curType == MagicLuckDrawController.TYPE_SENIOR then
    	local frame = CCLoadSprite:call('getSF', 'chouka_1.png')
    	if frame then
    		self.ui.m_icon:setSpriteFrame(frame)
		end
		self.ui.m_free:setVisible(false)
		if CCCommonUtilsForLua:isFunOpenByKey("no_magic_cd") then
			if MagicLuckDrawController.v_seniorFreeCurCount >= MagicLuckDrawController.v_seniorFreeTotalCount then
				self.ui.m_free:setVisible(false)
				self.ui.m_cost:setVisible(true)
				self.ui.m_icon:setVisible(true)
			else
				self.ui.m_free:setVisible(true)
				self.ui.m_cost:setVisible(false)
				self.ui.m_icon:setVisible(false)
			end
		end
	elseif MagicLuckDrawController.v_curType == MagicLuckDrawController.TYPE_NORMAL then
		if CCCommonUtilsForLua:isFunOpenByKey("no_magic_cd") then
			if MagicLuckDrawController.v_normalFreeCurCount >= MagicLuckDrawController.v_normalFreeTotalCount then
				self.ui.m_free:setVisible(false)
				self.ui.m_cost:setVisible(true)
				self.ui.m_icon:setVisible(true)
			else
				self.ui.m_free:setVisible(true)
				self.ui.m_cost:setVisible(false)
				self.ui.m_icon:setVisible(false)
			end
		end
    end

    self:setData(dict)

    -- 更新动态资源
    if CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face") then
    	CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    	self.ui.m_bgNode:removeAllChildren()
    	self.ui.m_dybg:setVisible(true)

  		self:showAnimBg(dict)
  	else
  		self:showAnimCell( )
    end

    -- 设置特效
    local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukalizi3')
    if particle1 then
    	self.ui.m_nodeParticle1:removeAllChildren()
    	self.ui.m_nodeParticle1:addChild(particle1)
    end
    local particle2 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukaxingxing1')
    if particle2 then
    	self.ui.m_nodeParticle2:removeAllChildren()
        self.ui.m_nodeParticle2:addChild(particle2)
    end
    local particle3 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukalizi2')
    if particle3 then
    	self.ui.m_nodeParticle3:removeAllChildren()
    	self.ui.m_nodeParticle3:addChild(particle3)
    end    
    local particle4 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukalizi1')
    if particle4 then
    	self.ui.m_nodeParticle4:removeAllChildren()
    	self.ui.m_nodeParticle4:addChild(particle4)
    end
    local particle5 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukayanwu2')
    if particle5 then
    	self.ui.m_nodeParticle5:removeAllChildren()
    	self.ui.m_nodeParticle5:addChild(particle5)
    end
    local particle6 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukayanwu1')
    if particle6 then
    	self.ui.m_nodeParticle6:removeAllChildren()
    	self.ui.m_nodeParticle6:addChild(particle6)
    end

	if self.v_isAssist then
		self.ui.m_nodeBtns:setVisible(false)
	end
    return true
end

-- 生成奖励项
function MagicLuckDrawRewardView:setData( dict )
	-- dump(dictToLuaTable(dict), "MagicLuckDrawRewardView:setData dict")
	self.itemSize = 0			-- 奖品数量

	if dict then
		local MagicLuckDrawRewardCell = Drequire("game.magic.LuckDraw.MagicLuckDrawRewardCell")
		-- 解析物品
		local items = dict:objectForKey("items")
		if items then
			items = dict:objectForKey("items"):getCString()
			if items then
				local list = string.split(tostring(items), "|")
				if list then
					self.itemSize = #list
					for i=1,self.itemSize do
						Dprint("MagicLuckDrawRewardView:setData item="..list[i]..' i='..i)
						local item = string.split(list[i], ";")
						if #item >= 2 then
							Dprint("MagicLuckDrawRewardView:setData cell")
		  	 	    		local cell = MagicLuckDrawRewardCell.create(true, item[1], item[2])
		  	 	    		cell:setTag(i)
		  	 	    		cell:setScale(0.8)
		  	 	    		cell:setPosition(self:getCellPosition(i))
		  	 	    		self.ui.m_bg:addChild(cell)
						end
					end

				end	
			end
		end

		-- 如果最终只抽到一个奖品，则将奖品居中显示
		if self.itemSize == 1 then
			local cell = self.ui.m_bg:getChildByTag(1)
			if cell then
				local sizeBg = self.ui.m_bg:getContentSize()
				local sizeCell = cell:getContentSize()
				cell:setScale(1)
				cell:setPosition((sizeBg.width -sizeCell.width)/ 2, (sizeBg.height - sizeCell.height)/ 2)
			end

			self.ui.m_labelGet:setString(getLang('169846'))	--169846=恭喜获得
		end

	else
		Dprint("MagicLuckDrawRewardView:setData dict is nil")
	end
end

-- 获取单元格位置
function MagicLuckDrawRewardView:getCellPosition( index )
	-- Dprint("MagicLuckDrawRewardView:getCellPosition index="..index)
	index = tonumber(index)
	if index < 4 then
		return cc.p(50 + (index - 1)*150, 400)
	elseif index < 7 then
		return cc.p(350 - (index - 4)*150, 260)
	elseif index < 10 then
		return cc.p(50 + (index - 7)*150, 120)
	elseif index == 10 then
		return cc.p(125, -20)
	elseif index == 11 then
		return cc.p(275, -20)
	end
end

-- 背景动画
function MagicLuckDrawRewardView:showAnimBg(  )
	local delay = 0
	if self.ui.m_sprBg then
		local scaleTo1 = cc.ScaleTo:create(0.2, 8)
		local scaleTo2 = cc.ScaleTo:create(0.1, 8, 7.5)
		local scaleTo3 = cc.ScaleTo:create(0.1, 8, 8)

		local function callback() self:showAnimCell() end
    	local call = cc.CallFunc:create(callback)
		local sequence = cc.Sequence:create(scaleTo1, scaleTo2, scaleTo3, call)
		self.ui.m_sprBg:runAction(sequence)
	else
		self:showAnimCell()
	end
end

-- 奖励项动画
function MagicLuckDrawRewardView:showAnimCell(  )
	MagicLuckDrawController.v_isReqing = 0
	
	if self.ui.m_lineLeft then
		self.ui.m_lineLeft:setVisible(true)
	end
	if self.ui.m_lineRight then
		self.ui.m_lineRight:setVisible(true)
	end

	self.itemIndex = 1
	local delt = 0.1
	if self.itemSize <= 1 then
		delt = 0
	end
	self.m_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateItem() end, delt, false)
end


-- 奖励物品逐个显示
function MagicLuckDrawRewardView:updateItem(  )
	if self.itemIndex <= self.itemSize then
		local cell = self.ui.m_bg:getChildByTag(self.itemIndex)
		if cell then
			cell:showAnim(self.itemSize)
		end
		self.itemIndex = self.itemIndex + 1
	else
		if self.v_isAssist then
			if self.itemIndex > self.itemSize + 8 then
				self:onClickBtnOK()
				CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
			end
			self.itemIndex = self.itemIndex + 1
		else
			self:getScheduler():unscheduleScriptEntry(self.m_scheduleId)
		end
	end
end

function MagicLuckDrawRewardView:onEnter()
	Dprint("MagicLuckDrawRewardView:onEnter")
	self = tolua.cast(self, "PopupBaseView")

	local function onRefresh( ref )
		Dprint("MagicLuckDrawRewardView:onEnter.refresh")
		self:updateItem()
	end
	local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_luckdraw_reward_refresh")
end

function MagicLuckDrawRewardView:onExit()
	if self.m_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.m_scheduleId)
	end
	if self.m_scheduleIdOpenHero then
		self:getScheduler():unscheduleScriptEntry(self.m_scheduleIdOpenHero)
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_luckdraw_reward_refresh")
end

function MagicLuckDrawRewardView:onTouchBegan(x, y)
	if self.v_isAssist then
		return false
	end
	return true
end

function MagicLuckDrawRewardView:onTouchMoved(x, y)
end

function MagicLuckDrawRewardView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_baseNode, x, y)) then
		MagicLuckDrawController.v_isReqing = 0
		PopupViewController:call("removePopupView", self)
	end
end

function MagicLuckDrawRewardView:onClickBtnDraw(  )
	self:onClickBtnOK()
	
	local itemid = MagicLuckDrawController.ITEMID_NORMAL
	local curCount = MagicLuckDrawController.v_normalCurCount
	local totalCount = MagicLuckDrawController.v_normalTotalCount
	local remainCount = MagicLuckDrawController.v_normalRemainCount
	local ownCount = self.normalOwnCount
	local freeCount = MagicLuckDrawController.v_normalFreeTotalCount - MagicLuckDrawController.v_normalFreeCurCount

	if MagicLuckDrawController.v_curType == MagicLuckDrawController.TYPE_SENIOR then
		itemid = MagicLuckDrawController.ITEMID_SENIOR
		curCount = MagicLuckDrawController.v_seniorCurCount
		totalCount = MagicLuckDrawController.v_seniorTotalCount
		remainCount = MagicLuckDrawController.v_seniorRemainCount
		ownCount = self.seniorOwnCount
		freeCount = MagicLuckDrawController.v_seniorFreeTotalCount - MagicLuckDrawController.v_seniorFreeCurCount
	end

	if (totalCount < 0 or remainCount >= MagicLuckDrawController.v_curNum) then
		-- 卡如果拥有卡数量大于花费，直接抽
		if ownCount >= MagicLuckDrawController.v_curNum then
			MagicLuckDrawController:reqLuckDraw(itemid, MagicLuckDrawController.v_curNum,MagicLuckDrawController.v_curPoolIndex)
		else
			if CCCommonUtilsForLua:isFunOpenByKey("no_magic_cd") and ownCount + freeCount >= MagicLuckDrawController.v_curNum then
				MagicLuckDrawController:reqLuckDraw(itemid, MagicLuckDrawController.v_curNum,MagicLuckDrawController.v_curPoolIndex)
			else
				local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
				PopupViewController:call("addPopupView", ItemGetMethodView:create(itemid))
			end
		end
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("169948"))		--剩余次数不足
	end	
end

function MagicLuckDrawRewardView:onClickBtnOK(  )
	CCSafeNotificationCenter:call("postNotification","guide_index_change", CCString:create("Magic_DrawReward_ok"))
	MagicLuckDrawController.v_isReqing = 0
	PopupViewController:call("removePopupView", self)
end

function MagicLuckDrawRewardView:getGuideNode(key)
    if key == "Magic_DrawReward_ok" then 
        return self.ui.m_okBtn
    end
end

return MagicLuckDrawRewardView