
-- 新海域分组海王奖励展示
local SeaWarTeamRewardView = class("SeaWarTeamRewardView",
	function()
		return PopupBaseView:create()
	end
)

function SeaWarTeamRewardView:create(params)
	local view = SeaWarTeamRewardView.new()
	Drequire("game.seaWar.team.SeaWarTeamRewardView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function SeaWarTeamRewardView:initView(params)
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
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

	self.params = params
	self.type = params.type
	self.rewardStr = params.rewardStr
	self.data = {}
	self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
	if self.type == 1 then -- 海域之王奖励
		self:setSeaWarKingReward()
	else -- 海岛排名奖励
		self.ui.m_nodeTab:setVisible(true)
		self.ui.m_titleLabel:setString(getLang("80000280"))
		self.ui.m_lblDes2:setString(string.format("%s:%s", _lang("52045343"), string.upper(self.swCtrl.curGroup)))
		self.ui.m_sprBg:setPositionY(-40)
		self.ui.m_layerList:setPositionY(-40)
		self:setSeaWarCampRankReward()
	end

	self:createTableView()
	
	return true
end

function SeaWarTeamRewardView:setSeaWarKingReward()
	local strTbl = string.split(self.rewardStr, "|")
	for k, v in ipairs(strTbl) do
		local tmp = {}
		if v == "1" then
			tmp = {
				type = 2,
			}
			table.insert(self.data, tmp)
		elseif not string.isNilOrEmpty(v) and v ~= "0" then
			local itemArr = string.split(v, ";")
			local rewardData = {}
			for _, value in ipairs(itemArr) do
				if not string.isNilOrEmpty(value) then
					local vTbl = string.split(value, ",")
					local reward = {
						type = string.isNilOrEmpty(vTbl[2]) and 7 or vTbl[2],
						value = {
							id = vTbl[1],
							num = 0
						}
					}
					table.insert(rewardData, reward)
				end
			end
			tmp = {
				type = 1,
				title = k==1 and "80000234" or "80000235",
				reward = rewardData
			}
			table.insert(self.data, tmp)
		end
	end
end

function SeaWarTeamRewardView:setSeaWarCampRankReward()
	local rewardStr = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "sa_contest_reward_ksvks_camp", "k1")
	local strTbl = string.split(rewardStr, "|")
	for k, v in ipairs(strTbl) do
		local teamArr = string.split(v, ";")
		if teamArr[1] == self.swCtrl.curGroup then
			for key=3, #teamArr do
				local itemArr = string.split(teamArr[key], ",")
				local tmp = {
					type = 3,
					rank = key-2,
					reward = itemArr[2],
				}
				table.insert(self.data, tmp)
			end
			break
		end
	end
end

function SeaWarTeamRewardView:createTableView()
    self.tableView = cc.TableView:create(self.ui.m_layerList:getContentSize())
    self.tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.tableView:setDelegate()
    self.tableView:registerScriptHandler(function(table, idx) return self:cellSizeForTable(table, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.tableView:registerScriptHandler(function(table, idx) return self:tableCellAtIndex(table, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.tableView:registerScriptHandler(function(table) return self:numberOfCellsInTableView(table) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_layerList:addChild(self.tableView)

	self.tableView:reloadData()
end

function SeaWarTeamRewardView:cellSizeForTable(table, idx)
	idx = idx + 1
	if (idx > #self.data) then
		return 0, 0
	end
	local tid = self.data[idx]
	if tid.type == 1 then
		return 530, 140
	elseif tid.type == 3 then
		return 530, 160
	else
		return 530, 205
	end
end

function SeaWarTeamRewardView:tableCellAtIndex(table, idx)
	idx = idx + 1
	if (idx > #self.data) then
		return nil
	end

	local cell = table:dequeueCell()
	local tid = self.data[idx]
	if cell then
		cell:refreshCell(tid, idx)
	else
		cell = Drequire("game.seaWar.team.SeaWarTeamRewardCell"):create(tid, idx)
	end

	return cell
end

function SeaWarTeamRewardView:numberOfCellsInTableView(table)
	return #self.data
end

function SeaWarTeamRewardView:onEnter( )
	
end

function SeaWarTeamRewardView:onExit( )
	
end

function SeaWarTeamRewardView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function SeaWarTeamRewardView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function SeaWarTeamRewardView:onCloseButtonClick()
	self:call("closeSelf")
end

return SeaWarTeamRewardView