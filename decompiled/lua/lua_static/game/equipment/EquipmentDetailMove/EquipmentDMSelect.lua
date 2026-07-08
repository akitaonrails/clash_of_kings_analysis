-- @Author: yanwei
-- @Date:   2020-07-21 16:09:06
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-07-23 15:50:06
-- 选择属性转移的装备
local EquipmentDMSelect = class('EquipmentDMSelect', PopupBaseView)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

local equipColorStr =
{
    "119043",
    "119044",
    "119045",
    "119046",
    "119047",
    "119048"
}
local equipSiteStr =
{
    "119014",
    "119015",
    "119016",
    "119017",
    "119018",
    "119019"
}
function EquipmentDMSelect:create(equipInfo, callback, filterFunc, filterColor)
	local view = EquipmentDMSelect.new()
	 Drequire("game.equipment.EquipmentDetailMove.EquipmentDMSelect_ui"):create(view, 1)
	 if view:initView(equipInfo, callback, filterFunc, filterColor) then
	 	return view
	 end
end

function EquipmentDMSelect:initView(equipInfo, callback, filterFunc, filterColor)
	self.callback = callback
	self.filterFunc = filterFunc
	self.equipInfo = equipInfo
	self.m_openTabs = {} --展开的选项
	self.m_filterTabs = {color = {}, site = {}}
	self.m_originData = {}
	self.m_tableData = {}
	self:initData()
	self:createTableView()
	-- self.equipInfo = self.m_tableData[1]
	self:initTop()
	self:initFilterNode()

	-- 指定颜色
    if filterColor then
        local color = filterColor + 1
        self:onButtonClick(color, true)
        for index = 1, 6 do
            self:onButtonClick(index, false)
        end
    else
        self:onAllButtonClick()
    end

	self:filterData()
	self.m_tableView:reloadData()
	return true
end

function EquipmentDMSelect:initData(  )
	self.m_tableData = {}

	-- 装备筛选条件
	local function func( info )
		if self.filterFunc and self.filterFunc(info) then
			table.insert(self.m_tableData, info)
		end
	end

	local handler = luaRegisterHandler(func)
	EquipmentController:call("dumpMyEquipsForLua", handler)

	for index, value in ipairs(self.m_tableData) do
		value.m_color = value:call('getColor')
		value.m_level = value:call('getLevel')
		value.m_site = value:call('getSite')
		value.m_equipId = value:call('getEquipId')
	end

	--排序
	table.sort(self.m_tableData, function ( a, b )
		-- 颜色
		if a.m_color ~= b.m_color then
			return a.m_color > b.m_color
		end

		-- level
		if a.m_level ~= b.m_level then
			return a.m_level > b.m_level
		end

		-- 位置
		if a.m_site ~= b.m_site then
			return a.m_site > b.m_site
		end

		return a.m_equipId > b.m_equipId
	end)
	self.m_originData = self.m_tableData
end

function EquipmentDMSelect:filterData(  )
	-- 筛选数据
	local color = self.m_filterTabs.color
	local site = self.m_filterTabs.site
	self.m_tableData = {}
	for i, info in ipairs(self.m_originData) do
		local c = info:call('getColor')
		local s = info:call('getSite')
		if color[c+1] and site[s+1] then
			table.insert(self.m_tableData, info)
		end
	end
end

function EquipmentDMSelect:initTop(  )
	local isDetail = self.equipInfo ~= nil
	self.ui.m_msgNode:setVisible(not isDetail)
	self.ui.m_equipNode:setVisible(isDetail)

	if isDetail then
		local minfo = self.equipInfo
		local euuid = minfo:call('getUuid')
		self.ui.m_picNode:removeAllChildren()
	    local dict = CCDictionary:create()
	    dict:setObject(self.ui.m_picNode, "node");
	    local dict2 = CCDictionary:create()
	    dict2:setObject(CCString:create(euuid), "eUuid")
	    dict2:setObject(CCString:create("100"), "size")
	    dict2:setObject(CCString:create("1"), "noStrengthLv");
	    dict:setObject(dict2, "data")
	    Drequire("game.equipment.EquipmentIcon"):create(dict)
		local nameStr = _lang(minfo:call('getName'))
	    if(minfo:call('getStrengthLevel')>0 and isFunOpenByKey("equipment_strengthen"))then
	        nameStr = nameStr..'+'..minfo:call('getStrengthLevel')
	    end
	    self.ui.m_nameLabel:setString(nameStr)
	    if (minfo:call('getSuitId') == 0 or not isFunOpenByKey("suit")) then
	    
	        self.ui.m_lvLabel:setString(_lang("102203").." "..minfo:call('getLevel'))
	        self.ui.m_suitBtn:setVisible(false)
	    else 
	        self.ui.m_lvLabel:setString(_lang("102203").. " "..minfo:call('getLevel'))
	        self.ui.m_suitBtn:setVisible(true)
	    end

	    --属性设置
        local isCanStrength = minfo:call('getCanStrength') and isFunOpenByKey("equipment_strengthen")
        local diags = minfo:getProperty('showDias')
		local height = 0
		
        local effectMap = {}
        for i, diag in ipairs(diags) do
            local strengthLevel = 0
            if(isCanStrength) then
                strengthLevel = minfo:call('getStrengthLevel') 
            end
            local tmpInfo = minfo:call('getBuffStr', i, strengthLevel);
            table.insert(effectMap, {name = getLang(diag), value = tmpInfo})
        end

        if CCCommonUtilsForLua:isFunOpenByKey("gem") then
            local eHole = {}
            local eGems = {}
            eHole = EquipmentGemController:getEquipHoles(minfo:call("getHoles"))
            eGems = EquipmentGemController:getEquipGems(minfo:call("getGems"))
        
            for i = 1, 3 do
                if eHole[i] and eGems[i] then
                    table.insert(effectMap, {name = getLang(eGems[i].effect_dialog), value = EquipmentGemController:getGemEffectValue(eGems[i], true)})
                end
            end
        end

        for i, effect in ipairs(effectMap) do
            local item = Drequire('game.equipment.EquipmentDetailMove.EquipmentDMProsItem'):create()
			item:setParams({width = 350, scale = 0.9})
			self.ui.m_nodePros:addChild(item)
            item:setVisible(true)
            height = height-item:getBoundingBox().height
            item:setPositionY(height)
            item:refresh(effect)
        end
	end
end

function EquipmentDMSelect:initFilterNode(  )
	-- 初始化筛选
	self.m_filterTabs = {color = {}, site = {}}
	self.ui.m_lTitleLabel:setString(_lang("221054"));
    self.ui.m_rTitleLabel:setString(_lang("221055"));
    self.ui.m_allLabel:setString(_lang("102145"));
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnFilter, _lang("101274"));

    for i = 1, #equipColorStr do
    	self.ui['m_lLabel'..i]:setString(getLang(equipColorStr[i]))
    	self.ui['m_lSelectSprite'..i]:setVisible(false)
    end
    for i = 1, #equipSiteStr do
    	self.ui['m_rLabel'..i]:setString(getLang(equipSiteStr[i]))
    	self.ui['m_rSelectSprite'..i]:setVisible(false)
    end
    self.ui.m_allSelectSprite:setVisible(false)
    self.ui.m_selectNode:setVisible(false)
end

function EquipmentDMSelect:createTableView(  )
	local tableView = cc.TableView:create(self.ui.m_infoList:getContentSize())
	tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	tableView:setDelegate()
	tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_infoList:addChild(tableView)
	self.m_tableView = tableView
end

function EquipmentDMSelect:cellSizeForTable(tab, idx)
	local uuid = self.m_tableData[idx+1]:call('getUuid')
	if self.m_openTabs[uuid] then
		return 620, 460
	else
		return 620, 230
	end
end

function EquipmentDMSelect:tableCellAtIndex(tab, idx)
	local cell = tab:dequeueCell()
	local tabIdx = idx+1
	if not cell then
		cell = Drequire('game.equipment.EquipmentDetailMove.EquipmentDMSelectCell'):create(self.callback)
	end
	cell:refreshCell(self.m_tableData[tabIdx], idx, self.m_openTabs)
	return cell
end

function EquipmentDMSelect:numberOfCellsInTableView(tab)
	return #self.m_tableData
end

function EquipmentDMSelect:onClickSuitBtn(  )
	EquipmentController:openSuitDetail(self.equipInfo:call('getSuitId'),self.equipInfo:call('getHeroId'))
end

function EquipmentDMSelect:onClickSelect(  )
	self.ui.m_selectNode:setVisible(not self.ui.m_selectNode:isVisible())
end

function EquipmentDMSelect:onLButtonClick( target )
	local tag = tonumber(target:getTag())
	self:onButtonClick(tag, true)
	-- local spr = self.ui['m_lSelectSprite'..tag]
	-- local color = self.m_filterTabs.color
	-- color[tag] = not color[tag]
	-- spr:setVisible(color[tag])
	-- if not color[tag] then
	-- 	color[tag] = nil
	-- end
end

function EquipmentDMSelect:onRButtonClick( target )
	local tag = tonumber(target:getTag())
	self:onButtonClick(tag, false)
	-- local spr = self.ui['m_rSelectSprite'..tag]
	-- local site = self.m_filterTabs.site
	-- site[tag] = not site[tag]
	-- spr:setVisible(site[tag])
	-- if not site[tag] then
	-- 	site[tag] = nil
	-- end
end

function EquipmentDMSelect:onButtonClick(tag, isLeft)
	local spr = isLeft and self.ui['m_lSelectSprite'..tag] or self.ui['m_rSelectSprite'..tag]
	local data = isLeft and self.m_filterTabs.color or self.m_filterTabs.site
	data[tag] = not data[tag]
	spr:setVisible(data[tag])
	if not data[tag] then
		data[tag] = nil
	end
end

function EquipmentDMSelect:onAllButtonClick(  )
	local visible = self.ui.m_allSelectSprite:isVisible()
	visible = not visible
	self.ui.m_allSelectSprite:setVisible(visible)

	local res = nil
	if visible then
		res = true
	end
	for i = 1, #equipColorStr do
    	self.ui['m_lSelectSprite'..i]:setVisible(visible)
    	self.m_filterTabs.color[i] = res
    end
    for i = 1, #equipSiteStr do
    	self.ui['m_rSelectSprite'..i]:setVisible(visible)
    	self.m_filterTabs.site[i] = res
    end
end

function EquipmentDMSelect:onClickFilter(  )
	--筛选
	self.ui.m_selectNode:setVisible(false)
	self:filterData()
	self.m_tableView:reloadData()
end

function EquipmentDMSelect:onSelectCell(  )
	local Utils = Drequire('game.formationTrain.utils.Utils')
	Utils.reloadData(self.m_tableView)
end

function EquipmentDMSelect:onEnter(  )
	gNotifierCenter:listen(Events.EquipmentDMSelectCell, self.onSelectCell, self)
end

function EquipmentDMSelect:onExit(  )
	gNotifierCenter:ignore(Events.EquipmentDMSelectCell, self.onSelectCell, self)
end

return EquipmentDMSelect