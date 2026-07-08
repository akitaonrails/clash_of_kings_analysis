--[[
    StrongestLordHistoryView
    最强领主榜单（0 阶段 or 1 历届）
]]

local StrongestLordHistoryView = class("StrongestLordHistoryView", PopupBaseView)

function StrongestLordHistoryView:create(type)
    local view = StrongestLordHistoryView.new()
    Drequire("game.WelfareIntegrate.StrongestLord.StrongestLordHistoryView_ui"):create(view)
    if view:initView(type) then
        return view
    end

    return nil
end

function StrongestLordHistoryView:ctor()
end

function StrongestLordHistoryView:initView(type)
    self.m_type = type
    self.m_data = {}
    
	self.m_tabView = cc.TableView:create(self.ui.m_infoList:getContentSize())
	self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tabView:setDelegate()
	local function cellSizeForTable( view, idx )
		return self:tableCellSizeForIndex(view, idx)
	end

	local function tableCellAtIndex( view, idx )
		return self:tableCellAtIndex(view, idx)
	end

	local function numberOfCellsInTableView( view )
		return self:numberOfCellsInTableView(view)
	end

	self.m_tabView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tabView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tabView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	-- self.m_tabView:setTouchEnabled(false)
    self.ui.m_infoList:addChild(self.m_tabView)

    return true
end
    

function StrongestLordHistoryView:onEnter()
    registerScriptObserver(self, self.getServerData, "StrongestLordHistoryView:getServerData")
    registerScriptObserver(self, self.getTopHistoryData, "StrongestLordHistoryView:getTopHistoryData")
    if self.m_type == 0 then
        self.ui.m_titleTxt:setString(_lang("105825"))
    elseif self.m_type == 1 then
        self.ui.m_titleTxt:setString(_lang("105836"));
    end

    if self.m_type == 0 then -- 阶段
        Drequire("game.WelfareIntegrate.StrongestLord.StrongestLordScoreHistoryCommand").create():send()
    elseif self.m_type == 1 then -- 历届
        Drequire("game.WelfareIntegrate.StrongestLord.StrongestLordLastHistoryCommand").create():send()
    end
end

function StrongestLordHistoryView:onExit()
    unregisterScriptObserver(self, "StrongestLordHistoryView:getServerData")
    unregisterScriptObserver(self, "StrongestLordHistoryView:getTopHistoryData")
end

function StrongestLordHistoryView:getServerData(data)
    self.m_data = {}
    local params = dictToLuaTable(data)
    if params then
        local array = params["list"] or {}
        if #array > 0 then
            local item = array[1]
            if item then
                local round = -99
                if item["round"] then
                    round = atoi(item["round"])
                end
                if round == 0 then
                    if self.m_type == 0 then
                        table.remove(array, 1)
                    end
                end
            end
        end

        local count = #array
        for index = count, 1, -1 do
            local item = array[index]
            if item then
                local round = atoi(item["round"])
                if not(self.m_type == 1 and round ~= 0) then
                    local rankDic = {}
                    rankDic["round"] = CC_ITOA(round)
                    table.insert(self.m_data, rankDic)
                    local rankList = item["rankList"] or {}
                    if self.m_type == 0 then
                        for _, rankValue in ipairs(rankList) do
                            table.insert(self.m_data, rankValue)
                        end
                    else
                        for _, rankValue in ipairs(rankList) do
                            rankValue["totalRank"] = "totalRank"
                            table.insert(self.m_data, rankValue)
                        end
                    end
                end
            end
        end
        
        local rankDic = {
            ["history"] = "history"
        }
        table.insert(self.m_data, rankDic)
    end
    self:refreshView()
end


function StrongestLordHistoryView:getTopHistoryData(data)
    self.m_data = {}
    local params = dictToLuaTable(data)
    if params then
        local array = params["list"] or {}
        for index, value in ipairs(array) do
            local item = value
            if item then
                local rankDic = {}
                rankDic["time"] = item["time"]
                table.insert(self.m_data, rankDic)
                local rankList = item["rankList"] or {}
                for _, rankValue in ipairs(rankList) do
                    rankValue["totalRank"] = "totalRank"
                    table.insert(self.m_data, rankValue)
                end
            end
        end
    end
    self:refreshView()
end

function StrongestLordHistoryView:refreshView()
    if self.m_data and (#self.m_data > 0) then
        self.ui.m_tip:setString("")
    elseif self.m_type == 0 or self.m_type == 1 then
        self.ui.m_tip:setString(_lang("105834"))
    elseif self.m_type == 2 or self.m_type == 3 then
        self.ui.m_tip:setString(_lang("133089"))
    end
    self.m_tabView:reloadData()
end

function StrongestLordHistoryView:tableCellSizeForIndex(table, idx)
    if idx >= #self.m_data then
        return 0, 0
    end

    local dic = self.m_data[idx+1]
    if dic and (dic["round"] or dic["time"]) then
        return 510, 88
    end

    if dic and dic["history"] then
        return 510, 100
    end

    return 510, 60
end

-- function StrongestLordHistoryView:cellSizeForTable(table)
--     return 510, 60
-- end

function StrongestLordHistoryView:tableCellAtIndex(table, idx)
    if idx >= #self.m_data then
        return nil
    end

    local cell = table:dequeueCell()
    local info = self.m_data[idx+1]
    if idx < #self.m_data then
        if cell then
            cell:setData(info)
        else
            cell = Drequire("game.WelfareIntegrate.StrongestLord.StrongestLordHistoryCell"):create(info, self.m_type)
        end
    end
    return cell
end

function StrongestLordHistoryView:numberOfCellsInTableView(table)
    return #self.m_data
end

-- function StrongestLordHistoryView:tableCellWillRecycle(table, cell)
-- end

function StrongestLordHistoryView:onCloseClick()
    PopupViewController:call("removePopupView", self)
end

return StrongestLordHistoryView
