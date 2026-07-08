--[[ 
	神秘海域-分组信息界面
    @author: Awen
 ]]
local SW_TeamView = class( "SW_TeamView", function() return cc.Node:create() end)

local showType = {
	{640, 55},
	{640, 90},
	{640, 55},
	{640, 74},
}

local mainTitle = {
	"80000173", -- 战场lvl:S
	"80000174", -- 战场lvl:A
	"80000175", -- 战场lvl:B
	"80000176", -- 战场lvl:C
	"80000177", -- 战场lvl:D
	"80000181", -- 战场lvl:E
}

local goodsShow = {
	"36006802;1|200066;80|214245;20|213500;50", 
	"200066;100|214245;20|213500;50|211086;50", 
	"200066;120|214245;20|213500;50|211086;50", 
	"200066;150|214245;20|213500;50|211086;50", 
	"200066;180|214245;20|213500;50|211086;50", 
	"200066;180|214245;20|213500;50|211086;50", 
}

local subTitle = {
	"80000034", -- 东部海岛
	"80000035", -- 东南海岛
	"80000036", -- 南部海岛
	"80000037", -- 西南海岛
	"80000038", -- 西部海岛
	"80000039", -- 西北海岛
	"80000040", -- 北部海岛
	"80000041", -- 东北海岛
}

local groupTag = {
	"s", "a", "b", "c", "d", "e"
}

function SW_TeamView:create(params)
	CCLoadSprite:call("loadDynamicResourceByName", "SeaWar1_face")
	local view = SW_TeamView.new()
	view:initView(params)
	return view
end

function SW_TeamView:initView(params)
	CCLoadSprite:call("doResourceByCommonIndex", 208, true)
	self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
	self.m_nodeList = params.parent
	self.showTitle = ""
	self.curGroup = params.curGroup or self.swCtrl.curGroup
	goodsShow = self.swCtrl:getGroupRewardTable()
	self:createTableView()
	self:refreshAllView()
end

function SW_TeamView:createTableView()
	self.showData = {}
	local viewSize = self.m_nodeList:getContentSize()
	local cellSizeForTable = function(tab, idx) return self:cellSizeForTable(tab, idx) end
    local tableCellAtIndex = function(tab, idx) return self:tableCellAtIndex(tab, idx) end
    local tableCellTouched = function(tab, cell) self:tableCellTouched(tab, cell) end
    local numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    
    self.m_tabView = cc.TableView:create(viewSize)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tabView:registerScriptHandler(tableCellTouched, cc.TABLECELL_TOUCHED)
    self.m_nodeList:addChild(self.m_tabView)
end

function SW_TeamView:refreshAllView()
	self.curGroup = self.swCtrl.curGroup
	self.showData = {}
	local selfServerId = utils.getSelfServerId()
	for k, v in ipairs(mainTitle) do
		local curGroup = groupTag[k]
		local groupInfo = self.swCtrl.allGroup[curGroup]
		if not table.isNilOrEmpty(groupInfo) then
			local cellTitle1 = getLang(v)
			local cellOpen1 = self.showTitle1==cellTitle1
			local isCurGroup = self.curGroup == curGroup
			local insertData1 = {type=1, title=cellTitle1, open=cellOpen1, isCurGroup=isCurGroup}
			table.insert(self.showData, insertData1)
			if cellOpen1 then
				local goodsArr = string.split(goodsShow[k], "|")
				local kingReward = self.swCtrl.seaKingReward[k]
				local rewardData = {}
				for k, v in ipairs(goodsArr) do
					local itemArr = string.split(v, ";")
					local reward = {
						type = 7,
						value = {
							id = atoi(itemArr[1]),
							num = atoi(itemArr[2])
						}
					}
					table.insert(rewardData, reward)
				end
				local insertData2 = {type=2, rewardData=rewardData, kingReward=kingReward}
				table.insert(self.showData, insertData2)
	
				
				for key, value in ipairs(subTitle) do
					local cellTitle2 = getLang(value)
					local cellOpen2 = self.showTitle2==cellTitle2
					local oneCellInfo = groupInfo and groupInfo[tostring(key-1)] or nil
					
					local curData = table.find(oneCellInfo, function(cur)
						return atoi(cur.sid) == selfServerId
					end)
					local isCurCell = not table.isNilOrEmpty(curData)
	
					local insertData3 = {type=3, title=cellTitle2, nowMainTitle=cellTitle1, curGroup=curGroup,open=cellOpen2, isCurCell=isCurCell}
					table.insert(self.showData, insertData3)
					
					if cellOpen2 and oneCellInfo then
						table.sort(oneCellInfo, function (a, b)
							return atoi(a.lpos) < atoi(b.lpos)
						end)
						for k1=1, #oneCellInfo, 2 do
							local data1 = clone(oneCellInfo[k1])
							local data2 = clone(oneCellInfo[k1+1])
							if data1 then
								data1.pos = key - 1
								data1.groupStr = curGroup
							end
			
							if data2 then
								data2.pos = key - 1
								data2.groupStr = curGroup
							end
							local memData = {data1, data2}
							local insertData4 = {type=4, memData=memData}
							table.insert(self.showData, insertData4)
						end
					end
				end
			end
		end
	end
	self.m_tabView:reloadData()
end

-- function SW_TeamView:onClickBtnDonate(pSender, event)
-- 	if self.swCtrl.curSub2 ~= "match" then
--         CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000222"))
--         return
--     end
-- 	local view = Drequire("game.seaWar.donate.SeaWarDonateView"):create()
--     PopupViewController:addPopupInView(view)
-- end

function SW_TeamView:onEnter()
	registerScriptObserver(self, self.refreshAllView, "MsgUpdateSW_MainView")
end

function SW_TeamView:onExit()
	unregisterScriptObserver(self, "MsgUpdateSW_MainView")
end

function SW_TeamView:cellSizeForTable(tab, idx)
    if self.showData[idx + 1] then
		local type = self.showData[idx + 1].type
		
		local width, height = unpack(showType[type] or {0, 0})
		return width, height
    end
    return 0, 0
end

function SW_TeamView:numberOfCellsInTableView(tab)
    return #self.showData
end

function SW_TeamView:tableCellAtIndex(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.seaWar.SW_TeamCell"):create()
    end
    cell:refreshCell(self.showData[idx + 1], idx)
    return cell
end

function SW_TeamView:tableCellTouched(tab, cell)
	if cell.data.type == 1 then
		if cell.data.open == true then
			self.showTitle1 = ""
			self.showTitle2 = ""
		else 
			self.showTitle1 = cell.data.title
			self.showTitle2 = ""
		end
		self:refreshAllView()
	elseif cell.data.type == 3 then
		if cell.data.open == true then
			self.showTitle2 = ""
		else
			self.showTitle2 = cell.data.title
		end
		self:refreshAllView()
	end
end

return SW_TeamView