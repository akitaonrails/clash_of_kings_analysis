local LuckyDayPayCell = class("LuckyDayPayCell", function (  )
	return cc.Node:create()
end)

local pay_lucky_day_data = nil
local cellSize = cc.size(500, 60)
function LuckyDayPayCell.create()
	if CCCommonUtilsForLua:isFunOpenByKey("pay_lucky_day") == false then
		return false
	end
	CCLoadSprite:call("doResourceByCommonIndex", 513, true)
	local ret = LuckyDayPayCell.new()
	if ret:initView() == false then
		return false
	end
	registerNodeEventHandler(ret)

	return ret
end

function LuckyDayPayCell:initView()
	self:removeAllChildren()
	if pay_lucky_day_data == nil then
		pay_lucky_day_data = CCCommonUtilsForLua:getGroupByKey("pay_lucky_day")
	end
	-- <ItemSpec id="7502501" type="1" exchange_id="9000;9001" status_id="500031;500032" effect="180" dialog="9200184"/>
	local goldItemList = nil
	if LiBaoController.getInstance():checkHasGoldItemByShowType(57) then
		-- 礼包存在
		goldItemList = LiBaoController.getInstance():getCurLiBaoMapInLua(57)
		if #goldItemList == 0 then
			-- 礼包数据暂无，等待刷新
			self:setContentSize(cc.size(cellSize.width, cellSize.height*2))
			return true
		end

		local height = 0
		-- local baseNode = cc.Node:create()
		-- self:addChild(baseNode)
		self.menuItemBtn = {}
		self.goldItemList = goldItemList
		for i, goldItem in pairs(goldItemList) do
			-- 显示提示信息
			local label = cc.Label:create()
			local mStory = getLang(goldItem.m_slogan)

		    label:setString(mStory)
		    label:setSystemFontSize(18)
		    label:setColor(cc.c3b(147, 122, 92))
		    label:setDimensions(cellSize.width - 200, 0)
		    label:setAnchorPoint(cc.p(0, 0.5))
		    self:addChild(label)
		    local labelHeight = label:getContentSize().height
		    local offset = labelHeight
		    if offset < cellSize.height then
		    	offset = cellSize.height
		    end
		    label:setPosition(cc.p(0 - cellSize.width*0.5, height + offset *0.5))

		    -- 购买按钮
		    local menuItem = cc.ControlButton:create()
		    menuItem:setPreferredSize(cc.size(190, 54))
	        menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Btn_Buy_gold_new.png"), CCControlStateNormal);
	        menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Btn_Buy_gold_new.png"), CCControlStateHighlighted);
	        menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Btn_Buy_gold_new.png"), CCControlStateDisabled);
		    menuItem:setTitleTTFSizeForState(20, CCControlStateNormal)
		    menuItem:setTitleTTFSizeForState(20, CCControlStateHighlighted)
		    menuItem:setTitleTTFSizeForState(20, CCControlStateDisabled)
		    menuItem:setPosition(cc.p(cellSize.width*0.5 - 100, height + offset * 0.5))
		    self:addChild(menuItem)
		    self.menuItemBtn[i] = menuItem
		    menuItem:addHandleOfControlEvent(function(eventName,sender)
		    	for key, btn in pairs(self.menuItemBtn) do
		    		-- btn:setEnabled(false)
		    		PopupViewController:call("removeLastPopupView")
		    	end
	            LiBaoController.getInstance():callPayment(goldItem.id, 10)
	        end, CCControlEventTouchUpInside)
			local text = LuaController:call("getDollarString", goldItem.dollar, goldItem.product_id)
			CCCommonUtilsForLua:setButtonTitle(menuItem, text)

		    height = height + offset + 20
		end
		self:setContentSize(cc.size(cellSize.width, height))
	else
		-- 礼包不存在，检测buff是否存在，蛋疼的反推逻辑
		local curTime = getWorldTime()
		local pay_data = nil
		local effect_num = ""
		for i, data in pairs(pay_lucky_day_data) do
			if pay_data == nil and data.status_id ~= "" and data.effect_num ~= "" then
				local statusTbl = string.split(data.status_id, ";")
				for index, status in pairs(statusTbl) do
					if tonumber(status) then
						local endTime = GlobalData:call("getEndTimeByStatus", tonumber(status))
						if endTime > curTime then
							pay_data = data
							local tbl = string.split(data.effect_num, ";")
							effect_num = tbl[index] or ""
							break
						end
					end
				end
			end
		end
		-- 检测到buff存在
		if not pay_data then
			return false
		end

		-- 显示提示信息
		local label = cc.Label:create()
		local mStory = getLang(pay_data.dialog, effect_num)
	    label:setString(mStory)
	    label:setSystemFontSize(18)
	    label:setColor(cc.c3b(147, 122, 92))
	    label:setDimensions(cellSize.width, 0)
	    label:setAnchorPoint(cc.p(0.5, 1))
    	label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
	    self:addChild(label)
	    local labelSize = label:getContentSize()
	    self:setContentSize(labelSize)
	end
end

function LuckyDayPayCell:onEnter()
	registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
	registerScriptObserver(self, self.getItemFinished, GOLDEXCHANGE_GROUP_LIST_CHANGE)
end

function LuckyDayPayCell:onExit()
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
	unregisterScriptObserver(self, GOLDEXCHANGE_GROUP_LIST_CHANGE)
end

function LuckyDayPayCell:payFinished(ref)
	local id = ref and ref:getCString()
	if id then
		for i, goldItem in pairs(self.goldItemList) do
			if id == goldItem.id then
				self:initView()
			end
		end
	end
end

function LuckyDayPayCell:getItemFinished(ref)
	local showType = ref and ref:getCString()
	if tonumber(showType) == 57 then
		self:initView()
	end
end

return LuckyDayPayCell
