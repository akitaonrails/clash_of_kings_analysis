local GiftGiveHistoryView = class('GiftGiveHistoryView', function()
        return PopupBaseView:create()
    end
)

function GiftGiveHistoryView:create(serverId)
    local view = GiftGiveHistoryView.new()
    if view:initView() == false then 
        return nil
    end
    return view 
end
function GiftGiveHistoryView:onEnter()
    registerScriptObserver(self, self.getDataBack, "MsgGetKingsGiftHistoryCommand")
end
function GiftGiveHistoryView:onExit()
    self:setTouchEnabled(false)
    unregisterScriptObserver(self, "MsgGetKingsGiftHistoryCommand")
end
function GiftGiveHistoryView:initView()

    if self:init(true,1) == false then
        return false
    end
    
    CCLoadSprite:doResourceByCommonIndex(7,true)
    CCLoadSprite:doResourceByCommonIndex(208,true)
    self:setIsHDPanel(true)
    local ccb =CCBLoadFile("ccbi/WarBuildInfoLua.ccbi",self)
    
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    ccb:registerScriptHandler(onNodeEvent)

    self:setContentSize(ccb:getContentSize())
    self.m_tableView =cc.TableView:create(self.m_listNode:getContentSize())

    local cellSizeForTable = function(tab, idx)
        return self:cellSizeForTable(tab, idx)
    end
    local tableCellAtIndex = function(tab, idx)
        return self:tableCellAtIndex(tab, idx)
    end
    local numberOfCellsInTableView = function(tab)
        return self:numberOfCellsInTableView(tab)
    end

    self.m_tableView:setDirection(kCCScrollViewDirectionVertical)
    --设置排列方式
    self.m_tableView:setVerticalFillOrder(kCCTableViewFillTopDown)
    self.m_tableView:setTouchPriority(1)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_listNode:addChild(self.m_tableView)
    self.m_titleText:setString(getLang("110122"))

    self.m_infoNode:setVisible(false)
    self.m_historyNode:setVisible(true)
    self.m_historyBtn:setVisible(false)
    self.m_infoBtn:setVisible(false)

    -- registerNodeEventHandler(self)
    -- self:registerTouchFuncs()
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:registerScriptTouchHandler(onTouch)
    self:setTouchEnabled(true)
    -- self:setSwallowsTouches(true)

    self:getData()

	if CCCommonUtilsForLua:call("checkBeIphoneX") then
        self.m_touchNode:setPositionY(self.m_touchNode:getPositionY() + Cocos_iPhoneXBottomSpace)
		self.m_infoNode:setPositionY(self.m_infoNode:getPositionY() + Cocos_iPhoneXBottomSpace) 
	end

    return true
end


function GiftGiveHistoryView:getData()
    local GetKingsGiftHistoryCommand =Drequire("game.King.GetKingsGiftHistoryCommand")
    local cmd = GetKingsGiftHistoryCommand:create()
    cmd:send()
end

function GiftGiveHistoryView:getDataBack(dict)
    self.m_contents ={}
    self.m_times ={}
    local obj = dictToLuaTable(dict)
    if obj and obj.list then
        for k,v in pairs(obj.list) do
            local tmp ={}
            tmp.toName =v.toUserName
            if v.rewardName then
                tmp.senderName =v.rewardName
            end
            if v.rewardAbbr then
                tmp.senderAbbr =v.rewardAbbr
                if tmp.senderAbbr ~= "" then
                    tmp.senderName =string.join("(", tmp.senderAbbr, ")", tmp.senderName)
                end
            end
            if v.officerId then
                tmp.officerId =v.officerId
                tmp.officerName =CCCommonUtilsForLua:call("getPropById", tmp.officerId, "name")
            end
            if v.abbr then
                tmp.abbr =v.abbr
            end
            if tmp.abbr ~= "" then
                tmp.toName ="(" .. tmp.abbr .. ")" .. tostring(tmp.toName)
            end
            tmp.rewardName =getLang(v.pDialogId)
            tmp.str =_lang_4("146404",getLang(tmp.officerName),tostring(tmp.senderName),tostring(tmp.toName),tostring(tmp.rewardName))
            tmp.time =v.sendTime
            tmp.timeStr =CCCommonUtilsForLua:call("timeStampToDHM",tostring(tmp.time))
            table.insert(self.m_contents,tmp.str)
            table.insert(self.m_times,tmp.timeStr)
        end
        
    end

    self:refreshView()
end

function GiftGiveHistoryView:refreshView()
    self.m_tableView:reloadData()
end

function GiftGiveHistoryView:getContentHeight(str)
    local testText = nil
    if CCCommonUtilsForLua:isIosAndroidPad() then
        testText =cc.LabelTTF:create("","Helvetica",36)
        testText:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        testText:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
        testText:setDimensions(cc.size(882,0))
        testText:setAnchorPoint(ccp(0,1))
    else
        
        testText =cc.LabelTTF:create("","Helvetica",20)
        testText:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        testText:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
        testText:setDimensions(cc.size(490,0))
        testText:setAnchorPoint(ccp(0,1))
    end
    testText:setString(str)
    -- TestTTF =testText
    return testText:getContentSize().height
end

function GiftGiveHistoryView:scrollViewDidScroll(view)
end

function GiftGiveHistoryView:tableCellTouched(table,cell)
end

-- function GiftGiveHistoryView:tableCellSizeForIndex(table,idx)
--     if idx >= #self.m_contents then
--         return 0,0
--     end
--     local str =self.m_contents[idx+1]
--     self.m_testTxt:setString(tostring(str))
--     local msgHeight =self.m_testTxt:getContentSize().height *self.m_testTxt:getScaleY() +20
--     return 640,msgHeight
-- end

function GiftGiveHistoryView:cellSizeForTable(table,idx)
    if idx >= #self.m_contents then
        return 0,0
    end
    local str =self.m_contents[idx+1]
    local height = self:getContentHeight(str)
    local msgHeight =height +20
    -- --msgHeight = 40
    return 640,msgHeight
    -- return 640,60
end

function GiftGiveHistoryView:tableCellAtIndex(table,idx)
    if idx >= #self.m_contents then
        return nil 
    end
    local cell =table:dequeueCell()
    local contentStr =self.m_contents[idx+1]
    local timeStr =self.m_times[idx+1]
    if not cell then
        cell = Drequire("game.King.KingsGiftHistoryCell"):create()
    end
    cell:setData(contentStr,timeStr)
    return cell
end

function GiftGiveHistoryView:onTouchBegan(x, y)
    return true
end

function GiftGiveHistoryView:onTouchMoved(x, y)

end

function GiftGiveHistoryView:onTouchEnded(x, y)
    if not isTouchInside(self.m_listNode,x,y) then
		self:closeSelf()
	end
end
function GiftGiveHistoryView:numberOfCellsInTableView(table)
    local size =#self.m_contents
    return size
end

return GiftGiveHistoryView