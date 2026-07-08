
local HolyLandFAQView = class("HolyLandFAQView", PopupBaseView)
local HolyLandFAQCell = class("HolyLandFAQCell", cc.Layer)

function HolyLandFAQCell:create(index, data)
	local node = HolyLandFAQCell.new()
	Drequire("game.holyland.ui.HolyLandFAQCell1_ui"):create(node, 1)
	node:refreshCell(index,data )
	return node
end

function HolyLandFAQCell:refreshCell(index, data)
	self.index = index
	self.m_data = data
	--self.ui.m_rootNode:setVisible(false)

	self.ui.m_numLab:setString(index)
	self.ui.m_desLab:setString(getLang(data.stagedialog))
	
	self.ui.m_timeLab:setString(data.starttime.."-"..data.endtime)

	local nowTime = GlobalData:call("shared"):call("getWorldTime")
	local today = os.date("!*t",nowTime) 

	local  sh, m = data.starttime:match("(%d+):(%d+)")
	local  eh, m = data.endtime:match("(%d+):(%d+)")
	local  month, day = data.date:match("(%d+).(%d+)")

	if today.year == tonumber(data.year) and today.month == tonumber(month) and today.day == tonumber(day) 
	and tonumber(today.hour) >= tonumber(sh) and tonumber(today.hour) < tonumber(eh) then

		self.ui.m_numLab:setColor(cc.c3b(18, 195, 38))
		self.ui.m_desLab:setColor(cc.c3b(18, 195, 38))
		self.ui.m_timeLab:setColor(cc.c3b(18, 195, 38))
	else
		self.ui.m_numLab:setColor(cc.c3b(188, 188, 188))
		self.ui.m_desLab:setColor(cc.c3b(188, 188, 188))
		self.ui.m_timeLab:setColor(cc.c3b(137, 137, 137))
		
	end
end


---------------------------------------------HolyLandFAQCell2------------------------------------

local HolyLandFAQCell2 = class("HolyLandFAQCell2", cc.Layer)

function HolyLandFAQCell2:create(index, data)
	local node = HolyLandFAQCell2.new()
	Drequire("game.holyland.ui.HolyLandFAQCell2_ui"):create(node, 1)
	node:refreshCell(index,data )
	return node
end

function HolyLandFAQCell2:refreshCell(index, data)
	self.index = index
	self.m_data = data
	self.ui.m_nameLab:removeAllChildren()
	local label = IFHyperlinkText:call("create", getLang(data.title),cc.size(480, 80), false, false)
    label:setAnchorPoint(ccp(0,1))
	self.ui.m_nameLab:addChild(label)
	self.titleLabel = label

	self.ui.m_desLab:removeAllChildren()
	local label = IFHyperlinkText:call("create", getLang(data.dialog),cc.size(480, 80), false, false)
	label:setAnchorPoint(ccp(0,1))
	self.ui.m_desLab:addChild(label)
	self.descLabel = label

	if tonumber(data.type) == 2 and data.pic then
		self.ui.m_sp:setVisible(true)
		self.ui.m_sp:setSpriteFrame(CCLoadSprite:call("loadResource", data.pic..".png"))
	else
		self.ui.m_sp:setVisible(false)
		local contentSize = self.descLabel:getContentSize()
		local totalHeight = contentSize.height + 50 + 20 --	contentSize.height是内容文本的高度,50是内容文本在上方的间距,20是在下方的间距,因为上方还有标题文本,所以上方留的区域要大一些
		self.ui.m_pLayerColor13:setContentSize(528, totalHeight)
		self.ui.m_pContentNode:setPositionY(totalHeight)
	end
	-- local h = self.ui.m_desLab:getContentSize().height
	-- if h > 320 then
	-- 	self.ui.m_pLayerColor13:setContentSize(cc.size(self.ui.m_pLayerColor13:getContentSize().width,370 + ( h - 320)))
	-- end
	-- self.ui.m_desLab:setPositionY(self.ui.m_pLayerColor13:getContentSize().height - 50)
	-- self.ui.m_nameLab:setPositionY(self.ui.m_pLayerColor13:getContentSize().height - 21)
end
function HolyLandFAQCell2:getH()
	return self.ui.m_pLayerColor13:getContentSize().height
end


---------------------------------------------HolyLandFAQBtnCell------------------------------------

local HolyLandFAQBtnCell = class("HolyLandFAQBtnCell", cc.Layer)

function HolyLandFAQBtnCell:create(index, data,callback)
	local node = HolyLandFAQBtnCell.new()
	Drequire("game.holyland.ui.HolyLandFAQBtnCell_ui"):create(node, 1)
	node:refreshCell(index,data ,callback)
	return node
end

function HolyLandFAQBtnCell:refreshCell(index, data,callback)
	self.index = index
	self.m_data = data
	self.m_callback = callback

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
	local dateS = string.split(data,":")
	self.ui.m_numLab:setString(dateS[2])
end

function HolyLandFAQBtnCell:onTouchBegan(x, y)
	if  isTouchInside(self.ui.m_sp, x, y) then
		self.m_callback(self.m_data,self.index)
		return true
	end

	return false
end

function HolyLandFAQBtnCell:onTouchEnded(x,y)

end

function HolyLandFAQBtnCell:setSelect(index)
	--self.ui.m_sp:setVisible(not show)
	self.ui.m_spSelect:setVisible(index == self.index)
	if index == self.index then
		self.ui.m_numLab:setColor(cc.c3b(182,158,119))
		--self.ui.m_sp:setSpriteFrame(CCLoadSprite:call("loadResource","chuzheng_yeqian_xuanzhong.png"))
	else
		self.ui.m_numLab:setColor(cc.c3b(179,179,179))
		--self.ui.m_sp:setSpriteFrame(CCLoadSprite:call("loadResource","shengyu_biaotidi.png"))
	end
	--self.ui.m_sp:setContentSize(cc.size(95,57))
end

----------------------------------HolyLandFAQView-----------------------------------------------


function HolyLandFAQView:create(config, idx,callback,changeCallBack)
	local view = HolyLandFAQView.new()
    Drequire("game.holyland.ui.HolyLandFAQView_ui"):create(view, 1)
    view:initView()
	return view
end

function HolyLandFAQView:initView()
	CCLoadSprite:call("loadDynamicResourceByName", "HolyLand_city_face")
	self.ui.m_titleLabel:setString(getLang("382096"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab1, getLang("382097"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab2, getLang("382098"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab3, getLang("382099"))

    HolyLandController.getInstance():getCmdManager():reqApplyCampList()
    self.m_arrData = {}
	self.m_tab = 1
	self:getData(1)
	
    return true
end

function HolyLandFAQView:setTab()
	for i = 1, 3, 1 do
		local str = i== self.m_tab and "Common666_butten_chengyeqian_xiao.png" or "Common666_butten_lanyeqian_zhong.png"
		self.ui["m_tab"..i]:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', str), CCControlStateNormal)
		local color = i == self.m_tab and ccc3(251, 235, 187) or ccc3(140, 147, 153)
		CCCommonUtilsForLua:call('setButtonTitleColor', self.ui["m_tab"..i], color)
	end
end

function HolyLandFAQView:getData(tag)
	self.m_arrData = HolyLandController:getInstance():getConfigModel():getFAQConfig(tag)
	self:refreshView()
	self:setTab()
end

function HolyLandFAQView:refreshView()
	self.ui.m_tabNode1:setVisible(false)
	self.ui.m_listNode:setVisible(false)
	self.ui.m_listNode1:setVisible(false)
	if self.m_tab == 1 then
		self.ui.m_tabNode1:setVisible(true)
		self:createBtn()
	elseif self.m_tab == 2 then
		self.ui.m_listNode:setVisible(true)
		table.sort(self.m_arrData, function(a,b)
		
			return tonumber(a.id) < tonumber(b.id)
			
		end)
		if self.m_tableView == nil then
			self:createTableView()
		else
			self.m_tableView:reloadData()
		end
		
	elseif self.m_tab == 3 then
		self.ui.m_listNode1:setVisible(true)
		self:createTab3View()
	end

end

function HolyLandFAQView:createTab3View()
	-- 创建滑动
	if self.scrollViewTb3 then
		return
	end
	local viewSize = self.ui.m_listNode1:getContentSize();
	self.scrollViewTb3 = CCScrollView:create(viewSize)
    self.scrollViewTb3:setDirection(kCCScrollViewDirectionVertical)
    self.ui.m_listNode1:addChild(self.scrollViewTb3)

    local count = 0
	local totalH = 0
	table.sort(self.m_arrData, function(a,b)
		
		return tonumber(a.id) > tonumber(b.id)
		
	end)
	for k, v in pairs(self.m_arrData) do
		local cell = HolyLandFAQCell2:create(k,v)
	    self.scrollViewTb3:addChild(cell)
    	cell:setPosition(ccp(0, totalH))
    	totalH = totalH + (cell:getH()+10)
 	end

	local contentSize = cc.size(viewSize.width, totalH)
	self.scrollViewTb3:setContentSize(contentSize)
	local a = self.scrollViewTb3:getContentOffset()
	self.scrollViewTb3:setContentOffset(ccp(0, viewSize.height - totalH));

end
	
function HolyLandFAQView:createBtn()
	-- 创建滑动
	if self.scrollView then
		return
	end
	local viewSize = self.ui.m_btnList:getContentSize();
	self.scrollView = CCScrollView:create(viewSize)
    self.scrollView:setDirection(kCCScrollViewDirectionHorizontal)
    self.ui.m_btnList:addChild(self.scrollView)

	local function callback(date,index)
       self:createCellList(date)
	   for i,v in ipairs(self.m_btnArr) do
			v:setSelect(index)
	   end
    end
    --创建节点
	 local totalWidth = 0
	 local width = 95
	 self.m_data = {}
	 self.m_btnArr = {}
	--  table.sort( self.m_arrData,function (a,b)
	-- 	if tonumber(a.year) ~= tonumber(b.year) then
	-- 		return tonumber(a.year) < tonumber(b.year)
	-- 	end
	-- 	return a.date < b.date
	--  end)


	local dateS = {}
     for i,v in ipairs(self.m_arrData) do
		local date = v.year..":"..v.date
    	if table.isNilOrEmpty(self.m_data[date]) then
			self.m_data[date] = {}
			table.insert(self.m_data[date],v)
			table.insert(dateS,date)
		else
			table.insert(self.m_data[date],v)
		end
    end

 	table.sort(dateS,function (a,b)
		local paramsA = string.split(a,":")
		local paramsB = string.split(b,":")
		if tonumber(paramsA[1]) ~= tonumber(paramsB[1]) then
			return tonumber(paramsA[1]) < tonumber(paramsB[1])
		end
		return paramsA[2] < paramsB[2]
	 end)

	self.m_keys = dateS

    local curTime = getTimeStamp()
    local formatTime = os.date("*t", curTime)
    local ty, tm, td = formatTime.year, formatTime.month, formatTime.day
    local todayNum = ty * 10000 + tm * 100 + td

    local function parseFAQDateKey(keyStr)
	if not keyStr then
		return nil
	end
	local ys, rest = tostring(keyStr):match("^(%d+):(.+)$")
	if not ys or not rest then
		return nil
	end
	local ms, ds = rest:match("^(%d+).(%d+)$")
	if not ms or not ds then
		return nil
	end
	return tonumber(ys), tonumber(ms), tonumber(ds)
    end

    --- 默认选中：优先「配置里与当天同一天」的页签；没有则选「不晚于今天的最近一天」；全部在未来则选第一个
    local select_index = 0
    local foundToday = false
    local bestLeqCount = nil
    local bestLeqNum = -1
    for i, v in ipairs(self.m_keys) do
	local count = i - 1
	local py, pm, pd = parseFAQDateKey(v)
	if py and pm and pd then
	    local kn = py * 10000 + pm * 100 + pd
	    if kn == todayNum then
		select_index = count
		foundToday = true
		break
	    end
	    if kn <= todayNum and kn >= bestLeqNum then
		bestLeqNum = kn
		bestLeqCount = count
	    end
	end
    end
    if not foundToday then
	if bestLeqCount ~= nil then
	    select_index = bestLeqCount
	else
	    select_index = 0
	end
    end

	local count = 0
	for _, v in ipairs(self.m_keys) do
		
		local cell = HolyLandFAQBtnCell:create(count,v,callback)
		
		if select_index == count then
			self:createCellList(v)
			cell:setSelect(count)
		end
    	self.scrollView:addChild(cell)
    	cell:setPosition(ccp(totalWidth, 0))
    	totalWidth = totalWidth + width
        table.insert(self.m_btnArr,cell)
		count = count + 1
	end

	local scrollToIdx = select_index
	if #self.m_keys > 5 and scrollToIdx > #self.m_keys - 5 then
		scrollToIdx = #self.m_keys - 5
	end
	if scrollToIdx < 0 then
		scrollToIdx = 0
	end
	local contentSize = cc.size(totalWidth, viewSize.height)
	self.scrollView:setContentSize(contentSize)
	local a = self.scrollView:getContentOffset()
	self.scrollView:setContentOffset(ccp(-95 * scrollToIdx, 0));

end

function HolyLandFAQView:createCellList(date)
	self.ui.m_cellListNode:removeAllChildren()
	-- 创建滑动
	local viewSize = self.ui.m_cellListNode:getContentSize();
	local scrollView = CCScrollView:create(viewSize)
    scrollView:setDirection(kCCScrollViewDirectionVertical)
    self.ui.m_cellListNode:addChild(scrollView)

    --创建节点
	local totalHeight = 0
	local count = 0
	local d = self.m_data[date]
	table.sort(d, function(a,b)
		return tonumber(a.id) < tonumber(b.id)
	end)
   	for i = #d, 1, -1 do
		local cell = HolyLandFAQCell:create(i,d[i])
		scrollView:addChild(cell)
		cell:setPosition(ccp(0, totalHeight))
		totalHeight = totalHeight + 60
		count = count + 1
		  	
    end


    local contentSize = cc.size(viewSize.width, totalHeight)
	scrollView:setContentSize(contentSize)
	scrollView:setContentOffset(ccp(0,viewSize.height - contentSize.height));



end

function HolyLandFAQView:createTableView()
	self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(self.m_tableView)
    self.m_tableView:reloadData()
end

function HolyLandFAQView:selectCallBack(idx)
	
end

function HolyLandFAQView:cellSizeForTable(table, idx)
    return 528, 380
end

function HolyLandFAQView:tableCellAtIndex(table, idx)
	--local dataType, warSituationData = self:getWarSituationDataAtIndex(idx)
	local  data = self.m_arrData[idx+1]
	local cell = table:dequeueCell()
	if cell then
		cell:refreshCell(idx, data)
	else
		cell = HolyLandFAQCell2:create(idx, data)
	end
	return cell
end

function HolyLandFAQView:numberOfCellsInTableView(table)
	local count = #self.m_arrData
	return count
end

function HolyLandFAQView:onCloseButtonClick()
	self:closeSelf()
end

function HolyLandFAQView:onEnter()
	 LuaScriptGuideController:getInstance():addUI("SanBattle_Help_Build_Btn", self.ui.m_tab2)
	 LuaScriptGuideController:getInstance():addUI("SanBattle_Help_Inf_Btn", self.ui.m_tab3)
	 LuaScriptGuideController:getInstance():addUI("SanBattle_Help_Close_Btn", self.ui.m_guideCloseNode)
end

function HolyLandFAQView:onExit()
	
end

function HolyLandFAQView:onTabClick(pSender, event)
	local tag = pSender:getTag()
	if tag == self.m_tab then
		return
	end
	self.m_tab = tag
	self:getData(tag)
end



return HolyLandFAQView