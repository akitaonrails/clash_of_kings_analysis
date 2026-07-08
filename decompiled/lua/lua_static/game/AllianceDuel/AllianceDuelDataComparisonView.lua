-- 联盟信息对比
local AllianceDuelDataComparisonView = class("AllianceDuelDataComparisonView",
	function()
		return PopupBaseView:create()
	end
)

function AllianceDuelDataComparisonView:create(params, st)
	local view = AllianceDuelDataComparisonView.new()
	Drequire("game.AllianceDuel.AllianceDuelDataComparisonView_ui"):create(view, 1)
	if view:initView(params, st) then
		return view
	end
end

function AllianceDuelDataComparisonView:initView(params, st)
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	self.st = st -- 当前阶段时间点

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

	self:setAllianceFlagAndName(params)
	self:setTableInfo(params)

	return true
end

function AllianceDuelDataComparisonView:setAllianceFlagAndName(tbl)
	local icon1,name1 = self:getAllianceIconAndName(tbl.m_aInfo)
	local flag1 = AllianceFlagPar:call("create", icon1 .. ".png")
	flag1 = tolua.cast(flag1, "cc.Node")
	flag1:setScale(100/flag1:getContentSize().width)
	self.ui.m_nodeFlag1:addChild(flag1)
	self.ui.m_camp1:setString(name1)

	local icon2,name2 = self:getAllianceIconAndName(tbl.o_aInfo)
	local flag2 = AllianceFlagPar:call("create", icon2 .. ".png")
	flag2 = tolua.cast(flag2, "cc.Node")
	flag2:setScale(100/flag2:getContentSize().width)
	self.ui.m_nodeFlag2:addChild(flag2)
	self.ui.m_camp2:setString(name2)
end

function AllianceDuelDataComparisonView:getAllianceIconAndName(infoStr)
	local icon = "Allance_flay"
	local name = "COK_ROBBOT"
	if infoStr ~= "" then
		local tbl = utils.jsonDecode(infoStr)
		icon = tbl.icon
		name = tbl.name
	end
	if icon == "" then
		icon = "Allance_flay"
	end
	return icon,name
end

function AllianceDuelDataComparisonView:setTableInfo(tbl)
	local now = WorldController:call("getInstance"):call("getTime") / 1000
	local source_data = {
		{lnum = 0,rnum = 0,dialog = "623993",max = 24}, -- 要塞数
		{lnum = 0,rnum = 0,dialog = "623994",max = 8},-- 最大连胜
		{lnum = 0,rnum = 0,dialog = "623995",max = 48}, -- 胜场
		{lnum = 0,rnum = 0,dialog = "623996",max = 24}, -- 出战人数
		{lnum = 0,rnum = 0,dialog = "173208",max = 1000000} -- 杀敌数
	}
	local origin_data = {
		lc = 0, rc = 0, lcw = 0, rcw = 0, lw = 0, rw = 0, lr = 0, rr = 0, lk = 0, rk = 0,
	}
	local info_tbl = utils.jsonDecode(tbl.record) or {}
	
	local isGet = false
		for i=1, #info_tbl do
			local v = info_tbl[i]
			if isGet == false and self.st >= v.st then
				for k, t in pairs (v) do
					origin_data[k] = t
				end
			end
			if v.st == self.st then
				isGet = true
			end
		end
	
	-- dump(origin_data, "AllianceDuelDataComparisonView:setTableInfo1" , 10)

	if tbl.myside == "0" then -- 自己在左路
		source_data[1].lnum = origin_data.lc
		source_data[1].rnum = origin_data.rc
		source_data[2].lnum = origin_data.lcw
		source_data[2].rnum = origin_data.rcw
		source_data[3].lnum = origin_data.lw
		source_data[3].rnum = origin_data.rw
		source_data[4].lnum = origin_data.lr
		source_data[4].rnum = origin_data.rr
		source_data[5].lnum = origin_data.lk
		source_data[5].rnum = origin_data.rk
	else
		source_data[1].lnum = origin_data.rc
		source_data[1].rnum = origin_data.lc
		source_data[2].lnum = origin_data.rcw
		source_data[2].rnum = origin_data.lcw
		source_data[3].lnum = origin_data.rw
		source_data[3].rnum = origin_data.lw
		source_data[4].lnum = origin_data.rr
		source_data[4].rnum = origin_data.lr
		source_data[5].lnum = origin_data.rk
		source_data[5].rnum = origin_data.lk
	end
	self.ui:setTableViewDataSource("m_listTableView", source_data)
end

function AllianceDuelDataComparisonView:onEnter( )
	
end

function AllianceDuelDataComparisonView:onExit( )
	
end

function AllianceDuelDataComparisonView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function AllianceDuelDataComparisonView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function AllianceDuelDataComparisonView:onClickConfirm()
	self:call("closeSelf")
end

return AllianceDuelDataComparisonView