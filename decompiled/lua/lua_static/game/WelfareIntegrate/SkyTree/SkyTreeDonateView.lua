local SkyTreeDonateView = class("SkyTreeDonateView", PopupBaseView)

function SkyTreeDonateView:create(treeView)
    local view = SkyTreeDonateView.new()
    Drequire("game.WelfareIntegrate.SkyTree.SkyTreeDonateView_ui"):create(view, 0)
    if view:initView(treeView) then return view end
end

function SkyTreeDonateView:initView(view)
    self.m_view = view
    self.ctrl = require("game.WelfareIntegrate.SkyTree.SkyTreeController").getInstance()
    self.ui.m_lbScoreDes:setString(getLang("52665774"))
    self.ui.m_lbScoreOnce:setString(getLang("105514"))
    self.ui.m_btnDonate:setEnabled(false)
    self:setTitleName(getLang("386000"))

    self:setItemData()

    local size = self.ui.m_godsList:getContentSize()
    self.m_tableView = CCTableView:create(size)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.ui.m_godsList:addChild(self.m_tableView)
    self.m_tableView:reloadData()

    size = self.ui.m_donateList:getContentSize()
    self.m_tableView2 = CCTableView:create(size)
	self.m_tableView2:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_tableView2:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView2:setDelegate()
	self.m_tableView2:registerScriptHandler(function(tab, idx) return self:cellSizeForTable2(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView2:registerScriptHandler(function(tab) return self:numberOfCellsInTableView2(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView2:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex2(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.ui.m_donateList:addChild(self.m_tableView2)
    self.m_tableView2:reloadData()
    return true
end

function SkyTreeDonateView:setItemData()
    self.m_data = {}
    local dataList = ToolController:call("getInstance"):getProperty("m_allTools")
    for i = 1, #dataList do
        local tmpToolId = dataList[i]
        local info = ToolController:call("getToolInfoByIdForLua", tmpToolId)
        if info and (info:call("getCNT") > 0) and not self.ctrl.m_notDonateItem[tmpToolId] then
            table.insert(self.m_data, tmpToolId)
        end
    end

    self.ctrl.m_currentDonateNum = 0
    self.donateItems = {}
    self.m_itemList = {}
    local i = 0
    for k,v in ipairs(self.m_data) do
        i = i +1
        local index = math.floor((i- 1) / 5) + 1
        if not self.m_itemList[index] then
            self.m_itemList[index] = {}
        end
        table.insert(self.m_itemList[index], {id=v, select=false})
    end

    self:refreshNum(self.ctrl.m_currentDonateNum)
    self:refreshTimes()
    self:refreshCanGetWed()
end

function SkyTreeDonateView:refreshNum(num)
    if self.ctrl.m_donateNum > 0 then
        self.ui.m_lbScore:setString(num .. "/" .. self.ctrl.m_donateNum)
        if num >= self.ctrl.m_donateNum then
            self.ui.m_lbScore:setColor(cc.c3b(0, 255, 0))
        else
            self.ui.m_lbScore:setColor(cc.c3b(255, 0, 0))
        end
    else
        self.ui.m_lbScore:setString("")
        self.ui.m_lbScore:setColor(cc.c3b(255, 255, 255))
    end
    local width = self.ui.m_lbScore:getContentSize().width
    width = width + self.ui.m_lbScoreDes:getContentSize().width
    local size = self.ui.m_lbScoreDes:getParent():getContentSize()
    local x = (size.width - width) / 2
    self.ui.m_lbScoreDes:setPositionX(x)
    self.ui.m_lbScore:setPositionX(x + self.ui.m_lbScoreDes:getContentSize().width + 5)
end

function SkyTreeDonateView:refreshTimes()
    self.ui.m_lbDonateCount:setString(getLang("52665775", self.ctrl.m_donateTimes .. "/" .. self.ctrl.m_donateTimesMax))
end

function SkyTreeDonateView:refreshCanGetWed()
    if self.ctrl.m_canGetWed > 0 then
        self.ui.m_lbScoreOnce:setString(getLang("52665755", self.ctrl.m_canGetWed))
        self.ui.m_lbScoreDes:setVisible(true)
    else
        self.ui.m_lbScoreOnce:setString(getLang("52665759"))
        self.ui.m_lbScoreDes:setVisible(false)
    end
end

function SkyTreeDonateView:cellSizeForTable(tab, idx)
    return 640, 120
end

function SkyTreeDonateView:numberOfCellsInTableView(tab)
    return #self.m_itemList
end

function SkyTreeDonateView:tableCellAtIndex(tab, idx)    
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.WelfareIntegrate.SkyTree.SkyTreeDonateCell"):create()
        if not self.m_tableCells then
            self.m_tableCells = {}
        end
        table.insert(self.m_tableCells, cell)
    end
    cell:refreshCell(self, self.m_itemList[idx+1], idx)
    return cell
end

function SkyTreeDonateView:cellSizeForTable2(tab, idx)
    return 130, 130
end

function SkyTreeDonateView:numberOfCellsInTableView2(tab)
    return #self.donateItems
end

function SkyTreeDonateView:tableCellAtIndex2(tab, idx)    
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
        cell:setScale(1.6)
    end
    cell:refreshCell(self.donateItems[idx+1], idx)
    return cell
end

function SkyTreeDonateView:selectDonateItemCallBack(ref)
    if not ref then return end
    local data =  dictToLuaTable(ref)
    local item = {type = 0,quiz = 1,itemId = data.itemId,num = data.num}
    local isHave = false
    for i,v in ipairs(self.donateItems) do
        if v.itemId == data.itemId then
            v.num = data.num
            isHave = true
            break
        end
    end
    if isHave ==  false then
        table.insert(self.donateItems, item)
    end

    local num = 0
    for i,v in ipairs(self.donateItems) do
        num = num + v.num
    end
    self.ctrl.m_currentDonateNum = num
    self:refreshNum(num)
    -- self.ui.m_lbScore:setString(getLang("52145717",self:getScore()))
    self.m_tableView2:reloadData()
    self.ui.m_btnDonate:setEnabled(self.ctrl:isDonateFull() and self.ctrl:isCanDonate())
end

function SkyTreeDonateView:onEnter(  )
    registerScriptObserver(self, self.selectDonateItemCallBack, "SkyTreeDonate_select")
end

function SkyTreeDonateView:onExit(  )
    unregisterScriptObserver(self, "SkyTreeDonate_select")
    self.m_view:setDataCallBack()
    self.m_view:updateView()
end

function SkyTreeDonateView:onClickCancel()
    for k,v in ipairs(self.m_itemList) do
        for k2,v2 in ipairs(v) do
            v2.select = false
        end
    end
    for k,v in ipairs(self.m_tableCells) do
        v:setSelect(false)
    end
    self.ctrl.m_currentDonateNum = 0
    self:refreshNum(0)
    self.donateItems = {}
    self.m_tableView2:reloadData()
    self.ui.m_btnDonate:setEnabled(false)
end

function SkyTreeDonateView:onClickDonate()
    local donatestr = ""
    for i,v in ipairs(self.donateItems) do
        donatestr = table.concat( {donatestr,v.itemId,";",v.num} )
        if i < #self.donateItems then
        donatestr = donatestr.. "|"
        end
    end
    if donatestr ~= "" then
        local num = self.ctrl.m_canGetWed
        self.ui.m_btnDonate:setEnabled(false)
        local callback = function() 
            YesNoDialog:call("show", getLang("52665798", num)) 
            self:setItemData()
            self.m_tableView:reloadData()
            self.m_tableView2:reloadData()
        end
        self.ctrl:reqDonate(donatestr, callback)
    end
end

function SkyTreeDonateView:getCanDonateNum(itemId)
    local add_num = 0
    for i,v in ipairs(self.donateItems) do
        if tonumber(v.itemId) == itemId then
            add_num = v.num
            break
        end
    end
    return self.ctrl:getCanDonateNum() + add_num
end

return SkyTreeDonateView
