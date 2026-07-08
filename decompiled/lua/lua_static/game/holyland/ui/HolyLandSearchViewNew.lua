
local HolyLandSearchViewNew = class("HolyLandSearchViewNew", PopupBaseView)
local HolyLandSearchCell = class("HolyLandSearchCell", cc.Layer)

local arearLanguage = {"53107999","53108000","53108001","53108002","53108003"}

local HolyLandSearchBtnCell = class("HolyLandSearchBtnCell", function()
	return cc.Layer:create()
end)

local LEVEL_MAX_COUNT = 6 --等级数量 最多5个等级
function HolyLandSearchBtnCell:create(idx,fun)
	local node = HolyLandSearchBtnCell.new()
	if (node:initNode(idx,fun)) then
		return node
    end
    return nil
end

function HolyLandSearchBtnCell:initNode(idx,fun)

    local ret = true;
    -- local proxy = cc.CCBProxy:create()
    -- self.node = CCBReaderLoad("HolyLandSearchBtnCell.ccbi", proxy, self)
    -- self:addChild(self.node)
   -- self:setContentSize(CCSize(187.2, 60.8))    
    self.m_idx = idx
	self.m_fun = fun
  	local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

	local iconSpr = CCLoadSprite:call("createScale9Sprite","Common666_butten_lan2.png")
	CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, CCSize(187.2, 40), true)
	iconSpr:setAnchorPoint(cc.p(0,1))
	iconSpr:setScaleY(0.8)
	self:addChild(iconSpr)
    self.m_spr = iconSpr
  
	
	
	local itemNum = cc.Label:create()
	self:addChild(itemNum)
	itemNum:setSystemFontSize(18)

	itemNum:setString(getLang(arearLanguage[idx]))
	itemNum:setAnchorPoint(0, 0.5)
	itemNum:setPosition(cc.p(46,-30))
	self.m_name = itemNum
    return ret
end

function HolyLandSearchBtnCell:changeSprite(index)
	if self.m_idx == index then
		self.m_name:setColor(cc.c3b(251,235,187))
		self.m_spr:setSpriteFrame(CCLoadSprite:call("loadResource", "Common666_butten_cheng2.png"))
	else
		self.m_name:setColor(cc.c3b(190,192,195))
		self.m_spr:setSpriteFrame(CCLoadSprite:call("loadResource", "Common666_butten_lan2.png"))
	end
end


function HolyLandSearchBtnCell:onEnter()
    
end

function HolyLandSearchBtnCell:onExit()
    
end

function HolyLandSearchBtnCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    if isTouchInsideVis( self.m_spr, x, y) then
        return true
    end
    return false
end

function HolyLandSearchBtnCell:onTouchMoved(x, y)
end

function HolyLandSearchBtnCell:onTouchEnded(x, y)
    if isTouchInsideVis( self.m_spr, x, y)  then
        if self.m_fun then
			self.m_fun(self.m_idx)
		end
    end
end

------------------------------------HolyLandSearchLevelCell---------------------------

local HolyLandSearchLevelCell = class("HolyLandSearchLevelCell", function()
	return cc.Layer:create()
end)

function HolyLandSearchLevelCell:create(idx,fun)
	local node = HolyLandSearchLevelCell.new()
	if (node:initNode(idx,fun)) then
		return node
    end
    return nil
end

function HolyLandSearchLevelCell:initNode(idx,fun)

    local ret = true;
    -- local proxy = cc.CCBProxy:create()
    -- self.node = CCBReaderLoad("HolyLandSearchBtnCell.ccbi", proxy, self)
    -- self:addChild(self.node)
   -- self:setContentSize(CCSize(187.2, 60.8))    
    self.m_idx = idx
	self.m_fun = fun
  	local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

	local spr = CCLoadSprite:createSprite("Common666_tips.png")
	spr:setAnchorPoint(cc.p(0,0.5))
	spr:setScale(0.4)
	self:addChild(spr)
    self.m_spr = spr
  
	local spr_yes = CCLoadSprite:createSprite("Common666_green_yes.png")
	spr_yes:setAnchorPoint(cc.p(0,0.5))
	spr_yes:setScale(0.6)
	self:addChild(spr_yes)
	self.m_spryes = spr_yes
	
	self.m_itemNum = cc.Label:create()
	self:addChild(self.m_itemNum)
	self.m_itemNum:setSystemFontSize(16)

	--itemNum:setString("Lv"..""..":1")
	self.m_itemNum:setAnchorPoint(0, 0.5)
	self.m_itemNum:setPosition(cc.p(46,0))

    return ret
end

function HolyLandSearchLevelCell:setLevelCount(count,index)
	local s = "LV".. index..":"..count
	self.m_itemNum:setString(s)
end

function HolyLandSearchLevelCell:setSelect(show)
	self.m_spryes:setVisible(show)
end


function HolyLandSearchLevelCell:onEnter()
    
end

function HolyLandSearchLevelCell:onExit()
    
end

function HolyLandSearchLevelCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    if isTouchInsideVis( self.m_spr, x, y) then
        return true
    end
    return false
end

function HolyLandSearchLevelCell:onTouchMoved(x, y)
end

function HolyLandSearchLevelCell:onTouchEnded(x, y)
    if isTouchInsideVis( self.m_spr, x, y)  then
        if self.m_fun then
			--self.m_spryes:setVisible(not self.m_spryes:isVisible())
			self.m_fun(self.m_idx)
		end
    end
end

----------------------------HolyLandSearchCell--------------------------------


function HolyLandSearchCell:create(index, data,camNodeArr)
	local node = HolyLandSearchCell.new()
	Drequire("game.holyland.ui.HolyLandSearchLevelCell_ui"):create(node, 1)
	self.m_get = true
	
	node:refreshCell(index,data,camNodeArr)
	return node
end

function HolyLandSearchCell:refreshCell(index, data,camNodeArr)
	self.index = index
	self.m_data = data
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_dumpBtn, getLang("103658"))
	-- local cityStaticData = HolyLandController:getInstance():getCityStaticDataById(tonumber(data.node))
	-- if cityStaticData then
	-- 	local buildingConfig = HolyLandController:getInstance():getConfigModel():getBuildingConfigById(cityStaticData.b)
	-- 	if buildingConfig then
			self.ui.m_cityName:setString("Lv."..data.level.."  "..getLang(data.name))
			self.ui.m_powerLab:setString(data.power)
	-- 	end
	-- end

	local camp = ""
	if camNodeArr[data.node] then
		camp = tostring(camNodeArr[data.node].campId)
	end
	self.ui.m_campLab:setString(camp)

	local lordData = HolyLandController.getInstance():getLordData()

	if lordData.user.camp == camp then
		self.ui.m_pCamp:setSpriteFrame("shengyu_icon_guishu_lan.png")
	else
		self.ui.m_pCamp:setSpriteFrame("shengyu_icon_guishu_hong.png")
	end

end

function HolyLandSearchCell:onDumpClick()
    print("onDumpClick")
	HolyLandMapView:call("instance"):locateToCityWithWarSituation(self.m_data.node)
	CCSafeNotificationCenter:postNotification("closeSelf", nil)

end

function HolyLandSearchCell:onEnter()
	
end

function HolyLandSearchCell:onExit()
	 
end

function HolyLandSearchViewNew:create(data)
	local view = HolyLandSearchViewNew.new()
	Drequire("game.holyland.ui.HolyLandSearchViewNew_ui"):create(view, 1)
    view:initView(data)
	return view
end

function HolyLandSearchViewNew:initView(data)
	self.ui.m_titleLabel:setString(getLang("106227"))

	self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
	
	self.ui.m_searchTopNode:setScale(0)
	self.s_search_height = self.ui.m_searchTopNode:getContentSize().height
	self.s_show_search_will = false
	self.s_show_search_now = false
	self.m_fist = true
	self.m_list = {}
	self.m_tableData = {}
	self:createTableView()
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
	self.m_data = {}

	 CCCommonUtilsForLua:setButtonTitle(self.ui.m_pControlButton58, getLang("105260"))
	self.ui.m_pLabelTTF61:setString(getLang("80000240"))	-- 阵营
	self.ui.m_powerLab:setString(getLang("53107861"))		-- 势力值
	self.ui.m_cityNameLab:setString(getLang("53107867"))	-- 城市
	local cityConfigs = HolyLandController.getInstance():getConfigModel():getLandCityConfig()
    for k, v in pairs(cityConfigs) do
		local d = {
			connections = v.connections,
			areaType = v.areaType,
			name = v.name,
			type = v.type,
			id = v.id,
			node = v.node,
			coord = v.coord
		}
		local cityStaticData = HolyLandController:getInstance():getCityStaticDataById(tonumber(v.node))
		if cityStaticData then
			local buildingConfig = HolyLandController:getInstance():getConfigModel():getBuildingConfigById(cityStaticData.b)
			if buildingConfig then
				d.level = buildingConfig.level
				d.power = buildingConfig.power
			end
		end
		if table.isNilOrEmpty(self.m_data[tonumber(v.areaType)]) then
			self.m_data[tonumber(v.areaType)] = {}
		
			table.insert(self.m_data[tonumber(v.areaType)],d)
		else
			table.insert(self.m_data[tonumber(v.areaType)],d)
		end

	end
	
	self:SearchLevelView()

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_pControlButton45, getLang(arearLanguage[self.m_select]))
	local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.ui.m_areaListNode:getContentSize())
	scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setTouchEnabled(true)
	self.m_scrollView = scrollView
    self.ui.m_areaListNode:addChild(scrollView)

    self.btnArr = {}
	local function fun( idx )
		self:onCellCallBack(idx)
	end

	
	for k, v in pairs(self.m_data) do
		local btn = HolyLandSearchBtnCell:create(k,fun)
		btn:setAnchorPoint(cc.p(0,1))
		btn:setPositionY((#self.m_data - k + 1) * 62.4)
		btn:changeSprite(self.m_select)
		scrollView:addChild(btn)
		self.btnArr[k] = btn
	end
	
	scrollView:setContentSize(CCSize(self.ui.m_areaListNode:getContentSize().width,#self.m_data * 62.4))
   	scrollView:setContentOffset(cc.p(0,self.ui.m_areaListNode:getContentSize().height - #self.m_data * 62.4))
	
	self:searchData()

	HolyLandController:getInstance():getCmdManager():reqCampNodeWorldId()


	local editSize = self.ui.m_editNode:getContentSize()
	self.m_editBox = InputFieldMultiLine:call("create", editSize, "", 18)
	self.m_editBox:call("setAddH", 5)
	self.m_editBox:call("setMaxChars", 32) 
	self.m_editBox:call("setLineNumber", 1)
	self.m_editBox:call("setFontColor", cc.c4b(255,255,255,255))	
	self.m_editBox:call("setSwallowsTouches", true)
	self.m_editBox:call("setMoveFlag", true)
	self.m_editBox:call("setcalCharLen", true)
	self.m_editBox:call("setOnlySingleLine", true)
	self.m_editBox:call("setPlaceHolder", getLang("53108022"))
	--self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
	self.m_editBox:setPosition(ccp(0, 7))
	self.m_editBox:setAnchorPoint(ccp(0, 0))
	self.ui.m_editNode:addChild(tolua.cast(self.m_editBox, "cc.Node"))
	
    return true
end

function HolyLandSearchViewNew:onCellCallBack(idx)
	self.ui.m_areaNode:setVisible(false)
	self.m_select = idx
	for i = 1, # self.btnArr, 1 do
		 self.btnArr[i]:changeSprite(idx)
	end
	
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_pControlButton45, getLang(arearLanguage[idx]))
	self:searchData()
	self.m_tableView:reloadData()
	self:setUserDefault()
end

function HolyLandSearchViewNew:SearchLevelView()
	self.ui.m_searchLevelList:removeAllChildren()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.ui.m_searchLevelList:getContentSize())
	scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setTouchEnabled(true)
	self.ui.m_searchLevelList:addChild(scrollView)

	local selectLevelArr = {}
	local default = cc.UserDefault:getInstance():getStringForKey("holyland_search", "0") 
	if default == "0" then
		for i = 1,LEVEL_MAX_COUNT, 1 do
			selectLevelArr[i] = true
		end
		self.m_select = 1
	else
		local tbl = string.split(default,"|")
		self.m_select = tonumber(tbl[2])
		local lA = string.split(tbl[1],";")
		if #tbl ~= 2 or #lA ~= LEVEL_MAX_COUNT then
			for i = 1, LEVEL_MAX_COUNT, 1 do
				selectLevelArr[i] = i == 1 and true or false
			end
			self.m_select = 1
		else
			for k, v in pairs(lA) do
				selectLevelArr[k] = tonumber(v) == 1 and true or false
			end
		end
		
	end
		
	local levelCellArr = {}
	self.m_levelCellArr = {}
	local function fun( idx )
		local a = idx
		selectLevelArr[idx] = not selectLevelArr[idx]
		for i = 1, #selectLevelArr, 1 do
			levelCellArr[i]:setSelect(selectLevelArr[i])
		end
		
	end

	for i = 1, LEVEL_MAX_COUNT, 1 do
		local btn = HolyLandSearchLevelCell:create(i,fun)
		btn:setAnchorPoint(cc.p(0,1))
		btn:setPositionX(40)
		btn:setPositionY((LEVEL_MAX_COUNT - i + 1) * 62.4)
		btn:setSelect(selectLevelArr[i])
		scrollView:addChild(btn)
		levelCellArr[i] = btn
	end
	self.m_levelCellArr = levelCellArr
	self.m_selectLevel = selectLevelArr
	scrollView:setContentSize(CCSize(self.ui.m_searchLevelList:getContentSize().width,(LEVEL_MAX_COUNT + 1) * 62.4))
   	scrollView:setContentOffset(cc.p(0,self.ui.m_searchLevelList:getContentSize().height - (LEVEL_MAX_COUNT + 1) * 62.4))
end

function HolyLandSearchViewNew:searchData()
	self.m_tableData = {}
	local countArr = {}
	local data = self.m_data[self.m_select]
	for k, v in pairs(data) do
		if self.m_selectLevel[tonumber(v.level)] == true then
			table.insert(self.m_tableData,v)
		end
		if table.isNilOrEmpty(countArr[tonumber(v.level)]) then
			countArr[tonumber(v.level)] = {}
			table.insert(countArr[tonumber(v.level)],v)
		else
			table.insert(countArr[tonumber(v.level)],v)
		end
	end
	for i = 1, LEVEL_MAX_COUNT, 1 do
		if countArr[i] then
			self.m_levelCellArr[i]:setLevelCount(#countArr[i],i)
		else
			self.m_levelCellArr[i]:setLevelCount(0,i)
		end
	end
	self.m_tableDataC = self.m_tableData
	--self.m_tableView:reloadData()
end

function HolyLandSearchViewNew:refreshView(tag)

end

function HolyLandSearchViewNew:onControlButton45()
	self:onMenuClick()
end

function HolyLandSearchViewNew:onMenuClick()
	self.ui.m_areaNode:setVisible(not self.ui.m_areaNode:isVisible())
end

function HolyLandSearchViewNew:onSearchSureClick()
	self:setUserDefault()
	self:searchData()	
	self.m_tableView:reloadData()
	self.ui.m_searchNode:setVisible(not self.ui.m_searchNode:isVisible())
	self.ui.m_selectSpr:setVisible(false)
end

function HolyLandSearchViewNew:setUserDefault()
	local s = ""
	for key, v in pairs(self.m_selectLevel) do
		if key == #self.m_selectLevel then
			s = s..(v == true and 1 or 0)
		else
			s = s..(v == true and 1 or 0)..";"
		end
	end
	s = s.."|"..self.m_select
	cc.UserDefault:getInstance():setStringForKey("holyland_search", s)
end

function HolyLandSearchViewNew:onSearchClick()
	
	self.ui.m_selectSpr:setVisible(true)
	if self.ui.m_searchNode:isVisible() == false then
		self:SearchLevelView()
		self:searchData()
	end
	self.ui.m_searchNode:setVisible(not self.ui.m_searchNode:isVisible())
end


function HolyLandSearchViewNew:createTableView()
	self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab) return self:scrollViewDidScroll(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(self.m_tableView)
    
end

function HolyLandSearchViewNew:scrollViewDidScroll(view)
    local minOffset = self.m_tableView:minContainerOffset()
    local offset = self.m_tableView:getContentOffset();
    local sub = minOffset.y - offset.y;
    sub = sub > 0 and sub or 0
    local scale = sub / self.s_search_height;
   
    if sub > 0 and self.m_tableView:isDragging() then
    
        self.s_show_search_will = true;
        
        if  self.s_show_search_now == false then
            local scale = sub / self.s_search_height;
            scale = scale < 1 and scale or 1
            self.ui.m_searchTopNode:setScale(scale);
		end
    end
    
    if self.s_show_search_will and self.m_tableView:isDragging() == false and sub >= self.s_search_height then
    
        self:showSearchNode()
        self.s_show_search_will = false;
	end
end

function HolyLandSearchViewNew:showSearchNode()

    self.ui.m_searchTopNode:setScale(1.0)
    
    local listSize = self.ui.m_listNode:getContentSize();
    self.m_tableView:setViewSize(cc.size(listSize.width, listSize.height - self.s_search_height));
    self.m_tableView:updateInset();
    
    self.s_show_search_now = true;
end

function HolyLandSearchViewNew:selectCallBack(idx)
	
end

function HolyLandSearchViewNew:cellSizeForTable(table, idx)
    return 533, 95
end

function HolyLandSearchViewNew:tableCellAtIndex(table, idx)
	--local dataType, warSituationData = self:getWarSituationDataAtIndex(idx)
	local  data = self.m_tableData[idx+1]
	local cell = table:dequeueCell()
	if cell then
		cell:refreshCell(idx, data,self.m_camNodeArr)
	else
		cell = HolyLandSearchCell:create(idx, data,self.m_camNodeArr)
	end
	return cell
end

function HolyLandSearchViewNew:numberOfCellsInTableView(table)
	local count = #self.m_tableData
	return count
end

function HolyLandSearchViewNew:onCloseButtonClick()
	self:closeSelf()
end

function HolyLandSearchViewNew:onClickSearch()
	self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
	local str = self.m_editBox:call("getText")
	

	local data = self:fuzzy_search(self.m_tableDataC,str)
	self.m_tableData = data
	local aa = 1
	self.m_tableView:reloadData()
end

function HolyLandSearchViewNew:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function HolyLandSearchViewNew:onGuideSearchListShow()
    self.ui.m_guideList:setVisible(true)
end
function HolyLandSearchViewNew:onGuideSearchListHide()
    self.ui.m_guideList:setVisible(false)
end

function HolyLandSearchViewNew:onGuideSearchDirectionShow()
    self.ui.m_guideTop:setVisible(true)
end
function HolyLandSearchViewNew:onGuideSearchDirectionHide()
    self.ui.m_guideTop:setVisible(false)
end

function HolyLandSearchViewNew:onGuideSearchLevelShow()
    self.ui.m_guideSearchArea:setVisible(true)
end
function HolyLandSearchViewNew:onGuideSearchLevelHide()
    self.ui.m_guideSearchArea:setVisible(false)
end

function HolyLandSearchViewNew:onGuideSearchDirectionChoiceSecond()
    self:onCellCallBack(2)
end

function HolyLandSearchViewNew:onGuideSSearchLevelCancelFirst()
	self.m_selectLevel[1] = not self.m_selectLevel[1]
	for i = 1, #self.m_selectLevel, 1 do
		self.m_levelCellArr[i]:setSelect(self.m_selectLevel[i])
	end
end

function HolyLandSearchViewNew:onEnter()
	 LuaScriptGuideController:getInstance():addUI("SanBattle_Search_Type_Btn", self.ui.m_pControlButton46)
	 LuaScriptGuideController:getInstance():addUI("SanBattle_Search_Type_First", self.ui.m_guide1)
	 LuaScriptGuideController:getInstance():addUI("SanBattle_Search_Level_Btn", self.ui.m_pControlButton54)
	 LuaScriptGuideController:getInstance():addUI("SanBattle_Search_Level_First", self.ui.m_guide2)
	 LuaScriptGuideController:getInstance():addUI("SanBattle_Search_Level_Confirm", self.ui.m_pControlButton58)

	 

	registerScriptObserver(self, self.onGuideSearchListShow, "Msg_SanBattle_SearchList_Show")
	registerScriptObserver(self, self.onGuideSearchListHide, "Msg_SanBattle_SearchList_Hide")
    registerScriptObserver(self, self.onGuideSearchDirectionShow, "Msg_SanBattle_SearchDirection_Show")
	registerScriptObserver(self, self.onGuideSearchDirectionHide, "Msg_SanBattle_SearchDirection_Hide")
    registerScriptObserver(self, self.onGuideSearchLevelShow, "Msg_SanBattle_SearchLevel_Show")
	registerScriptObserver(self, self.onGuideSearchLevelHide, "Msg_SanBattle_SearchLevel_Hide")
	registerScriptObserver(self, self.onGuideSearchDirectionChoiceSecond, "Msg_SanBattle_SearchDirection_ChoiceSecond")
	registerScriptObserver(self, self.onGuideSSearchLevelCancelFirst, "Msg_SanBattle_SearchLevel_CancelFirst")

	registerScriptObserver(self, self.onGetData, "sanctuaryBuilding.getCampNodeWorldId")
	registerScriptObserver(self, self.closeSelf, "closeSelf")

	 LuaScriptGuideController:getInstance():push("54073560")
end

function HolyLandSearchViewNew:onExit()
	
	unregisterScriptObserver(self, "Msg_SanBattle_SearchList_Show")
    unregisterScriptObserver(self, "Msg_SanBattle_SearchList_Hide")

	unregisterScriptObserver(self, "Msg_SanBattle_SearchDirection_Show")
    unregisterScriptObserver(self, "Msg_SanBattle_SearchDirection_Hide")

	unregisterScriptObserver(self, "Msg_SanBattle_SearchLevel_Show")
    unregisterScriptObserver(self, "Msg_SanBattle_SearchLevel_Hide")

	unregisterScriptObserver(self, "sanctuaryBuilding.getCampNodeWorldId")
	unregisterScriptObserver(self, "closeSelf")
end

function HolyLandSearchViewNew:onGetData(params)
	local data = dictToLuaTable(params)
	if data.campNodeArr then
		self.m_camNodeArr = {}
		for key, v in pairs(data.campNodeArr) do
			self.m_camNodeArr[v.nodeId] = v
			
		end
		self.m_tableView:reloadData()
	end
end

function HolyLandSearchViewNew:onTouchBegan(x, y)
	if touchInside(self.ui.m_pControlButton46, x, y) or touchInside(self.ui.m_pControlButton45, x, y) or touchInside(self.ui.m_pControlButton54, x, y) then
		return false
	end
    self.touchType = nil
    if not touchInside(self.ui.m_pControlButton65, x, y) or not touchInside(self.ui.m_pControlButton67, x, y) then
        self.touchType = 1
        return true
    end
	
    return false
end

function HolyLandSearchViewNew:onTouchMoved(x, y)

end

function HolyLandSearchViewNew:onTouchEnded(x, y)
    if self.touchType == 1 and not touchInside(self.ui.m_pControlButton65, x, y) and not touchInside(self.ui.m_pControlButton67, x, y)  then
       self.ui.m_areaNode:setVisible(false)

       self.ui.m_searchNode:setVisible(false)
    end
end

function HolyLandSearchViewNew:onClickClear()
   -- m_searchName = "";
    self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
	self.m_editBox:call("setText","")
end

function HolyLandSearchViewNew:fuzzy_search(list, query)
    -- 处理空输入
    if not query or query == "" then
        return list -- 返回原始列表的副本
    end
    
    -- 统一转为小写，实现不区分大小写搜索
    local lower_query = string.lower(query)
    local results = {}
    
    -- 遍历所有项目
    for _, item in ipairs(list) do
        if item.name then
            local lower_name = string.lower(getLang(item.name))
            local score = 0
            local last_pos = 0
            local matched = true
            
            -- 逐个字符匹配
            for i = 1, #lower_query do
                local c = string.sub(lower_query, i, i)
                local pos = string.find(lower_name, c, last_pos + 1, true)
                
                if not pos then
                    matched = false
                    break
                end
                
                -- 计算分数：匹配位置越靠前、连续匹配得分越高
                score = score + (1 / pos) * (i == 1 and 2 or 1)
                if pos == last_pos + 1 then
                    score = score + 1 -- 连续匹配加分
                end
                
                last_pos = pos
            end
            
            -- 如果完全匹配，添加到结果列表
            if matched then
                table.insert(results, {
                    item = item,
                    score = score,
                    position = last_pos
                })
            end
        end
    end
    
    -- 按分数排序（得分高的在前），分数相同则按出现位置排序
    table.sort(results, function(a, b)
        if a.score ~= b.score then
            return a.score > b.score
        end
        return a.position < b.position
    end)
    
    -- 提取排序后的项目
    local sorted = {}
    for _, res in ipairs(results) do
        table.insert(sorted, res.item)
    end
    
    return sorted
end

return HolyLandSearchViewNew