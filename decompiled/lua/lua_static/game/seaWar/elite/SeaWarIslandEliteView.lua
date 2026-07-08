-- 新海域 海岛精英主界面
local SeaWarIslandEliteView = class( "SeaWarIslandEliteView", 
	function() return PopupBaseView:create() end)

function SeaWarIslandEliteView:create()
	CCLoadSprite:call("loadDynamicResourceByName", "SeaWar1_face")
	local view = SeaWarIslandEliteView.new()
	Drequire("game.seaWar.elite.SeaWarIslandEliteView_ui"):create(view, 1)
	view:initView()
	return view
end

function SeaWarIslandEliteView:initView()
	CCLoadSprite:call("doResourceByCommonIndex", 1, true)
	CCLoadSprite:call("doResourceByCommonIndex", 2, true)
	self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
	self:setDataConfig()
	self:createTableView()
end

function SeaWarIslandEliteView:setDataConfig()
	self.showData = {}
	self.funData = {}

	local funMemList = function ()
		if self.swCtrl:isInSpecialState("ksvsks_prepare") then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000277"))
			return
		end
		local view = Drequire("game.seaWar.elite.SeaWarIslandEliteApplyView"):create()
		PopupViewController:addPopupInView(view)
	end

	local funApply = function ()
		self.swCtrl:reqApplyCamp()
	end

	local funExit = function ()
		local function doExit(  )
			self.swCtrl:reqExitCamp()
		end
	
		YesNoDialog:call("show", getLang("80000205"), cc.CallFunc:create(doExit))
	end

	self.dataConfig = {
		["1"] = {{title="173225", icon="allianceMember.png", posX=320, fun=funMemList, canOp=true}}, -- 岛主
		["2"] = {{title="682038", icon="icon_alliance_quit.png", posX=320, fun=funExit, canOp=false}}, -- 已加入
		["3"] = {{title="115019", icon="icon_al_applymessage.png", posX=320, fun=funApply, canOp=false}}, -- 未申请
		["4"] = {{title="80000180", icon="icon_al_applymessage.png", posX=320, fun=nil, canOp=false}}, -- 已申请
	}

	self.showType = {
		{640, 70},
		{640, 220},
	}
end

function SeaWarIslandEliteView:onClickBtnFun(pSender, event)
	local tag = pSender:getTag()
	if self.funData[tag] and self.funData[tag].fun then
		if not self.swCtrl:isEliteCanOp() and not self.funData[tag].canOp then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000202"))
			return
		end
		self.funData[tag].fun()
	end
end

function SeaWarIslandEliteView:createTableView()
	local viewSize = self.ui.m_nodeList:getContentSize()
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
    self.ui.m_nodeList:addChild(self.m_tabView)
end

function SeaWarIslandEliteView:refreshView(data)
	if table.isNilOrEmpty(data) then
		return
	end

	self.passList = {}
	self.ownAuth = 0 -- 初始未申请状态
	self.eliteMax = atoi(data.eliteMax)
	self.myauth = atoi(data.myauth)
	for k, v in ipairs(data.passList or {}) do
		if v.uid == utils.getSelfUid() then
			self.ownAuth = atoi(v.auth)
		end
		if v.auth and not self.passList[v.auth] then
			self.passList[v.auth] = {}
		end
		table.insert(self.passList[v.auth], v)
	end

	local index = self.swCtrl:getArrIndexByAuth(self.ownAuth, self.myauth)
	self.funData = self.dataConfig[tostring(index)] or {}
	for k, v in ipairs(self.funData) do
		if table.isNilOrEmpty(v) then
			self.ui["m_node" .. k]:setVisible(false)
		else
			self.ui["m_node" .. k]:setVisible(true)
			self.ui["m_node" .. k]:setPositionX(v.posX)
			local sf = utils.getSafeSpriteFrame(v.icon,"blankFrame.png")
			self.ui["m_sprFun" .. k]:setSpriteFrame(sf)
			self.ui["m_nameText" .. k]:setString(getLang(v.title))
		end
	end

	self:refreshTable()
end

function SeaWarIslandEliteView:refreshTable()
	self.showData = {}
	local mainTitle = {
		{auth=4, title = "80000080", maxNum=1, rIcon="Alliance_R3.png"},
		{auth=3, title = "80000081", maxNum=self.eliteMax, rIcon="Alliance_R2.png"},
		{auth=2, title = "80000082", rIcon="Alliance_R1.png"},
	}
	local cellNum = 5
	local rTitle = ""
	local tmpData = {}
	for k,v in pairs(mainTitle) do
		rTitle = v.title
		local cellOpen = self.showTitle == rTitle
		tmpData = {}
		local authData = self.passList[tostring(v.auth)] or {}
		local insertData1 = {type=1, title=rTitle, open=cellOpen, maxNum=v.maxNum, nowNum=#authData, rIcon=v.rIcon}
		table.insert(self.showData, insertData1)
		if cellOpen then
			if not table.isNilOrEmpty(authData) then
				table.sort(authData, function (a, b)
					return atoi(a.u_info.power) > atoi(b.u_info.power)
				end)
				for key, value in ipairs(authData) do
					value.ownAuth = self.ownAuth
					value.nowAuth = v.auth
					if key % cellNum == 0 then
						table.insert(tmpData, value)
						local insertData2 = {type=2, data=clone(tmpData)}
						table.insert(self.showData, insertData2)
						tmpData = {}
					else
						table.insert(tmpData, value)
						if key == #authData then
							local insertData2 = {type=2, data=clone(tmpData)}
							table.insert(self.showData, insertData2)
							tmpData = {}
						end
					end
				end
			end
		end
	end

	self.m_tabView:reloadData()
end

function SeaWarIslandEliteView:onEnter()
	gNotifierCenter:listen("MsgUpdateSeaWarCampPassList", self.refreshView, self)
	self.swCtrl:reqCampPassList()
end

function SeaWarIslandEliteView:onExit()
	gNotifierCenter:ignoreScope(self)
end

function SeaWarIslandEliteView:onClickBtnTip()
	local params = {}
    params.title = getLang("102271")
    params.info = getLang("80000085") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function SeaWarIslandEliteView:cellSizeForTable(tab, idx)
    if self.showData[idx + 1] then
		local type = self.showData[idx + 1].type
		
		local width, height = unpack(self.showType[type] or {0, 0})
		return width, height
    end
    return 0, 0
end

function SeaWarIslandEliteView:numberOfCellsInTableView(tab)
    return #self.showData
end

function SeaWarIslandEliteView:tableCellAtIndex(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.seaWar.elite.SeaWarIslandEliteCell"):create()
    end
    cell:refreshCell(self.showData[idx + 1], idx)
    return cell
end

function SeaWarIslandEliteView:tableCellTouched(tab, cell)
	if cell.data.type == 1 then
		if cell.data.open == true then
			self.showTitle = ""
		else 
			self.showTitle = cell.data.title
		end
		self:refreshTable()
	end
end

return SeaWarIslandEliteView