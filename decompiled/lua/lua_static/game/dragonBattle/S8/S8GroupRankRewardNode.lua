-- 巨龙s8 排名奖励
local S8GroupRankRewardNode = class("S8GroupRankRewardNode", cc.Node)

function S8GroupRankRewardNode:create(viewSize)
    local node = S8GroupRankRewardNode.new(viewSize)
    node:initNode()    
    return node
end

function S8GroupRankRewardNode:ctor(viewSize)
    self.viewSize = viewSize
    self.championData = {} -- 冠军场数据
    self.gloryData = {} -- 荣耀场数据
    self.showData = {}
    self.xmlData = {}
    self.m_cells = {}

    self:removeScheduler()
    local view = self
    self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) view:updateStamp() end, 1, false)
end

function S8GroupRankRewardNode:initNode()
    local cellSizeForTable = function(tab, idx) return self:cellSizeForTable(tab, idx) end
    local tableCellAtIndex = function(tab, idx) return self:tableCellAtIndex(tab, idx) end
    local tableCellTouched = function(tab, cell) self:tableCellTouched(tab, cell) end
    local numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    
    self.m_tabView = cc.TableView:create(self.viewSize)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tabView:registerScriptHandler(tableCellTouched, cc.TABLECELL_TOUCHED)
    self:addChild(self.m_tabView)

    registerNodeEventHandler(self)

    local xmlData = CCCommonUtilsForLua:getGroupByKey("wa_ranks8")
    if xmlData then
        for k,v in pairs(xmlData) do
            self.xmlData[v.min_A] = v
        end
    end
end

function S8GroupRankRewardNode:requestData1()
    local cmd = Drequire("game.command.DragonBattleRankRewardCmd"):create()
    cmd:send()
end

function S8GroupRankRewardNode:requestData2()
    local cmd = Drequire("game.command.DragonBattlePlayOffRankRewardCmd"):create()
    cmd:send()
end

function S8GroupRankRewardNode:updateView1(dict)
    local tbl = dictToLuaTable(dict)
    -- dump(tbl, "S8GroupRankRewardNode:updateView1", 10)
    self.gloryData = tbl.rank or {}
    self:requestData2()
end

function S8GroupRankRewardNode:updateView2(dict)
    local tbl = dictToLuaTable(dict)
    -- dump(tbl, "S8GroupRankRewardNode:updateView2", 10)
    self.championData = tbl.rank or {}
    self.m_groupRankRewardEndTime = tbl.groupRankRewardEndTime or 0
    self.m_groupRankRewardEndTime = tonumber(self.m_groupRankRewardEndTime) / 1000
    self.m_rewardEndTime = tbl.rewardEndTime or 0
    self.m_rewardEndTime = tonumber(self.m_rewardEndTime) / 1000
    self:refreshNode()
end

function S8GroupRankRewardNode:refreshNode()
    self:removeLoadingAni()
    self.showData = {}

    local winTitile = { title1 = getLang("10200382") }
    local loseTitle = { title1 = getLang("10200461") }
    if self:checkTime(self.m_rewardEndTime) then
        loseTitle.time = self.m_rewardEndTime
    end

    if self.championData then
        table.insert(self.showData, winTitile)
        for _, value in ipairs(self.championData) do
            local title = ""
            if value.dialog then
                title = getLang(value.dialog)
            else
                if atoi(value.max) > 20000 or atoi(value.max) < 0 then
                    title = getLang("103872", value.min)
                else
                    title = getLang("9400884", value.min, value.max)
                end
            end
            
            local temp_data = { title2 = title, tag = "win", open = (self.showTitle == title and self.showTag == "win") }
            table.insert(self.showData, temp_data)
            if self:checkTime(self.m_groupRankRewardEndTime) and _ == #self.championData then
                temp_data.time = self.m_groupRankRewardEndTime
            end
            if self.showTitle == title and self.showTag == "win" then
                if not value.specialGoods_new then
                    -- value.specialGoods = "36013186;11;1;52665917;690148|36012787;15;3;690148;52665917"
                    if value.specialGoods then
                        local array = string.split(value.specialGoods, "|")
                        local temp = {}
                        for i,v in ipairs(array) do
                            local data_array = string.split(v, ";")
                            local new_data = {
                                des = getLang(data_array[4], data_array[3]),
                                des2 = getLang(data_array[5], data_array[3]),
                                type = "7",
                                value = {
                                    id = data_array[1],
                                    num = data_array[2]
                                }
                            }
                            table.insert(temp, new_data)
                        end
                        value.specialGoods_new = temp
                    end
                end
                if value.specialGoods_new then
                    for i,v in ipairs(value.specialGoods_new) do
                        table.insert(self.showData, v)
                    end
                end
                for _, reward in ipairs(value.reward or {} ) do
                    table.insert(self.showData, reward)
                end
            end
        end
    end

    if self.gloryData then
        table.insert(self.showData, loseTitle)
        for _, value in ipairs(self.gloryData) do
            local title = ""
            if self.xmlData[value.min] then
                local temp = self.xmlData[value.min]
                title = getLang(temp.name)
            else
                if atoi(value.max) > 20000 or atoi(value.max) < 0 then
                    title = getLang("103872", value.min)
                else
                    title = getLang("9400884", value.min, value.max)
                end
            end
            table.insert(self.showData, { title2 = title, tag = "lose", open = (self.showTitle == title and self.showTag == "lose") })
            if self.showTitle == title and self.showTag == "lose" then
                for _, reward in ipairs(value.reward or {} ) do
                    table.insert(self.showData, reward)
                end
            end
        end
    end
    local height = self.m_tabView:getContentSize().height
    local offset = self.m_tabView:getContentOffset()
    self.m_tabView:reloadData()
    local height2 = self.m_tabView:getContentSize().height
    offset.y = offset.y - (height2 - height)
    self.m_tabView:setContentOffset(offset)

    self:updateStamp()
end

function S8GroupRankRewardNode:updateStamp()
    if not self.m_cells then
        return
    end
	local _stamp = GlobalData:call("getTimeStamp")
    for index, value in ipairs(self.m_cells) do
        local time = value.info.time
        if time then
            time = time - _stamp
            if time >= 0 then
                value:setTimeStr(getLang("52228094", format_time(time)))
            end
        end
    end
end

function S8GroupRankRewardNode:checkTime(time)
    local _stamp = GlobalData:call("getTimeStamp")
    return time - _stamp > 0
end

function S8GroupRankRewardNode:addLoadingAni()
	self:removeLoadingAni()

	self.m_loadingIcon = CCLoadSprite:call("createSprite", "loading_1.png")
	self.m_loadingIcon:setAnchorPoint(ccp(0.5, 0.5))
	self.m_loadingIcon:setPosition(ccp(self.viewSize.width / 2, self.viewSize.height / 2))

	local rotateAction = cc.RotateTo:create(0.5, 720)
	local rotateForever = cc.RepeatForever:create(rotateAction)
	self.m_loadingIcon:runAction(rotateForever)
	self:addChild(self.m_loadingIcon, 1000000)
end

function S8GroupRankRewardNode:removeLoadingAni()
	if self.m_loadingIcon then
		self.m_loadingIcon:removeFromParent()
		self.m_loadingIcon = nil
	end
end

function S8GroupRankRewardNode:onEnter()
    registerScriptObserver(self, self.updateView1, "GroupRankRewardNode:refreshNode")
    registerScriptObserver(self, self.updateView2, "DragonBattlePlayOffRewardView:refreshView")
    self:requestData1()
    self:addLoadingAni()
end

function S8GroupRankRewardNode:onExit()
    unregisterScriptObserver(self, "GroupRankRewardNode:refreshNode")
    unregisterScriptObserver(self, "DragonBattlePlayOffRewardView:refreshView")
    self:removeScheduler()
end

function S8GroupRankRewardNode:removeScheduler()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        self.v_scheduleId = nil
    end
end

function S8GroupRankRewardNode:cellSizeForTable(tab, idx)
    if self.showData[idx + 1] then
        if self.showData[idx + 1].title1 then
            if self.showData[idx + 1].time then
                return 640, 60 + 40
            else
                return 640, 60
            end
        elseif self.showData[idx + 1].title2 then
            -- if self.showData[idx + 1].time then
            --     return 640, 67 + 40
            -- else
            --     return 640, 67
            -- end
            return 640, 67
        elseif self.showData[idx + 1].des then
            return 640, 65
        else
            return 640, 65
        end
    end

    return 0, 0
end

function S8GroupRankRewardNode:numberOfCellsInTableView(tab)
    return #self.showData
end

function S8GroupRankRewardNode:tableCellAtIndex(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.dragonBattle.DragonBattleRewardCell1"):create()
        table.insert(self.m_cells, cell)
    end
    cell:refreshCell(self.showData[idx + 1], idx)
    return cell
end

function S8GroupRankRewardNode:tableCellTouched(tab, cell)
    if cell and cell.info and cell.info.title2 then
        if cell.info.open == true then
            self.showTitle = ""
            self.showTag = ""
        else
            self.showTitle = cell.info.title2
            self.showTag = cell.info.tag
        end
        self:refreshNode()
    end
end

return S8GroupRankRewardNode

