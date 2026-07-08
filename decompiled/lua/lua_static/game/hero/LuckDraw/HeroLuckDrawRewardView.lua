-- 【英雄抽卡奖励：视图类】
-- 【Awen 2017-12-11】

local HeroManager = require("game.hero.HeroManager")

HeroLuckDrawRewardView = class("HeroLuckDrawRewardView", function()
    return PopupBaseView:create()
end)
HeroLuckDrawRewardView.__index = HeroLuckDrawRewardView

------------------------------------------ HeroLuckDrawRewardView Start --------------------------------------------
-- isAssist：是否领主辅助一键抽卡
function HeroLuckDrawRewardView.create( dict, isAssist )
	local view = HeroLuckDrawRewardView.new()
	Drequire("game.hero.LuckDraw.HeroLuckDrawRewardView_ui"):create(view, 0)
	if view:initView( dict, isAssist ) == false then
		return nil
	end
  	return view
end

function HeroLuckDrawRewardView:initView( dict, isAssist )
	Dprint("HeroLuckDrawRewardView:initView")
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
	local infoNormal = ToolController:call("getToolInfoForLua", HeroLuckDrawController.ITEMID_NORMAL)
	if infoNormal then
		self.normalOwnCount = infoNormal:call("getCNT")
	else
		self.normalOwnCount  = 0
	end
	local infoSenior = ToolController:call("getToolInfoForLua", HeroLuckDrawController.ITEMID_SENIOR)
	if infoSenior then
		self.seniorOwnCount = infoSenior:call("getCNT")
	else
		self.seniorOwnCount = 0		
	end

    self.ui.m_cost:setString(tostring(HeroLuckDrawController.v_curNum))
    if HeroLuckDrawController.v_curNum == 10 then
    	self.ui.m_freeTitle:setVisible(false)
    	self.ui.m_free:setVisible(false)
    end
	
    if HeroLuckDrawController.v_curType == HeroLuckDrawController.TYPE_SENIOR then
    	local frame = CCLoadSprite:call('getSF', 'hero_luckdraw_senior.png')
    	if frame then
    		self.ui.m_icon:setSpriteFrame(frame)
		end
		if HeroLuckDrawController.v_seniorFreeCurCount >= HeroLuckDrawController.v_seniorFreeTotalCount then
			self.ui.m_free:setVisible(false)
			self.ui.m_cost:setVisible(true)
			self.ui.m_icon:setVisible(true)
		end
	elseif HeroLuckDrawController.v_curType == HeroLuckDrawController.TYPE_NORMAL then
		-- get_target_general，关闭时有cd，开启时无cd
		if CCCommonUtilsForLua:isFunOpenByKey("get_target_general") then
			if HeroLuckDrawController.v_normalFreeCurCount >= HeroLuckDrawController.v_normalFreeTotalCount then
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
function HeroLuckDrawRewardView:setData( dict )
	-- dump(dictToLuaTable(dict), "HeroLuckDrawRewardView:setData dict")
	self.itemSize = 0			-- 奖品数量
	self.heroInfo = {}			-- 英雄信息

	if dict then
		local HeroLuckDrawRewardCell = Drequire("game.hero.LuckDraw.HeroLuckDrawRewardCell")
		-- dict:setObject(CCString:create('212038;5|212085;10|212085;10|212086;1|212085;10|212085;10|212085;2|212038;5|212085;10|212085;10'), 'items')
		-- dict:setObject(CCString:create('212038;5'), 'items')
		-- dict:setObject(CCString:create('53516'), 'generalStr')
		-- 解析物品
		local items = dict:objectForKey("items")
		if items then
			items = dict:objectForKey("items"):getCString()
			if items then
				local list = string.split(tostring(items), "|")
				if list then
					self.itemSize = #list
					for i=1,self.itemSize do
						Dprint("HeroLuckDrawRewardView:setData item="..list[i]..' i='..i)
						local item = string.split(list[i], ";")
						if #item >= 2 then
							Dprint("HeroLuckDrawRewardView:setData cell")
		  	 	    		local cell = HeroLuckDrawRewardCell.create(true, item[1], item[2])
		  	 	    		cell:setTag(i)
		  	 	    		cell:setScale(0.8)
		  	 	    		cell:setPosition(self:getCellPosition(i))
		  	 	    		self.ui.m_bg:addChild(cell)
						end
					end

				end	
			end
		end

		-- 解析碎片
		local fragments = dict:objectForKey('exitGeneralStr')
		if fragments then
			fragments = dict:objectForKey('exitGeneralStr'):getCString()
			if fragments then
				local list = string.split(tostring(fragments), ';')
				if list then
					for i=1, #list do
						local cell = HeroLuckDrawRewardCell.create(true, list[i], 1, true)
						local index = self.itemSize + i
						cell:setTag(index)
	  	 	    		cell:setScale(0.8)
	  	 	    		cell:setPosition(self:getCellPosition(index))
	  	 	    		self.ui.m_bg:addChild(cell)

	  	 	    		self.heroInfo[self.itemSize+i] = {id = list[i], isnew = false}
					end
					self.itemSize = self.itemSize + #list
				end
			end
		end

		-- 解析英雄
		local heros = dict:objectForKey('generalStr')
		if heros then
			heros = dict:objectForKey('generalStr'):getCString()
			if heros then
				local list = string.split(tostring(heros), ';')
				if list then
					for i=1,#list do
						local cell = HeroLuckDrawRewardCell.create(true, list[i], 1, true)
						local index = self.itemSize + i
						cell:setTag(index)
	  	 	    		cell:setScale(0.8)
	  	 	    		cell:setPosition(self:getCellPosition(index))
	  	 	    		self.ui.m_bg:addChild(cell)

	  	 	    		self.heroInfo[self.itemSize+i] = {id = list[i], isnew = true}
					end
					self.itemSize = self.itemSize + #list
				end
			end
		end

		-- dump(self.heroInfo, 'HeroLuckDrawRewardView:setData')
		-- 更新本地英雄
		local herosInfo = dict:objectForKey('generals')
		if herosInfo then
			local generalList = tolua.cast(herosInfo, "CCArray")
			if generalList ~= nil then
				local tbl = arrayToLuaTable(generalList)
				HeroManager.refreshInfo(tbl)
			end
		end

		-- 解析装备宝石
		local gems = dict:objectForKey('gems')
		if gems then
			gems = gems:getCString()
			if gems then
				local gemList = string.splitNSep(gems, ";")
				for i,v in ipairs(gemList or {}) do
					local cell = HeroLuckDrawRewardCell.create(true, v, 1, true)
					local index = self.itemSize + i
					cell:setTag(index)
					cell:setScale(0.8)
					cell:setPosition(self:getCellPosition(index))
					self.ui.m_bg:addChild(cell)
				end
				self.itemSize = self.itemSize + #gemList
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
		Dprint("HeroLuckDrawRewardView:setData dict is nil")
	end
end

-- 获取单元格位置
function HeroLuckDrawRewardView:getCellPosition( index )
	-- Dprint("HeroLuckDrawRewardView:getCellPosition index="..index)
	index = tonumber(index)
	if index < 4 then
		return cc.p(50 + (index - 1)*150, 400)
	elseif index < 7 then
		return cc.p(350 - (index - 4)*150, 260)
	elseif index < 10 then
		return cc.p(50 + (index - 7)*150, 120)
	else
		return cc.p(200, -20)
	end
end

-- 背景动画
function HeroLuckDrawRewardView:showAnimBg(  )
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
function HeroLuckDrawRewardView:showAnimCell(  )
	HeroLuckDrawController.v_isReqing = 0
	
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
function HeroLuckDrawRewardView:updateItem(  )
	if self.itemIndex <= self.itemSize then
		local cell = self.ui.m_bg:getChildByTag(self.itemIndex)
		if cell then
			cell:showAnim(self.itemSize)
		end
		if not self.v_isAssist then
			local info = self.heroInfo[self.itemIndex]
			if info then
				self:getScheduler():unscheduleScriptEntry(self.m_scheduleId)
				self.heroID = info.id
				self.heroIsNew = info.isnew
				self.m_scheduleIdOpenHero = self:getScheduler():scheduleScriptFunc(function(dt) self:openHeroView() end, 1.5, false)
			end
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

-- 打开英雄整图界面
function HeroLuckDrawRewardView:openHeroView(  )
	Dprint("HeroLuckDrawRewardView:openHeroView", self.heroID, self.heroIsNew)
	self:getScheduler():unscheduleScriptEntry(self.m_scheduleIdOpenHero)
	HeroLuckDrawController:openRewardHero(self.heroID, self.heroIsNew)
end

function HeroLuckDrawRewardView:onEnter()
	Dprint("HeroLuckDrawRewardView:onEnter")
	self = tolua.cast(self, "PopupBaseView")

	local function onRefresh( ref )
		Dprint("HeroLuckDrawRewardView:onEnter.refresh")
		self:updateItem()
	end
	local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_luckdraw_reward_refresh")
end

function HeroLuckDrawRewardView:onExit()
	if self.m_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.m_scheduleId)
	end
	if self.m_scheduleIdOpenHero then
		self:getScheduler():unscheduleScriptEntry(self.m_scheduleIdOpenHero)
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_luckdraw_reward_refresh")
end

function HeroLuckDrawRewardView:onTouchBegan(x, y)
	if self.v_isAssist then 
		return false
	end

	return true

end

function HeroLuckDrawRewardView:onTouchMoved(x, y)
end

function HeroLuckDrawRewardView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_baseNode, x, y)) then
		HeroLuckDrawController.v_isReqing = 0
		PopupViewController:call("removePopupView", self)
	end
end

function HeroLuckDrawRewardView:onClickBtnDraw(  )
	self:onClickBtnOK()
	
	local itemid = HeroLuckDrawController.ITEMID_NORMAL
	local curCount = HeroLuckDrawController.v_normalCurCount
	local totalCount = HeroLuckDrawController.v_normalTotalCount
	local remainCount = HeroLuckDrawController.v_normalRemainCount
	local ownCount = self.normalOwnCount

	if HeroLuckDrawController.v_curType == HeroLuckDrawController.TYPE_SENIOR then
		itemid = HeroLuckDrawController.ITEMID_SENIOR
		curCount = HeroLuckDrawController.v_seniorCurCount
		totalCount = HeroLuckDrawController.v_seniorTotalCount
		remainCount = HeroLuckDrawController.v_seniorRemainCount
		ownCount = self.seniorOwnCount
	end

	-- 次数小于0（不限次）
	if (totalCount < 0 or remainCount >= HeroLuckDrawController.v_curNum) then
		-- 如果拥有卡数量大于花费，直接抽卡
		if ownCount >= HeroLuckDrawController.v_curNum then
			HeroLuckDrawController:reqLuckDraw(itemid, HeroLuckDrawController.v_curNum)
		else
			-- 打开去掉cd，普通招募时有免费次数时直接抽
			if CCCommonUtilsForLua:isFunOpenByKey("get_target_general") then
				if HeroLuckDrawController.v_curType == HeroLuckDrawController.TYPE_NORMAL then
					if HeroLuckDrawController.v_normalFreeCurCount < HeroLuckDrawController.v_normalFreeTotalCount then
						HeroLuckDrawController:reqLuckDraw(itemid, HeroLuckDrawController.v_curNum)
						return
					end
				end
			end
			
			local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		    PopupViewController:call("addPopupView", ItemGetMethodView:create(itemid))
		end
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("169948"))		--剩余次数不足
	end	
end

function HeroLuckDrawRewardView:onClickBtnOK(  )
	HeroLuckDrawController.v_isReqing = 0
	PopupViewController:call("removePopupView", self)
end

-- 获取引导结点
function HeroLuckDrawRewardView:getGuideNode( key )
	Dprint("HeroLuckDrawRewardView:getGuideNode", key)
	if key == 'LUA_luckdrawRwd_ok' then
		return self.ui.m_okBtn
	end
end

return HeroLuckDrawRewardView