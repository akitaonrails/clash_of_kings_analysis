-- @Author:fenghaibin 
-- @Date: 2020-04-15
-- @Description: 命运之子 占卜记录页
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local DestinyChildRecordView = class("DestinyChildRecordView", PopupBaseView)

function DestinyChildRecordView:create()
	local view = DestinyChildRecordView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"DestinyChildRecordView.ccbi",0,nil,true,
    	{"onCloseButtonClick"})
    view.ctl = require("game.WelfareIntegrate.DestinyChild.DestinyChildMgr").getInstance()
	if view:initView() then 
    	return view 
    end
end

function DestinyChildRecordView:onEnter()
	self.ctl:getRecordInfoEvent():add(self.refreshData,self)
end

function DestinyChildRecordView:onExit()
	self.ctl:getRecordInfoEvent():remove(self.refreshData,self)
end

function DestinyChildRecordView:initView()
	self:registerTouchFuncs()
	self.ui.m_tittleTxt:setString(getLang("9800250"))
	self:initTableView()
	self.ctl:reqHistoryRecord()
	-- self:refreshData()
	return true
end

function DestinyChildRecordView:refreshData(tbl)
	self.m_data = tbl
	-- utils.dump(tbl,"DestinyChildRecordView:refreshData~~~")
	if table.isNilOrEmpty(self.m_data) then
		return 
	end
	self:parseData(self.m_data)
	
	self:setTableViewDataSource("m_contentTable", self.recordList)
end

function DestinyChildRecordView:parseData(data)
	if string.isNilOrEmpty(data.wheelTimeStr) or not data.startTime then
		local date = os.date("!%Y-%m-%d",getWorldTime())
		self.recordList = { {  dialog = date, roundArray ={} } }
		return
	end

	local wheelTimeTbl = string.split(data.wheelTimeStr, ";")
	local startTime = GlobalDataCtr.changeTime(data.startTime / 1000)
	-- local firstDayNum = data.firstDayNum
	local curWheelNum = tonumber(data.wheelNum)
	self.recordList = {}

	local realWheelNum = 0
	local dayWheelTime = utils.trimTimeStampToZero(startTime)
	-- cclog("dayWheelTime=%s",dayWheelTime)
	local dayDayWheelIndex = 1
	while dayWheelTime < getWorldTime() do
		if dayWheelTime >= startTime then
			local record = {}
			local date = os.date("!%Y-%m-%d", dayWheelTime)
			record.daytime = dayWheelTime
			record.dialog = date
			record.roundArray = {}
			local tempWheelIndex = 1
			for i = dayDayWheelIndex, #wheelTimeTbl do
				local tempWheelTime = dayWheelTime + wheelTimeTbl[i] * 3600
				-- cclog("getWorldTime() = %s ,dayWheelTime=%s, tempWheelTime=%s",getWorldTime(),dayWheelTime,tempWheelTime)
				-- cclog("curWheelNum =%s , realWheelNum=%s",curWheelNum,realWheelNum)
				if getWorldTime() > tempWheelTime and curWheelNum >= realWheelNum then
					local roundData = {}
					roundData.round = tempWheelIndex
					tempWheelIndex = tempWheelIndex + 1

					local strRealWheelNum = tostring(realWheelNum)
					local luckCodeData = data.luckyCodeObject[strRealWheelNum]
					if luckCodeData and curWheelNum > realWheelNum then
						roundData.keyStr = luckCodeData:gsub(";","、")
					end

					local recordData = table.find(data.recordArray, function(cur)
						return cur.wheelNum == strRealWheelNum
					end)
					roundData.isbuy = "0"
					if not table.isNilOrEmpty(recordData) then
						local orderId = recordData.orderId and tonumber(recordData.orderId) or -1
						if orderId > 0 then
							roundData.isbuy = "1"
							roundData.onlyCode = recordData.onlyCode
							local rewardTime = recordData.rewardTime and tonumber(recordData.rewardTime) or 0 
							if curWheelNum == realWheelNum then
								roundData.winRwd = "0"
							elseif rewardTime > 0 then
								roundData.winRwd = "1"
							else
								roundData.winRwd = "-1"
							end
						end
					end
					table.insert(record.roundArray, roundData) 
					realWheelNum = realWheelNum + 1
				end
			end
			table.sort(record.roundArray, function(a,b)
				return a.round > b.round
			end)
			table.insert(self.recordList, record)

			dayDayWheelIndex = 1
			dayWheelTime = utils.trimTimeStampToZero(dayWheelTime) + 86400
		else
			local tempTime = 0
			local tempWheelIndex = 1
			for i = dayDayWheelIndex, #wheelTimeTbl do
				if tempTime < startTime then
					tempTime = dayWheelTime + wheelTimeTbl[i] * 3600
					tempWheelIndex = i
				end
			end
			if tempTime >= startTime then
				dayWheelTime = tempTime
				dayDayWheelIndex = tempWheelIndex
			else
				dayWheelTime = utils.trimTimeStampToZero(startTime) + 86400
				dayDayWheelIndex = 1
			end
			-- cclog("dayWheelTime=%s, startTime=%s dayDayWheelIndex=%s", dayWheelTime, startTime, dayDayWheelIndex)
		end
	end
	table.sort(self.recordList, function(a,b)
		return a.daytime and b.daytime and a.daytime > b.daytime or false
	end)
	-- utils.dump(self.recordList, "parseData self.recordList")
end

function DestinyChildRecordView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.WelfareIntegrate.DestinyChild.DestinyChildRecordCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		10, "DestinyChildRecordCell")

	local tv = tolua.cast(self.ui.m_contentTable, "cc.TableView")
	tv:registerScriptHandler(function(tab, idx) 
		return self:tableCellAtIndex(view, idx) end, 
		cc.TABLECELL_SIZE_AT_INDEX)  
end

function DestinyChildRecordView:setTableViewDataSource(tvName, data)
	-- utils.dump(data,"setTableViewDataSource")
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function DestinyChildRecordView:cellSizeForTable(tab, idx)
    local index = idx + 1
	local width, height = 552, 40
	local excData = self.recordList[index]
	for k,v in ipairs(excData.roundArray) do
		if not string.isNilOrEmpty( v.keyStr ) then
			height = height + 100
		end
		if v.isbuy == "1" then
			height = height + 110
		end
	end

	if height == 40 then
		height = height + 65
	end
    return width, height
end

function DestinyChildRecordView:tableCellAtIndex(tab, idx)
    local index = idx + 1
    local rwdData = self.recordList[index]
    local width, height = self:cellSizeForTable(tab, idx)
    local cellClass = Drequire("game.WelfareIntegrate.DestinyChild.DestinyChildRecordCell")

    local cell = cellClass:create(idx,{width=width, height=height})
    cell:refreshCell(rwdData, idx)
    return cell
end

function DestinyChildRecordView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function DestinyChildRecordView:onCloseButtonClick()
	self:closeSelf()
end

function DestinyChildRecordView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bg, x, y) then
        self.touchType = 1
    end
    return true
end

function DestinyChildRecordView:onTouchMoved(x, y)
end

function DestinyChildRecordView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bg, x, y)==false then
        self:closeSelf()
    end
end

return DestinyChildRecordView