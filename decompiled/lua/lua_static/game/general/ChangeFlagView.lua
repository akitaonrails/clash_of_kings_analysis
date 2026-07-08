--[[
    ChangeFlagView
    换国旗界面
]]

local ChangeFlagView = class("ChangeFlagView", PopupBaseView)
local ChangeFlagController = require("game.general.ChangeFlagController").getInstance()

local CellCountPerRow = 4

function ChangeFlagView:create()
    local view = ChangeFlagView.new()
    Drequire("game.general.ChangeFlagView_ui"):create(view)
    if view:initView() then
        return view
    end

    return nil
end

function ChangeFlagView:initView()
	self:initCountryList()

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_changeFlagBtn, getLang("572008")) -- 572008=变更
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_resetButton, getLang("572009")) -- 572009=重置旗帜
	self.ui.m_titleLabel:setString(getLang("572006")) -- 572006=选择旗帜
	self.ui.m_label1:setString(getLang("572007")) -- 572007=请选择您的地区

    local list_size  = self.ui.m_listNode:getContentSize()
    self.m_tableView = cc.TableView:create(CCSize(list_size.width,list_size.height))
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function (view, idx) return self:tableCellSizeForIndex(view, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function (view, idx) return self:tableCellAtIndex(view, idx)	     end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function (view)      return self:numberOfCellsInTableView(view)   end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listNode:addChild(self.m_tableView)
    self.m_tableView:setPosition(cc.p(0, 0))
    self.m_tableView:setAnchorPoint(cc.p(0, 0))
	self.m_tableView:reloadData()
	
	Drequire("game.general.GetFlagCommand").create():send()

	self:refreshSetting()
    return true
end

function ChangeFlagView:onEnter()
	registerScriptObserver(self, self.updateView, "ChangeFlagView:updateView")
	registerScriptObserver(self, self.updateFlag, "ChangeFlagView:updateFlag")
end

function ChangeFlagView:onExit()
	unregisterScriptObserver(self, "ChangeFlagView:updateView")
	unregisterScriptObserver(self, "ChangeFlagView:updateFlag")
end

function ChangeFlagView:updateView(dict)
	-- freeNum(int) 剩余免费次数 （如果没有免费次数就返回0）
	-- spendGold(int) 花费的金币 (免费次数用完后花费的金币)
	-- userBanner(String) //国家简称  (当前显示的国家)
	local freeNum = dict:valueForKey("freeNum"):intValue()
	-- local spendGold = dict:valueForKey("spendGold"):intValue()
	local userBanner = dict:valueForKey("userBanner"):getCString()

	-- if spendGold == 0 then
	-- 	self.ui.m_changeCost:setString(getLang("103672")) -- 103672=免费
	-- else
	-- 	self.ui.m_changeCost:setString(spendGold)
	-- end
	self:onSelectFlag(userBanner)
	self.ui.m_changeFlagBtn:setEnabled(true)
end

function ChangeFlagView:updateFlag(param)
	-- userBanner(String) //国家简称  (当前显示的国家)
	local userBanner = param:getCString()
	self:onSelectFlag(userBanner)
end

function ChangeFlagView:initCountryList(payed)
	self.m_countryGroup = {}
	self.m_countryMap = {}
	--[[
		<Group id="country_banner">
			<ItemSpec id="9000001" country="JP" group="4001001"/>
			<ItemSpec id="9000002" country="TW" group="4001001"/>
			<ItemSpec id="9000003" country="CN" group="4001001"/>
		</Group>
	]]

	-- local isSelfSpecial = CCCommonUtilsForLua:checkSelfInSpecialRegion()

	local data = CCCommonUtilsForLua:getGroupByKey("country_banner")
	local countryArr = {}
	local groupArr = {}
	for k, v in pairs(data) do
		if v.group and not CCCommonUtilsForLua:checkInSpecialRegion(v.country) then -- 玩家处于特殊地区时，不显示指定国旗
			v.id = tonumber(v.id)
			v.cellType = 1 -- 旗帜
			if not countryArr[v.group] then
				table.insert(groupArr, v.group)
				countryArr[v.group] = {}
			end
			table.insert(countryArr[v.group], v)
			self.m_countryMap[v.country] = v
		end
	end

	table.sort(groupArr, function (a, b)
		return tonumber(a) < tonumber(b)
	end)

	for _, group in ipairs(groupArr) do
		local tempArr = countryArr[group]
		if tempArr and #tempArr > 0 then
			table.insert(self.m_countryGroup, {
				groupName = tostring(group),
				cellType = 0, -- 标题
			})

			table.sort(tempArr, function (a, b)
				return a.id < b.id
			end)

			for i = 1, #tempArr, CellCountPerRow do
				local flagArr = {
					cellType = 1, -- 旗帜
					flagData = {}
				}
				for j = 0, CellCountPerRow-1 do
					local index = i + j
					if index <= #tempArr then
						table.insert(flagArr.flagData, tempArr[i+j])
					end
				end
				table.insert(self.m_countryGroup, flagArr)
			end
		end
	end

end

function ChangeFlagView:tableCellAtIndex(tab, idx)
    idx = idx + 1
    if idx > #self.m_countryGroup then
        return nil
    end

    local country = self.m_countryGroup[idx]

    local grid = tab:dequeueCell()
    if grid ~= nil then
        grid:setData(country, idx, self)
    else
        grid = Drequire("game.general.ChangeFlagCell"):create(country, idx, self)
    end

    return grid
end

function ChangeFlagView:numberOfCellsInTableView(tab)
    return #self.m_countryGroup
end

function ChangeFlagView:tableCellSizeForIndex(tab, idx)
	idx = idx + 1
    if idx > #self.m_countryGroup then
        return 0, 0
	end
	
	if self.m_countryGroup[idx].cellType == 0 then
		return 550, 40
	else
		return 550, 96
	end
end

function ChangeFlagView:onSelectFlag(sel_flag)
	self.m_sel_flag = sel_flag
	if self.m_countryMap[sel_flag] then
		self.ui.m_label2:setString(getLang(self.m_countryMap[sel_flag].country)) -- 国家
		-- self.ui.m_label3:setString(getLang(self.m_countryMap[sel_flag].group))   -- 地区
	end
	CCSafeNotificationCenter:postNotification("ChangeFlagCell:updateSelect", CCString:create(self.m_sel_flag))
end

function ChangeFlagView:onClickChangeFlag()
	local userBanner = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("userBanner")
	if userBanner == self.m_sel_flag then
		LuaController:flyHint("", "", getLang("6913601")) --6913601=您选择的国旗与之前一致，确定修改?
		return
	end

	local confirm = function ()
		Drequire("game.general.ChangeFlagCommand").create(self.m_sel_flag):send()
	end
	-- 572011=确定变更旗帜吗？
	YesNoDialog:call("showYesNoFun", getLang("572011"), cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
    -- PopupViewController:call("removePopupView", self)
end

function ChangeFlagView:onClickReset()
	local confirm = function ()
		Drequire("game.general.ResetFlagCommand").create():send()
	end
	-- 572010=确认重置旗帜吗？
	YesNoDialog:call("showYesNoFun", getLang("572010"), cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
    -- PopupViewController:call("removePopupView", self)
end

function ChangeFlagView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function ChangeFlagView:onClickSetting()
	ChangeFlagController:reqSwitchShowBanner()
	self:refreshSetting()
end

function ChangeFlagView:refreshSetting()
	if ChangeFlagController:isShowBanner() then
		CCCommonUtilsForLua:setSpriteGray(self.ui.m_sprSettingBg, false)
		CCCommonUtilsForLua:setSpriteGray(self.ui.m_sprSettingBtn1, false)
		self.ui.m_sprSettingBtn1:setPositionX(29)
		self.ui.m_sprSettingBtn:setPositionX(29)
	else
		CCCommonUtilsForLua:setSpriteGray(self.ui.m_sprSettingBg, true)
		CCCommonUtilsForLua:setSpriteGray(self.ui.m_sprSettingBtn1, true)
		self.ui.m_sprSettingBtn1:setPositionX(-29)
		self.ui.m_sprSettingBtn:setPositionX(-29)
	end
end

return ChangeFlagView