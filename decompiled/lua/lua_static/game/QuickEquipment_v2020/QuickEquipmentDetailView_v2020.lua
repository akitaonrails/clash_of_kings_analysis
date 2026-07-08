--[[
    QuickEquipmentDetailView_v2020
    一键换装 - 领主&英雄界面
]]

local QuickEquipmentDetailView_v2020 = class("QuickEquipmentDetailView_v2020", function()
    return PopupBaseView:create()
end)

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")
local HeroManager = require("game.hero.HeroManager")
local NewHeroListManager = Drequire("game.hero.NewUI.NewHeroListManager")

local column = 4 -- HeadCell列数
QuickEquipmentDetailView_v2020.sourceData = nil

------------------------------------------ QuickEquipmentDetailView_v2020：主界面 Start --------------------------------------------
function QuickEquipmentDetailView_v2020:create(index)
    local view = QuickEquipmentDetailView_v2020.new()
    Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailView_v2020_ui"):create(view, 0)
    if view:initView(index) == false then
        return nil
    end
    return view
end

function QuickEquipmentDetailView_v2020:initView(index)
	CCLoadSprite:call("doResourceByCommonIndex", 3, true)
    if CCLoadSprite:call("loadDynamicResourceByName", "newHero") then
		CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
	end
	local isLoadHero2 = CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face")

	self.ui.m_descLabel2:setString(getLang("9401040"))

	-- <ItemSpec id="user_onekey_reload_switch" k1="5;10;15;15;15;15" k2="2000;3000;4000;5000;6000;8000"/>
	if QuickEquipmentController_v2020.getInstance().v_groupPrice and QuickEquipmentController_v2020.getInstance().v_groupData then
		if #QuickEquipmentController_v2020.getInstance().v_groupPrice ~= #QuickEquipmentController_v2020.getInstance().v_groupData then
			Dprint("data num error in user_onekey_reload_switch")
			return false
		end
		local tabTbl = {}
		for k,v in pairs(QuickEquipmentController_v2020.getInstance().v_groupData) do
			local tempTbl = {}
			tempTbl["title"] = v.title
			if not QuickEquipmentController_v2020.getInstance():getSettingList(tonumber(k)) then
				tempTbl["isOpen"] = false
			else
				tempTbl["isOpen"] = true
			end
			if tonumber(k) == index then
				tempTbl["clicked"] = true
			else
				tempTbl["clicked"] = false
			end
			table.insert(tabTbl, tempTbl)
		end
		self.ui:setTableViewDataSource("tbl_tab", tabTbl)
		self.ui.tbl_tab:setTouchEnabled(true) -- 扩展时取消限定
    end
    
    QuickEquipmentController_v2020.getInstance():initEquipDataV2()
	QuickEquipmentController_v2020.getInstance():setCurIndex(index)
    return true
end

function QuickEquipmentDetailView_v2020:getDataInfo()
    return QuickEquipmentController_v2020.getInstance():getSettingList(self.v_index)
end

function QuickEquipmentDetailView_v2020:onEnter()
    self:setTitleName(getLang("9401043"))
    UIComponent:call("showPopupView", 0)
    registerScriptObserver(self, self.refreshView, "hero_info_refresh")
    registerScriptObserver(self, self.refreshView, "Hero_Info_Refresh_MainList")
    registerScriptObserver(self, self.refreshView, "QuickEquipmentDetailTabCell_v2020_clicked")
    registerScriptObserver(self, self.refreshView, "QuickEquipSetDataCmd_v2020:handleReceive")
	if self.ui.m_tableView and self.ui.m_tableView:isVisible() then
		self.ui.m_tableView:setTouchEnabled(false)
		self.ui.m_tableView:setTouchEnabled(true)
	end
	self:refreshView()

end

function QuickEquipmentDetailView_v2020:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "Hero_Info_Refresh_MainList")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_refresh")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "QuickEquipmentDetailTabCell_v2020_clicked")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "QuickEquipSetDataCmd_v2020:handleReceive")
end

function QuickEquipmentDetailView_v2020:cellSizeForTable(tab, idx)
    if tab == self.ui.m_tableView then
	    if self.sourceData[idx+1].type == 0 then -- 正常英雄头像
	        return 640,200
	    elseif self.sourceData[idx+1].type == 1 then -- 横线
	        return 640,40
	    elseif self.sourceData[idx+1].type == 2 then -- 领主
	        return 640,300
	    end
    elseif tab == self.ui.tbl_tab then
    	return 106,60
    end
end

function QuickEquipmentDetailView_v2020:refreshView()
	-- 获取数据
    local dataList ,dataList2 = NewHeroListManager:getData(true, NewHeroListEntrance.HallOfHero, 0, self.ui.m_tableView:getContentSize().height, false)
    self.m_heroDataList = dataList
    self.m_heroDataMap = {}
    for index, value in ipairs(self.m_heroDataList) do
        self.m_heroDataMap[value] = index
    end

	self.sourceData = {}

	--插入横线信息
	local lineArray = {}
	lineArray.type = 1
	lineArray.title = getLang("108101")
	table.insert(self.sourceData, lineArray)

	--插入横领主信息
	local lineArray = {}
	lineArray.type = 2
	lineArray.clickArea = self.ui.m_tableView
	table.insert(self.sourceData, lineArray)

	--插入横线信息
	local lineArray = {}
	lineArray.type = 1
	lineArray.title = getLang("108633")
	table.insert(self.sourceData, lineArray)

	local heroList = HeroManager:getHeroInfo()
	for i=1,#dataList,column do
		local lineArray = {}
		lineArray.type = 0
		lineArray.entrance = NewHeroListEntrance.HallOfHero
		lineArray.tabIndex = 0
		lineArray.clickArea = self.ui.m_tableView
		lineArray.parent = self
		lineArray.heroBuff = false
		lineArray.data = {}
		for j=i,i+column-1 do
			if j <= #dataList then
				table.insert(lineArray.data, dataList[j])
			end
		end
		table.insert(self.sourceData, lineArray)
	end
	
	self.ui:setTableViewDataSource("m_tableView", self.sourceData)
end

return QuickEquipmentDetailView_v2020