-- @Author: tangwen
-- @Desc:   钻石拼多多 主界面
-- @Note:   None
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LibaoGroupBuyView = class("LibaoGroupBuyView", PopupBaseView)

local PageNum = 3

local StuatusWeight = {
	['0'] = 1000,
	['1'] = 10,
	['2'] = 100
}

function LibaoGroupBuyView:ctor()
	CCLoadSprite:call("loadDynamicResourceByName",self:getMgrIns():getDynRes())
	-- require("game.LiBao.GroupBuy.LibaoGroupBuyMgr").Drequire()
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"LibaoGroupBuyView.ccbi",0,viewSize,true,
    	{"onRefreshClick","onClickBtnTip"})
    self:initView()
end

function LibaoGroupBuyView:onEnter()
	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(getLang("9900327"))
end

function LibaoGroupBuyView:onCleanup()
	self:getMgrIns():getGroupEvent():remove(self.onGroupResp,self)
	-- self:getMgrIns():getInfoEvent():remove(self.onInfoResp,self)
end

function LibaoGroupBuyView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function LibaoGroupBuyView:initView()
	self.m_contents = {}
	self.m_tableViewRootArr = {}
	self.m_joinComps = {}
	self.m_nextReqActTag = 1

	self.m_condiFunc = utils.getExtendClass('conditionFunc',true):create({false})
    self:addChild(self.m_condiFunc)

	local staticTextArr = {
		{self.ui.m_groupTittle,"9900331"},
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2]))
	end

	local buttonTextArr = {
		{self.ui.m_refreshButton,"104932"},
	}

	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end

	for i=1,PageNum do
		table.insert(self.m_tableViewRootArr,self.ui[string.format("m_tbl%sRoot",i)])
	end
	self:initTableView()

	self:setSwitch()

	self:getMgrIns():getGroupEvent():add(self.onGroupResp,self)
	self.ui.m_refreshButton:setVisible(false)
	-- self:getMgrIns():getInfoEvent():add(self.onInfoResp,self)

	-- self:getMgrIns():requestInfo()
	-- self:getMgrIns():requestGroup()
	local diamondCurrency = utils.getExtendClass('diamondCurrency',true):create(self:getMgrIns():getDiamondChangeEvent())
	self.ui.m_currencyNode:addChild(diamondCurrency)
end

function LibaoGroupBuyView:onGroupResp( tbl )
	self.m_condiFunc:setConditionSlot(1)
	self.m_data = tbl

	self.ui.m_refreshButton:setVisible(true)

	local r = {{},{},{}}
	local mgrIns = self:getMgrIns()
	local self_uuid = mgrIns:getSelfUid()
	-- 可加入的团
	local avalible_group = table.findAll(tbl.groupArray,function ( cur )
		return cur.status == '0'
	end)

	-- 已经成团
	local success_group = table.findAll(tbl.groupArray,function ( cur )
		return cur.status == '2'
	end)

	
	local self_joins = {}
	self.m_had_joins = self_joins
	for i,v in ipairs(tbl.groupArray) do
		if v.status ~= '1' then
			local idx = mgrIns:itemId2idx(v.itemId)
			if string.find( v.memberIds,self_uuid ) and mgrIns:isSelfJoinThisGroup(v.itemId) then
				self_joins[idx] = v
			end
			table.insertWithSort(r[idx],v,function ( f,s )
				return (#f.membersArray + StuatusWeight[f.status]) > (#s.membersArray + StuatusWeight[s.status])
			end)
		end
	end

	self:toggleRefreshToQuite(false)

	for i,v in ipairs(r) do
		local self_had_join = not not self_joins[i]
		local suc_node = self.m_joinComps[i]

		self.m_tableViewRootArr[i]:setVisible(not self_had_join)

		-- 加入了团需要显示团成功界面
		if self_had_join then
			if not suc_node then
				suc_node = self:getSuccessNode()
				self.ui.m_joinRoot:addChild(suc_node)
				self.m_joinComps[i] = suc_node
			end
			suc_node:setData(self_joins[i])
			suc_node.m_needShow = true
			self:tryShowSucc(true,i)
		else
			if suc_node then
				suc_node:setVisible(false)
				suc_node.m_needShow = false
			end
			self:setTableViewDataSource(self:getTblNameByIdx(i), r[i])
		end
	end

	local curIdx = self.m_idx
	local tmp_flag = self.m_joinComps[curIdx] and self.m_joinComps[curIdx].m_needShow
	for i,v in ipairs(self.m_tableViewRootArr) do
		v:setVisible( i == curIdx and not tmp_flag)
	end

	self:tryReqNextGroupData()
end

function LibaoGroupBuyView:isMyGroupOk( idx )
	local self_joins = self.m_had_joins
	return self_joins and self_joins[idx] and self_joins[idx].status == '2'
end

function LibaoGroupBuyView:hadTakenMyReward( had_join )
	local curData = self:getMgrIns():getCurData()
	if not table.isNilOrEmpty(curData) then
		local groupId = had_join.createTime
		local find_info = table.find(curData.memberArray,function ( cur )
			return cur.groupCreateTime == groupId
		end)

		if find_info then
			return find_info.rewardTime ~= '0'
		end
	end
end

function LibaoGroupBuyView:tryShowSucc( isShow,idx )
	local suc_node = self.m_joinComps[idx]
	if suc_node then
		local flag = false
		repeat
			if not isShow then
				break
			end

			if idx ~= self.m_idx then
				break
			end

			if not suc_node.m_needShow then
				break
			end

			suc_node:setVisible(true)
			self:toggleRefreshToQuite(true)
			flag = true
		until true

		if not flag then
			suc_node:setVisible(false)
			if idx == self.m_idx then
				self:toggleRefreshToQuite(false)
			end
		end
	else
		for k,v in pairs(self.m_joinComps) do
			v:setVisible(false)
		end
		self:toggleRefreshToQuite(false)
	end
end

function LibaoGroupBuyView:getSuccessNode(  )
	return Drequire("game.LiBao.GroupBuy.LibaoGroupSuccess"):create()
end

function LibaoGroupBuyView:onInfoResp( tbl )
	self.m_info = tbl
	self:setSwitch()
end

function LibaoGroupBuyView:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.LiBao.GroupBuy.LibaoGroupBuyMgr").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function LibaoGroupBuyView:setSwitch(  )
    local touchGroup = self.m_touchGroup
    if not touchGroup then
    	local switchR2 = self.ui.m_switchRoot
        local names = self:getMgrIns():getSwitchNames()
        local sw = self.ui.nodeccb:getContentSize().width
        local bw = sw / #names
        
        touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,size_cfg={sw,56,bw}},handler(self,self.toggleIdx))
        switchR2:addChild(touchGroup)
        self.m_touchGroup = touchGroup
    end
end

function LibaoGroupBuyView:getDataByIndex( idx )
	local res = {}
	for i=1,idx do
		table.insert(res,{})
	end
	return res
end

function LibaoGroupBuyView:getTblNameByIdx( idx )
	return "m_tbl" .. idx
end

function LibaoGroupBuyView:toggleIdx( idx )
	self.m_idx = idx
	local tmp_flag = self.m_joinComps[idx] and self.m_joinComps[idx].m_needShow
	for i,v in ipairs(self.m_tableViewRootArr) do
		v:setVisible( i == idx and not tmp_flag)
	end

	self:toggleRefreshToQuite(false)
	for i,v in pairs(self.m_joinComps) do
		self:tryShowSucc(i == idx,i)
	end
end

function LibaoGroupBuyView:initTableView()
	for i=1,PageNum do
		TableViewSmoker:createView(self.ui, 
			self:getTblNameByIdx(i), 
			"game.LiBao.GroupBuy.LibaoGroupBuyViewCell", 
			cc.SCROLLVIEW_DIRECTION_VERTICAL, 
			0, "LibaoGroupBuyViewCell")
	end
end

function LibaoGroupBuyView:setTableViewDataSource( tvName, data )
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function LibaoGroupBuyView:getSwitchNames(  )
	local all_libaos = utils.getAvalidbleLibao(3)
	local res = {}
	for _,v in ipairs(all_libaos) do
		table.insert(res,LuaController:call("getDollarString", v.dollar, v.product_id))
	end
	return res
end

function LibaoGroupBuyView:onClickBtnTip( pSender )
	-- self:getMgrIns():requestCreateGroup("22625000")
	-- self:getMgrIns():requestInfo()
	-- self:getMgrIns():requestGroup()
	-- self:getMgrIns():requestCreateGroup()

	-- self:closeSelf()
	-- local view = Drequire("game.LiBao.GroupBuy.LibaoGroupBuyLibaoView"):create()
	-- PopupViewController:addPopupInView(view)
end

function LibaoGroupBuyView:toggleRefreshToQuite( isQuit )
	self.ui.m_groupTittle:setString(isQuit and getLang('9900335') or getLang('9900331'))

	local gourp_ok = isQuit and self:isMyGroupOk(self.m_idx)
	local had_get = isQuit and gourp_ok and self:hadTakenMyReward(self.m_had_joins[self.m_idx])

	self.ui.m_refreshButton:setEnabled(true)
	self.ui.m_refreshButton.m_toQuit = nil
	-- 刷新
	local btnStr = getLang('104932')
	repeat
		-- 已领取
		if had_get then
			btnStr = getLang('140238')
			self.ui.m_refreshButton:setEnabled(false)

			local suc_node = self.m_joinComps[self.m_idx]
			if suc_node then
				suc_node:setChatEnable(false)
			end

			break
		end

		-- 领奖
		if gourp_ok then
			btnStr = getLang('107516')
			self.ui.m_refreshButton.m_toQuit = 1
			
			local suc_node = self.m_joinComps[self.m_idx]
			if suc_node then
				suc_node:setChatEnable(false)
			end

			break
		end

		-- 退团
		if isQuit then
			btnStr = getLang('9900363')
			self.ui.m_refreshButton.m_toQuit = 2
			break
		end
	until true
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_refreshButton, btnStr)
end

function LibaoGroupBuyView:onRefreshClick( pSender )
	if utils.delayClickBtn(pSender,1) then
		return
	end
	if pSender.m_toQuit == 1 then
		local had_join = self.m_had_joins[self.m_idx]
		if had_join then
			self:getMgrIns():requestReward(had_join.createTime)
		end
	elseif pSender.m_toQuit == 2 then
		local had_join = self.m_had_joins[self.m_idx]
		if had_join then
			local cb = function (  )
				self:getMgrIns():requestQuitGroup(had_join.createTime)
			end
			
			local y_view = utils.getExtendClass("cusYesNoDialog",true).create(getLang("107527"),
			getLang("9900342"),cb,{
				{order=2,title=getLang("9900363")},
				{order=1,title=getLang("9900241")}
			})
			PopupViewController:addPopupView(y_view)
		end
	else
		if utils.delayClickBtn(self,5) then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("164562"))
			return
		end
		self:tryCleanNextReqAct()
		self:getMgrIns():requestGroup()
	end
end

function LibaoGroupBuyView:toggleToItemId( itemId )
	local idx = self:getMgrIns():itemId2idx(itemId)
	if idx and self.m_touchGroup then
		self.m_touchGroup:highLight(idx)
	end
end

function LibaoGroupBuyView:tryCleanNextReqAct(  )
	if self:getActionByTag(self.m_nextReqActTag) then
		self:stopActionByTag(self.m_nextReqActTag)
	end
end

function LibaoGroupBuyView:tryReqNextGroupData(  )
	self:tryCleanNextReqAct()
	-- 当刷新完数据 隔一段随机时间 再次请求info 数据
	local tAct = cc.Sequence:create(utils.getDelayAction( self:getReqRandomIntervel(), function (  )
		self:getMgrIns():requestGroup()
	end ))

	tAct:setTag(self.m_nextReqActTag)
	self:runAction(tAct)
end

function LibaoGroupBuyView:getReqRandomIntervel(  )
	return math.random(10,20)
end

return LibaoGroupBuyView