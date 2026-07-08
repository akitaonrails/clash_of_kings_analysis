local bagTabStr = {
   "169855", --169855=全部
    "104904", --104904=资源
    "104903", --104904=加速
    "104902", --104902=战争
    "103702", --103702=奖励
    "664018",
}
local bagTabIconStr = {
    "Common666_new_buttonAll1.png",
    "Common666_new_buttonRes1.png",
    "Common666_new_buttonSpeed1.png",
    "Common666_new_buttonWar1.png",
    "Common666_new_buttonSpecial1.png",
    "Common666_new_shoucang.png",
}



local classOpenVec = {}
local bag_n_color = cc.c3b(150,137,109)
local bag_l_color = cc.c3b(251,235,187)
local BagTab_NUM = 6

local StoreBagTabCell = class("StoreBagTabCell",function() return CCTableViewCell:new() end)
local StoreBagCell = class("StoreBagCell",function() return CCTableViewCell:new() end)
local FurnaceItemCell = class("FurnaceItemCell", cc.Layer)
 local PropRecycCtl = require("game.activity.PropRecycling.PropRecyclingController").getInstance()

local PropRecyclingBag = class("PropRecyclingBag", PopupBaseView)
function PropRecyclingBag:create(params)
	local view = PropRecyclingBag.new()
    Drequire("game.activity.PropRecycling.PropRecyclingBag_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function PropRecyclingBag:initView()
	self.m_page = 1
    self.m_data = {}
	self.m_bagTabCellMap = {}
	self.m_searchFunOn = false
	local callback = function(idx)
        self:refreashTabList(idx)
    end
	for i = 1, BagTab_NUM, 1 do
		local  cell = StoreBagTabCell:create(i, self.m_page,callback);
		local x = 25 + (i-1) * 100
		cell:setPosition(x, 0);
		self.ui.m_tabList:addChild(cell);
		self.m_bagTabCellMap[i] = cell;
	end
	
	-- touch 事件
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
    
	self.ui.m_pLabelTTF16:setString(getLang("52802806"))
	self:initTableView()
	self:updateSelectView()

	self.m_select = 0
	self.m_selectColIdx = -1
	local callback = function(idx, select)
		if self.m_select > 0 then
			--runTimeDelayFunc(self, function ()
				local cell = self.m_tableView:cellAtIndex(self.m_select-1)
				if cell then
					cell:hideDetail()
				end
			--end, 0.5)
		end
		self.m_select = idx
		local miny = self.m_tableView:minContainerOffset().y
		local pos = self.m_tableView:getContentOffset()
		self.m_tableView:reloadData()

		local mincurry = self.m_tableView:minContainerOffset().y
		pos.y = pos.y - miny + mincurry
		self.m_tableView:setContentOffset(pos)
		
		local cell = self.m_tableView:cellAtIndex(idx-1)
		if cell then
			self.m_selectColIdx = select
			cell:showDetail(select)
		end
	end
	self.m_callback = callback

	CCCommonUtilsForLua:call("setButtonTitle", self.m_pControlOK, getLang("190015"))
	PropRecycCtl:initItems()
	self:refreshView()
    
	 self.ui.m_pLabelDes:setString(getLang("52802886"))
	 self:initSearchNode()
	return true
end




function PropRecyclingBag:onClickSearch()
	self.s_search_clicked = true
	if self.m_editBox:getText() == "" or self.m_searchName == self.m_editBox:getText() then
		return
	end
	self.m_searchName = self.m_editBox:getText()

end

function PropRecyclingBag:initSearchNode()
	
		self.ui.m_searchNode:setScale(0);
		s_search_height = self.ui.m_searchNode:getContentSize().height;
		self.s_show_search_will = false
		self.s_show_search_now = false
		self.m_searchName = ""
		self.m_tableView:registerScriptHandler(function(tab) return self:scrollViewDidScroll(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
		--self.ui.m_searchNode:setPositionY(self.ui.m_listNode:getContentSize().height - self.ui.m_searchNode:getContentSize().height/2)
end 

function PropRecyclingBag:hideSearchNode()
	local scale = cc.ScaleTo:create(0.05, 0.0)
    self.ui.m_searchNode:stopAllActions()
    self.ui.m_searchNode:runAction(scale)
       
    local listSize = self.ui.m_listNode:getContentSize()
    self.m_tableView:setViewSize(listSize)
    self.m_tableView:updateInset()
    self.m_tableView:getContainer():setPosition(self.m_tableView:minContainerOffset())
    
    self.s_show_search_now = false
	if self.m_editBox ~= nil then
		-- self.m_editBox:unregisterScriptEditBoxHandler()
		self.m_editBox:removeFromParent()
		self.m_editBox = nil
	end
end

function PropRecyclingBag:scrollViewDidScroll(view)

    local minOffset = view:minContainerOffset()
    local offset = view:getContentOffset()
    local sub = minOffset.y - offset.y
    sub = (sub > 0 and {sub} or {0})[1]
    local scale = sub / s_search_height
   
    if sub > 0 and view:isDragging() then
        self.s_show_search_will = true
        
        if not self.s_show_search_now then
            local scale = sub / s_search_height
            scale = scale < 1 and scale or 1
            self.ui.m_searchNode:setScale(scale)
		end
    end
    
    if self.s_show_search_will and not view:isDragging() and sub >= s_search_height then
        self:showSearchNode()
        self.s_show_search_will = false
    elseif self.s_show_search_will and not view:isDragging() and sub < s_search_height then
        self.s_show_search_now = false
        self.ui.m_searchNode:setScale(scale)
    end
end


function PropRecyclingBag:showSearchNode()
	self.ui.m_searchNode:setScale(1)
    
    local listSize = self.ui.m_listNode:getContentSize()
    self.m_tableView:setViewSize(cc.size(listSize.width, listSize.height - s_search_height))
    self.m_tableView:updateInset()
    
    self.s_show_search_now = true
	if self.m_editBox == nil then
		self:createEditBox()
	end
end


function PropRecyclingBag:onClickSearch()

	if self.m_editBox:getText() == "" or self.m_searchName == self.m_editBox:getText() then
		return
	end
	self.m_searchName = self.m_editBox:getText()
	self.touchIndex = nil
	self.m_select = 0
	self.m_selectColIdx = -1
    self:setSearchList()
	self.curContentOffset = nil 
    self.m_tableView:reloadData()

	--SearchStoreclick = false
end


function PropRecyclingBag:setSearchList()
	local data =  PropRecycCtl:getItemsByPage(self.m_page)
	local list = {}
	local name = ""
	for i=1, #data do
		local temp = data[i]
		a = type(temp)
		if type(temp) == "number" then
			name = getLang(CCCommonUtilsForLua:getPropById(tostring(temp), "name"))
		else
			name = getLang(CCCommonUtilsForLua:getPropById(tostring(temp.itemId), "name"))
		end
		if string.match(name, self.m_searchName) then
			table.insert(list, temp)
		end	
		-- if string.match(name, self.m_searchName) then
		-- 	table.insert(list, temp)
		-- end
	end

	self.m_data =  self:searchData(list)
end

function PropRecyclingBag:onClickClear()
	local reset = true
	if self.m_searchName == "" then
		reset = false
	end

	if SearchStoreclick == true then
		SearchStoreclick = false
	end
	
	self.m_searchName = ""
	self.m_editBox:setText("")
	self:onSearch()
	--self.m_searchList = nil
	if reset then
	   	self.m_select = 0
		self.m_selectColIdx = -1
		self.curContentOffset = nil 
		self.m_tableView:reloadData()
	end
end
function PropRecyclingBag:createEditBox()
	if self.m_editBox then
        return
    end
	
	local editSize = self.ui.m_editNode:getContentSize()
	editSize = cc.size(editSize.width, editSize.height*2/3)
	local img = CCLoadSprite:call("createScale9Sprite", "BG_tongyongtouming.png")  
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBox = cc.EditBox:create(editSize, img)  --输入框尺寸，背景图片
	self.m_editBox:setAnchorPoint(cc.p(0,0))
	self.m_editBox:setPositionY(editSize.height/5)
	-- self.m_editBox:setPlaceholderFontSize(10)
	self.m_editBox:setFontColor(cc.c3b(255,255,255))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY) 
	self.m_editBox:setPlaceHolder( getLang("690071") )
	self.ui.m_editNode:addChild(self.m_editBox)
end

function PropRecyclingBag:updateSelectView()

	local dNum = PropRecycCtl:getsmeltNumMax() - #PropRecycCtl.m_selectItems
    
	self.m_waitingItems = {}

	for index = 1, #PropRecycCtl.m_selectItems  do
        self.m_waitingItems[#self.m_waitingItems + 1] = PropRecycCtl.m_selectItems[index]
    end 

	for index = 1,dNum do 
        local data = {}
        data.isNone = true
        table.insert(self.m_waitingItems,data)
    end 

	self:initSelectTableView()
	self:changeConst()
end 
function PropRecyclingBag:onTouchBegan(x, y)
  
end

function PropRecyclingBag:onTouchEnded(x, y)
    
end



function PropRecyclingBag:changeConst()
	self.m_counst =  0
	for index = 1, #PropRecycCtl.m_selectItems or {} do
		local params = PropRecycCtl.m_selectItems[index]	
		self.m_counst = self.m_counst + params.num
	end 
	local  toTime = PropRecycCtl:getAllConstTime(self.m_counst)
	local time =  format_time(toTime) 
	self.ui.m_pLabelConst:setString(getLang("52802821", time ))
	self.ui.m_pLabelConst:setVisible(toTime > 0)
     
	 self:closeSchedule()
	 if not self.v_scheduleId and  toTime > 0 then
        self.m_leftTime = toTime
		self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
		self:updateTime()
   end
end 


function PropRecyclingBag:updateTime(dt)

    dt = dt or 0
    if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
        self.m_leftTime = math.max(0,self.m_leftTime)
        self.ui.m_pLabelConst:setString( getLang("52802821", format_time(self.m_leftTime)) )
    else 
         self.ui.m_pLabelConst:setVisible( false )
         PropRecycCtl:requestData()  
	end

end 
function PropRecyclingBag:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end


function PropRecyclingBag:changeSelectList()
	self.m_selectTableView:reloadData()
    self:updateSelectView()
end 

function PropRecyclingBag:closeView()
	PopupViewController:call("goBackPopupView", self)
end 

function PropRecyclingBag:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
	self:setTitleName(getLang("52902684"))
	--UIComponent:call("showPopupView", 1)

   -- registerScriptObserver(self, self.refreshView, "MSG_GET_BAG_DATA")
	--gNotifierCenter:listen("USE_TOOL_CALLBACK", self.useToolRefresh, self)
	gNotifierCenter:listen("chose_common_hide", self.useToolRefresh, self)
	gNotifierCenter:listen("updateFurnaceData", self.useToolRefresh, self)
	gNotifierCenter:listen("change_item_num", self.changeToolRefresh, self)
	gNotifierCenter:listen("refesh_select_list", self.changeSelectList, self)
	--gNotifierCenter:listen("goodsFurnace.smelt", self.closeView, self)
	
end

function PropRecyclingBag:onExit()
    gNotifierCenter:ignoreScope(self)
	--gNotifierCenter:ignore("USE_TOOL_CALLBACK", self.useToolRefresh, self)
	gNotifierCenter:ignore("chose_common_hide", self.useToolRefresh, self)
	gNotifierCenter:ignore("updateFurnaceData", self.useToolRefresh, self)
	gNotifierCenter:ignore("change_item_num", self.changeToolRefresh, self)
	gNotifierCenter:ignore("refesh_select_list", self.changeSelectList, self)
	self:closeSchedule()
	--gNotifierCenter:listen("goodsFurnace.smelt", self.closeView, self)
end

function PropRecyclingBag:onOpenEquip(data)
	if self.m_page ~= 1 then
		return 
	end
	local view =  Drequire("game.OutlandLegend.bag.OLegendItemUesEquipPopup"):create(data)
	PopupViewController:addPopupView(view)
end

function PropRecyclingBag:useToolRefresh(ref)
	--LuaController:flyHint("","",getLang("9201316"))
	self:refreshView()
end

function PropRecyclingBag:changeToolRefresh(data)
	if data.type == -1 then
		PropRecycCtl:deleteItemData(self.m_page,data.itemId)
	else 
		PropRecycCtl:addItemData(self.m_page,data.itemId)
	end 
	
	self:refreshView()
end 

function PropRecyclingBag:onButtonOk(pSender, event)

	local callback = function(idx)
		--发送协议后 这里要关闭 UI
		
		
	
	end 
	local view = Drequire("game.activity.PropRecycling.PropRecyclingBagConfirm"):create(callback)
	PopupViewController:addPopupView(view)
end

function PropRecyclingBag:onCloseClick(pSender, event)
	self:call("closeSelf")
end

function PropRecyclingBag:onCleanup()
    gNotifierCenter:ignoreScope(self)
end

function PropRecyclingBag:refreshView()
	self.m_select = 0
	self.m_selectColIdx = -1
	self:onSearch()

	
    self.m_tableView:reloadData()
	if self.curContentOffset then 
		local mincurry = self.m_tableView:minContainerOffset().y
		 self.curContentOffset.y =  self.curContentOffset.y - self.mincurry + mincurry
		 self.m_tableView:setContentOffset(self.curContentOffset)
		 self.curContentOffset = nil 
	end 
end


function PropRecyclingBag:OnClickBgCbFilter()
    self.ui.m_selectNode:setVisible(not self.ui.m_selectNode:isVisible())
end


function PropRecyclingBag:updateItemsByNum(page,id,num)
     
end 
--这里我们先不管隐藏的东西 先


function PropRecyclingBag:onSearch()

	local showData = PropRecycCtl:getItemsByPage(self.m_page)
    self.m_data =   self:searchData(showData)
end

function PropRecyclingBag:searchData(data)
	local  reData = {}
	classOpenVec = {}
	local closeFlag=0
	local itemId = ""

	local index = 0

   
	local arr44 = {}
    local groupIndex = 0

	for key, value in pairs(data) do --先处理一下
		local tmpToolId =  value
		local i = math.floor(index/4)
        if i ~= groupIndex then 
            groupIndex = i
        end
        if arr44[groupIndex+1] == nil then 
            arr44[groupIndex+1] = {}
        end
        table.insert(arr44[groupIndex+1], tmpToolId)
		index = index + 1
	end
	
	for key, value in pairs(arr44) do --先处理一下
		 local itemId = ""
		 local  arrEnd = #value
          for key, id in pairs(value) do
				itemId =  itemId..id
				if key ~= arrEnd then
					itemId =  itemId ..":"
				end 
		  end 
         table.insert(reData,tostring(itemId))
		 classOpenVec[#classOpenVec + 1] = closeFlag
	end 

	return reData
end


function PropRecyclingBag:initTableView()
    self.ui.m_listNode:removeAllChildren()
	self.viewSize = self.ui.m_listNode:getContentSize()
    self.m_tableView = cc.TableView:create(self.viewSize)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listNode:addChild(self.m_tableView)
end


function PropRecyclingBag:initSelectTableView()
    if not self.m_selectTableView then

		local size = self.ui.m_pNodeSelectList:getContentSize()
        local width   = PropRecycCtl:getsmeltNumMax() *  120
        self.ui.m_pNodeSelectList:setContentSize(cc.size(width,size.height))

        self.m_selectTableView = cc.TableView:create(self.ui.m_pNodeSelectList:getContentSize())
        self.m_selectTableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        self.m_selectTableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_selectTableView:setDelegate()
        self.m_selectTableView:registerScriptHandler(
            function(tab, idx)
                return self:select_cellSizeForTable(tab, idx)
            end,
            cc.TABLECELL_SIZE_FOR_INDEX
        )
        self.m_selectTableView:registerScriptHandler(
            function(tab, idx)
                return self:select_tableCellAtIndex(tab, idx)
            end,
            cc.TABLECELL_SIZE_AT_INDEX
        )
        self.m_selectTableView:registerScriptHandler(
            function(tab)
                return self:select_numberOfCellsInTableView(tab)
            end,
            cc.NUMBER_OF_CELLS_IN_TABLEVIEW
        )
        self.ui.m_pNodeSelectList:addChild(self.m_selectTableView)
    end
    self.m_selectTableView:reloadData()
end


function PropRecyclingBag:select_cellSizeForTable(tab, idx)
    return 120, 120
end

function PropRecyclingBag:select_tableCellAtIndex(tab, idx)
    if idx >= #self.m_waitingItems then
        return
    end

    local luaIndex = idx + 1

    local itemData = self.m_waitingItems[luaIndex]

    local cell = tab:dequeueCell()

    if not cell then
        cell = FurnaceItemCell:create() --默认为0
    end

    cell:refreshCell(itemData,luaIndex)

    return cell
end

function PropRecyclingBag:select_numberOfCellsInTableView()
    return #self.m_waitingItems
end

function PropRecyclingBag:refreashTabList(selectedIdx)
	for i = 1, BagTab_NUM, 1 do
		self.m_bagTabCellMap[i]:refreshData(i, selectedIdx);
	end
	if self.m_page ~= selectedIdx then
		self.m_page = selectedIdx;
		self:refreshView()
	end
end

function PropRecyclingBag:cellSizeForTable(table, idx)
	if (idx >= #self.m_data) then return 0, 0 end
	if (idx + 1 == self.m_select) then
		local t = self.m_data[idx + 1]
		local num = #t
		return 640, 240	 + 124	
	else
		return 640, 124
	end
end

function PropRecyclingBag:tableCellAtIndex(table, idx)
	if (idx >= #self.m_data) then return end
	local cell = table:dequeueCell()
	if cell == nil then
		
		cell = StoreBagCell:create()
	end
    if cell then
		cell:setData(self.m_data[idx + 1], classOpenVec[idx + 1], idx + 1,self.m_callback) 
		if idx + 1 == self.m_select then
			self.mincurry = self.m_tableView:minContainerOffset().y
			self.curContentOffset = self.m_tableView:getContentOffset()
			cell:showDetail(self.m_selectColIdx)
		end
	end
	return cell
end

function PropRecyclingBag:numberOfCellsInTableView(table)
	return math.ceil(#self.m_data)  or 0
end

function PropRecyclingBag:onReturnButtonClick()
    PopupViewController:call("goBackPopupView")
end



function StoreBagTabCell:create(index,  curSelectedIdx,callback)
    local cell = StoreBagTabCell.new()
	cell:initNode(index,  curSelectedIdx,callback)
    return cell	
end

function StoreBagTabCell:initNode( index,  curSelectedIdx,callback)
	local ccbUri = "PropRecycBagTabCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node =  CCBReaderLoad(ccbUri, proxy, self)
	
	self:addChild(node)
	--self:setContentSize(node:getContentSize())
	self.m_callback = callback
    self:setData(index,curSelectedIdx);

    return true;
end

function StoreBagTabCell:setData( index, curSelectedIdx)

    self.m_index = index;
	self.m_curSelectedIdx = curSelectedIdx;
    local isSelected = index == self.m_curSelectedIdx;
	self.m_btnSelect:setVisible(isSelected);

	if index == 6 then 
	 
		local frame = CCLoadSprite:call("loadResource",PropRecycCtl.isCommonItems and "Common666_new_shoucang.png" or "Common666_new_yincang.png")
		if frame then
			self.m_tabIcon:setDisplayFrame(frame);
		end
		local name = PropRecycCtl.isCommonItems and "664018" or "664019"
		self.m_tabLabel:setString(getLang(name));

	else 
		 local frame = CCLoadSprite:call("loadResource", bagTabIconStr[index])
		if frame then
			self.m_tabIcon:setDisplayFrame(frame);
		end
		self.m_tabLabel:setString(getLang(bagTabStr[index]));
	end 
   
    if isSelected then
        self.m_tabLabel:setColor(bag_l_color);
	else
        self.m_tabLabel:setColor(bag_n_color);
	end
	self.m_btnTab:setTag(index);
	self:setTag(index);
	self.m_btnTab:setEnabled(not isSelected);

	self.m_switchBtn:setVisible(index == 6)
end

function StoreBagTabCell:refreshData( index, curSelectedIdx)
    self.m_curSelectedIdx = curSelectedIdx;
    local isSelected = index == self.m_curSelectedIdx;
    self.m_btnSelect:setVisible(isSelected);
    self.m_tabLabel:setString(getLang(bagTabStr[index]))
    if isSelected then
        self.m_tabLabel:setColor(bag_l_color);
    
    else
        self.m_tabLabel:setColor(bag_n_color);
	end
    self.m_btnTab:setEnabled(not isSelected);
end

function StoreBagTabCell:onSwitchClicked( pSender,  pCCControlEvent)
    if self.m_index == 6 then 
		 PropRecycCtl.isCommonItems =  not PropRecycCtl.isCommonItems
		local frame = CCLoadSprite:call("loadResource",PropRecycCtl.isCommonItems and "Common666_new_shoucang.png" or "Common666_new_yincang.png")
		if frame then
			self.m_tabIcon:setDisplayFrame(frame);
		end
		local name = PropRecycCtl.isCommonItems and "664018" or "664019"
		self.m_tabLabel:setString(getLang(name));

		gNotifierCenter:trigger("chose_common_hide",tbl)
	end 
end


function StoreBagTabCell:onClickBtn( pSender,  pCCControlEvent)
    if self.m_curSelectedIdx ~= self.m_index then
        self.m_curSelectedIdx = self.m_index;
		if self.m_callback then
			self.m_callback(self.m_index)
		end
	end
end

function StoreBagCell:create( )
    local view = StoreBagCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"PropRecycBagCell.ccbi",0,nil,true,{"onClickUseBtnClick"})
	if view:initView() then
		return  view
	end 
	
	return nil 
end

function StoreBagCell:initView()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("102137"))--使用
	-- touch 事件
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then	
			return self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

    self.ui.m_desLabel:setAnchorPoint(cc.p(0, 1))
    self.m_select = 0
    return true;
end

function StoreBagCell:setData( itemIds,type,idx,callback) 
	self.m_callback = callback
	self.m_select = 0
	self.m_idx = idx
	self.m_type = type
	local idArr = string.split(itemIds,":")
	self.m_idArr = idArr
	--self.itmes = {}
	for i = 1, 4, 1 do
		self.ui["m_picNode"..i]:removeAllChildren()
		self.ui["m_numLabel"..i]:setString("")
		self.ui["m_itemNode"..i]:setVisible(false)
		
	end
	for key, v in pairs(idArr) do
		local item  = ToolController:call("getToolInfoForLua", tonumber(v))
		if item then
			local count =   item:call("getCNT")
			 CCCommonUtilsForLua:call("createGoodsIcon", tonumber(v),  self.ui["m_picNode"..key], CCSizeMake(92, 92))
			self.ui["m_numLabel"..key]:setString(count)
		end
		self.ui["m_itemNode"..key]:setVisible(true)
		--self.itmes[v] = key  
	end
	self:hideDetail()
end

function StoreBagCell:hideDetail()
	self.ui.m_desNode:setVisible(false)
	self.ui.m_itemsNode:setPositionY(0)
	self.ui.m_selectSpr:setVisible(false)
	self.ui.m_arrowSpr:setVisible(false)
end

function StoreBagCell:showDetail(selectIdx)
	self.m_select = selectIdx
	self.ui.m_desNode:setVisible(true)
	self.ui.m_itemsNode:setPositionY(240)
	self.ui.m_selectSpr:setVisible(true)
	self.ui.m_arrowSpr:setVisible(true)
	--local item =  ToolController:call("getToolInfoForLua", tonumber(self.m_idArr[selectIdx]) )

	local speed = 1000 / PropRecycCtl:getConstTime()
	local speedStr = getLang("52802822", string.format("%.2f", tonumber(speed) or 0))
	self.ui.m_effectLab:setString(speedStr)
	--if item then
		
	local name = CCCommonUtilsForLua:call("getNameById", tostring(self.m_idArr[selectIdx]))
	local desc = CCCommonUtilsForLua:call("getPropById", tostring(self.m_idArr[selectIdx]), "description")
	self.ui.m_nameLabel:setString(name)
	self:setDesc(getLang(desc))
	
	--end
	if self.ui["m_itemNode"..selectIdx] then
		local x = self.ui["m_itemNode"..selectIdx]:getPositionX()
		self.ui.m_selectSpr:setPositionX(x)
		self.ui.m_arrowSpr:setPositionX(x)
	end
end

function StoreBagCell:setDesc(text)
	local viewSize = self.ui.m_lbDesNode:getContentSize()
	local desLabel = cc.Label:createWithSystemFont(text, "Helvetica", 18, cc.size(viewSize.width,0))
	local a = desLabel:getContentSize()
	local isOverlen = desLabel:getContentSize().height > viewSize.height
	self.ui.m_desLabel:setString(text)
	self.ui.m_desLabel:setVisible(not isOverlen)
    self.ui.m_lbDesNode:setVisible(isOverlen)
    if not isOverlen then
        return
    end
	self.ui.m_lbDesNode:removeAllChildren()
	local ContentLabel = desLabel
    desLabel:setAnchorPoint(cc.p(0, 0))
	desLabel:setColor(cc.c3b(182, 159, 119))
	local scrollView = cc.ScrollView:create()
	if scrollView ~= nil then
		scrollView:setViewSize(self.ui.m_lbDesNode:getContentSize())
		scrollView:setPosition(cc.p(0,0))
		scrollView:setScale(1.0)
		scrollView:ignoreAnchorPointForPosition(true)
		scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.ui.m_lbDesNode:addChild(scrollView)
		local mainNode = cc.Node:create()
		scrollView:addChild(mainNode)
		mainNode:addChild(desLabel)
		mainNode:setPosition(cc.p(0, 0))
		local contentSize = desLabel:getContentSize()
		scrollView:setContentSize(contentSize)
		scrollView:setContentOffset(CCPoint(0, self.ui.m_lbDesNode:getContentSize().height - contentSize.height))
		local viewSize = scrollView:getViewSize()
		scrollView:setTouchEnabled(contentSize.height > viewSize.height)
	end

	return ContentLabel
end

function StoreBagCell:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function StoreBagCell:onTouchMoved(x, y)
end

function StoreBagCell:onTouchEnded(x, y)
	local mv = y - self.m_touchPoint.y
	if (math.abs(mv) > 10) then return end
	if isTouchInside(self.ui.m_pControlButton17, x, y) then
		self:onSelect(1)
	elseif isTouchInside(self.ui.m_pControlButton18, x, y) then
		self:onSelect(2)
	elseif isTouchInside(self.ui.m_pControlButton19, x, y) then
		self:onSelect(3)
	elseif isTouchInside(self.ui.m_pControlButton20, x, y) then
		self:onSelect(4)
	end
end

function StoreBagCell:onClickOpen(ration)
	if (CCCommonUtilsForLua:call("isFlip")) then
		ration = ration * (-1)
	end
	local rotateto = cc.RotateTo:create(0.2, ration)
	self.ui.m_arrowSpr:runAction(rotateto)
end

function StoreBagCell:onClickUseBtnClick(pSender, event)
	local id = self.m_idArr[self.m_select]
	local item = ToolController:call("getToolInfoForLua", tonumber(id))
	 
	if item == nil then
		return
	end
	-- if tonumber(item.config.type) == OLegendItemController.BagType.Intelligence then
	-- 	local count = 1
    --     local cmd = OLegendItemController:getInstance():getItemCmd()
    --     cmd:useTool(item.info.uuid,item.info.itemId,count)
	-- 	return
	-- end
	local  select = function(itemId,num)
         
		
		local function confirmBuy(  )

		   if  PropRecycCtl:canItemData(itemId,num)  then
				PropRecycCtl:requestSmelt(itemId,num)
		   end 
          
        end 
        local _tips = getLang("52802841")
        YesNoDialog:call("showYesNoFun", _tips, cc.CallFunc:create(confirmBuy),getLang("confirm"), nil, getLang("cancel_btn_label"))


	end 
	local  count = item:call("getCNT")
	local ToolNumSelectView = Drequire("game.activity.PropRecycling.PropRecyclingSelectView")
	local view = ToolNumSelectView:create(id,1,tonumber(count),select)
	PopupViewController:addPopupView(view)
end

function StoreBagCell:onSelect(tag)
	if tag > #self.m_idArr or self.m_idArr[tag] == "" then
		return
	end
	if self.m_callback then
		self.m_callback(self.m_idx,tag)
	end
end

function StoreBagCell:useToolRefresh(id)

    
	if self.m_select == 0 then
		return
	end

	if id ~= tonumber(self.m_idArr[self.m_select]) then 
       return
	end 
	if self.m_idArr[self.m_select] then
		
		local item  = ToolController:call("getToolInfoForLua", tonumber(self.m_idArr[self.m_select]))
		if item then
			-- CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.m_idArr[self.m_select]), self.ui["m_picNode"..self.m_select], CCSizeMake(92, 92))
			 self.ui["m_numLabel"..self.m_select]:setString(item.count)
		end
	end
end

function StoreBagCell:onEnter()
	gNotifierCenter:listen("udpate_itemData", self.useToolRefresh, self)
end

function StoreBagCell:onExit( )
	gNotifierCenter:ignore("udpate_itemData", self.useToolRefresh, self)
end






function FurnaceItemCell:create()
    local view = FurnaceItemCell:new()
    utils.getExtendClass("Template_ui"):create(view, "FurnaceItemCell.ccbi", 0, nil, true, {"onControlClean"})
    if view:initView() then
        return view
    end

    return nil
end



function FurnaceItemCell:initSpine(jsonName,atlasName,action,pNode)
    
    local utils = cc.FileUtils:getInstance()
    local wpath = utils:getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = dpath ..jsonName
    local atlas = dpath .. atlasName
     
    if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
			animationObj:setAnimation(0,action , true) --初始状态都是待机
            if pNode then 
                pNode:addChild(animationObj) 
            end 
             
          return    animationObj  
        end
    end

    return nil 
end 

function FurnaceItemCell:refreshCell(params,index)
  
        self.params = params
     	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_pSpriteAdd, true)
		self.ui.m_pSpriteAdd:setVisible(true)
		self.ui.m_pNodeNum:setVisible(not params.isNone)
		self.ui.m_pControlButtonClean:setVisible(not params.isNone)
		self.ui.m_picNode:removeAllChildren()
		self.ui.m_pSpriteNow:removeAllChildren()
		self.ui.m_pNodeKuang:removeAllChildren()
		self.ui.m_pSpriteNow:setVisible(false)
     if not params.isNone then 
     
        CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.params.itemId), self.ui.m_picNode, CCSizeMake(92, 92))
        self.ui.m_numLabel:setString(self.params.num) 
        self.ui.m_pSpriteAdd:setVisible(false)
		self.ui.m_pSpriteNow:setVisible(index == 1)
        
		if index == 1 then 
			local  kuang =   self:initSpine("melting_kuang.json","sk_melting_kuang.atlas","animation",self.ui.m_pNodeKuang)
			kuang:setScale(0.85)
			kuang:setPositionY(4)
        end 
		
		-- 	self:initSpine("melting_fire.json","sk_melting_fire.atlas","animation",self.ui.m_pSpriteNow)
		
    end 
    
    
	--self:setConstTime(params)

end

function FurnaceItemCell:setConstTime(params)
	self.ui.m_pNodeTime:setVisible(true)
	local time =  format_time(PropRecycCtl:getAllConstTime(params.num)) 
	self.ui.m_pLabelTime:setString(time)
end 
function FurnaceItemCell:initTouchHandle()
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
end 
function FurnaceItemCell:initView()
    self:initTouchHandle()
    return true
end

function FurnaceItemCell:onTouchBegan(x, y) 
    
    if (isTouchInside(self.ui.itmeBg, x, y)) then
		self.m_touchPoint = ccp(x, y)	
		return true
	end

    return false
end 


function FurnaceItemCell:onTouchEnded(x, y)  
    
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    
    if not self.params.isNone then
       return
    end 
     
  

end


function FurnaceItemCell:onControlClean()
     
     local callBack = function(  )
           PropRecycCtl:requestSmeltCancel(tostring(self.params.itemId))
     end 
     local bag =  Drequire("game.activity.PropRecycling.PropRecyclingCancelConfirm"):create(self.params,callBack)
     PopupViewController:addPopupView(bag)
   -- PropRecycCtl:requestSmeltCancel(tostring(self.params.itemId))
end 

return PropRecyclingBag