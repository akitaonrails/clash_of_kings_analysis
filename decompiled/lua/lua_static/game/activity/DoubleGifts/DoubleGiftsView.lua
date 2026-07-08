-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-03-17 17:23:33
local superClass = utils.getReqMultiRewardClass()
local DoubleGiftsView = class("DoubleGiftsView", superClass)

--[[
	notice 
]]

function DoubleGiftsView:ctor()
end
   

function DoubleGiftsView:create()
    local view = DoubleGiftsView.new()
	local winSize = GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.activity.DoubleGifts.DoubleGiftsView_ui"
	local height = GlobalDataCtr.LoadLayerByCokPayment(path,view,1,winSize,66,"m_rootNode")
    if view:initView() then return view end
end

function DoubleGiftsView:onEnter()

	UIComponent:call("showPopupView", 1)

	registerScriptObserver(self, self.removeWaitInterface, MSG_REFREASH_TOOL_DATA)

	registerScriptObserver(self, self.onPaymentBack, PAYMENT_COMMAND_RETURN)

	self.m_mgrIns:getInfoEvent():add(self.onInfoResp,self)


	self.m_mgrIns:requestInfo()
end

function DoubleGiftsView:onCleanup( ... )
	if not self.m_cleanUse then
		self.m_cleanUse = true

		if not table.isNilOrEmpty(self.m_fudaiArr) then
			for k,v in pairs(self.m_fudaiArr) do
				v:getFinalSelectEvent():remove(self.onSelectOk,self)
			end
		end
	end
end

function DoubleGiftsView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function DoubleGiftsView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)

	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
  	self.m_mgrIns:getInfoEvent():remove(self.onInfoResp,self)
end

function DoubleGiftsView:onPaymentBack(  )
	self:runAction(utils.getDelayAction(0.5,function (  )
		self.m_mgrIns:requestInfo()
	end))
end

function DoubleGiftsView:initView()
	self.m_mgrIns = DataController.DoubleGiftMgrInst
	local staticTextArr = {
		{self.ui.m_titleTxt,"9461012"},
		{self.ui.m_alwaysTxt,"9461013"},
		{self.ui.m_leftcount,"default"},
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2],v[3]))
	end

	local imageArr = {
		{self.ui.m_adpic,"doublegift_add001.png","activity_ad_beiyong.png"},
		{self.ui.m_fudaipic,"icon_fudai01_white.png","MonsterAttack_4.png"},
	}
	for _,v in ipairs(imageArr) do
		local picFrame = CCLoadSprite:call("getSF", v[2]) or CCLoadSprite:call("getSF", v[3])
		if picFrame then
			v[1]:setSpriteFrame(picFrame)
		end
	end

	-- self.m_scroll1 = tolua.cast(self.ui.m_scroll1, "cc.ScrollView")
	-- self.m_scroll1:setVisible(false)
	
	self.m_rewardsMap = {}
	self.m_alwaysGetMap = {}

	self:setBottomBtnTittle(nil)

	-- local tt = Drequire("utils.multiSelectItem"):create('123')
	-- self:addChild(tt)

	-- tt:setPosition(cc.p(1,1))

	-- local ts = utils.getSafeSprite("icon_kuang.png","icon_kuang.png")
	-- tt:addChild(ts)
	utils.attachBackFrom(self,"57415")
    return true
end

function DoubleGiftsView:getDollarStr( gold_id )
    assert(not string.isNilOrEmpty(gold_id))
    return LuaController:call("getDollarString", "", gold_id)
end

function DoubleGiftsView:toggleIdx( idx )
	self.m_curIdx = idx


	self:setAlwaysGet(idx)
	if self.m_doubleGifts and self.m_doubleGifts[idx] then
		self:setLeftCount(self.m_doubleGifts[idx])
		self:setFudai(self.m_doubleGifts[idx],idx)
	end
end

function DoubleGiftsView:setReward(  )
end

function DoubleGiftsView:onInfoResp( res )
	local doubleGifts = res.doubleGifts
	if not doubleGifts then
		return
	end

	self.m_doubleGifts = doubleGifts
	
	self:setSwitch(doubleGifts)

	local rewards = {}
	for _,v in ipairs(res.doubleGifts) do
		table.insert(rewards,v.reward)
	end

	self:startReqIds(rewards)
	self:setLeftCount(doubleGifts[self.m_curIdx])
	self:setFudai(doubleGifts[self.m_curIdx],self.m_curIdx)
end

function DoubleGiftsView:onSelectOk( ids,reward_id )
	self.m_prepareFuDai = self.m_prepareFuDai or {}
	self.m_prepareFuDai[reward_id] = ids
end

--[[
	检查一个福袋里的所有物品是否都打上勾
]]
function DoubleGiftsView:checkFuDaiSelect( fudaiId )
	return self.m_prepareFuDai and (not not self.m_prepareFuDai[fudaiId]) or false
end

function DoubleGiftsView:ownFudaiItem( itemId )
	local itemInfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
	assert(itemInfo,"no tool info for "..itemId)

	local own_num = itemInfo:call("getCNT")
	return own_num > 0,own_num
end

function DoubleGiftsView:getFudaiViewHeight(  )
	if self.m_fudaiHeight then
		return self.m_fudaiHeight
	end

	local n1 = self.ui.m_pickRoot
	local n2 = self.ui.m_bottomFlag
	local n2x,n2y = n2:getPosition()
	local n2_wp = n2:getParent():convertToWorldSpace(cc.p(n2x,n2y))
	local n2_np = n1:getParent():convertToNodeSpace(n2_wp)
	local h = n1:getPositionY() - n2_np.y
	self.m_fudaiHeight = h
	return self.m_fudaiHeight
end

function DoubleGiftsView:setFudai( doubleGifts,idx )
	--[[
	]]
	local fudaiId = doubleGifts.itemId
	self.m_curFudaiId = fudaiId
	self.m_fudaiArr = self.m_fudaiArr or {}
	local fudaiNode = self.m_fudaiArr[idx]
	if not fudaiNode then
		fudaiNode = Drequire("utils.multiSelectItem"):create(fudaiId,cc.size(640,self:getFudaiViewHeight()),
			{cc.p(0,0),cc.p(110,110),5,cc.size(96,96),
	{cc.c3b(255, 255, 255),22}})
		self.ui.m_pickRoot:addChild(fudaiNode)
		self.m_fudaiArr[idx] = fudaiNode

		fudaiNode:getFinalSelectEvent():add(self.onSelectOk,self)
	end

	self:checkOwnFudai(fudaiId,fudaiNode)

	for i=1,#self.m_doubleGifts do
		local t = self.m_fudaiArr[i]
		if t then
			t:setVisible( i == idx )
		end
	end

	-- for k,v in pairs(self.m_fudaiArr) do
	--	cclog("setFudai %s",v:getItemId())
	-- end

	self.ui.m_pickAlt:setString(getLang("9461015",fudaiNode:getMaxSelect()))

	local icon = CCCommonUtilsForLua:call("getIcon", tostring(fudaiId))
    local picFrame = CCLoadSprite:call("getSF", icon)
    if picFrame then
        self.ui.m_fudaipic:setSpriteFrame(picFrame)
    end

end


--[[
	检查是否拥有福袋,并顺带更新底部按钮状态
]]
function DoubleGiftsView:checkOwnFudai( fudaiId,fudaiNode )
	if not fudaiNode then
		for k,v in pairs(self.m_fudaiArr) do
			if v:getItemId() == fudaiId then
				fudaiNode = v
				break
			end
		end
	end

	local own_flag,own_num = self:ownFudaiItem(fudaiId)
	fudaiNode:setSelectEnabled(own_flag)

	-- {self.ui.m_myfudai,"9461014",2},
	self.ui.m_myfudai:setString(getLang("9461014",own_num))

	local title_type = own_flag and "reward" or "charge"
	self:setBottomBtnTittle(title_type)
end

function DoubleGiftsView:setBottomBtnTittle( title_type )
	if not title_type then
		self.ui.m_bottomBtn3:setVisible(false)
		return
	end
	self.m_cur_title = title_type
	local ts = title_type == "charge" and getLang("101101") or getLang("107516")
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_bottomBtn3, ts)
	self.ui.m_bottomBtn3:setVisible(true)
end

function DoubleGiftsView:setSwitch( doubleGifts )
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local gift_num = #doubleGifts
		local names = {}
		for i,v in ipairs(doubleGifts) do
			table.insert(names,self:getDollarStr(v.productId))
		end

		local all_libao = self.m_mgrIns:getSpecificLibao()
		local sw = self.ui.nodeccb:getContentSize().width
		local bw
		if gift_num <= 4 then
			bw = sw / gift_num
		else
			bw = sw / (4.5)
		end
		
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,size_cfg={sw,56,bw}},handler(self,self.toggleIdx))
		self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
	end
end

function DoubleGiftsView:setLeftCount( giftInfo )
	if giftInfo then
		local lt = tonumber(giftInfo.maxProcess or "0") - tonumber(giftInfo.process or "0")
		self.ui.m_leftcount:setString(getLang("9461016",lt))
	end
	self.ui.m_leftcount:setVisible(not not giftInfo)
	self:adaptBottomBtn()
end

function DoubleGiftsView:insertFuDai( rewardInfo )
	-- local res = {type="7",value={id="36000059",num="1"}}
	-- table.insert(rewardInfo,res)
end

function DoubleGiftsView:onGetRewardDetailBack( data )
	-- dump(data," DoubleGiftsView:onGetRewardDetailBack( data )")
	data = clone(data)
	for i,v in ipairs(data) do
		-- dump(v.data,"DoubleGiftsView:onGet data " .. i)
		self:insertFuDai(v.data)
		self.m_rewardsMap[v.id] = v.data
	end

	self:setAlwaysGet(self.m_curIdx)
	
end

function DoubleGiftsView:getAlwaysGetByIdx( idx,get_info )
	local id = self.m_doubleGifts and self.m_doubleGifts[idx].reward
	if get_info then
		return self.m_rewardsMap and self.m_rewardsMap[id]
	end
	return id
end

function DoubleGiftsView:setAlwaysGet( idx )
	local alwaysPosCfg = self.m_alwaysPosCfg
	if not alwaysPosCfg then
		alwaysPosCfg = {cc.p(40,40),80}
		self.m_alwaysPosCfg = alwaysPosCfg
	end

	local al = self.m_alwaysGetMap and self.m_alwaysGetMap[idx]
	if not al then
		local reward_info = self:getAlwaysGetByIdx(idx,true)
		if not reward_info then
			return
		end

		reward_info[#reward_info].hideBoxShow = true
		self.m_alwaysGetMap = self.m_alwaysGetMap or {}
		al = utils.getMultiRewardNode(reward_info,{540,"icon_kuang.png",
        94,120,1,{cc.c3b(255, 255, 255),18},4 })
		-- self:setLastRewardTouchDisable(al)

		self.ui.m_rewardShow:addChild(al)
		self.m_alwaysGetMap[idx] = al
	end

	for i=1,#self.m_doubleGifts do
		local t = self.m_alwaysGetMap[i]
		if t then
			t:setVisible( i == idx )
		end
	end
end

function DoubleGiftsView:setLastRewardTouchDisable( al )
	local children = al:getContainer():getChildren()
	local liBao = children[#children]
	local touchLayer = liBao.m_sprNode and liBao.m_sprNode:getChildByName("touchLayer")
	if touchLayer then
		touchLayer:setTouchEnabled(false)
	end
end

function DoubleGiftsView:onBottomBtn3(pSender, event)
	if self.m_cur_title then
		local isCharge = self.m_cur_title == "charge"
		if isCharge then
			--if self.m_mgrIns:getSpecificLibao() then
			--	self.m_mgrIns:showShopView(self.m_curIdx)
			--else
				LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel")
			--end
		else
			if self.m_curFudaiId then
				local select_ok = self:checkFuDaiSelect(self.m_curFudaiId)
				if select_ok then
					local rewardIds = self.m_prepareFuDai[self.m_curFudaiId]
					rewardIds = table.concat(rewardIds, ";")
					-- cclog("fudaiId&rewardIds %s,%s",self.m_curFudaiId,rewardIds)
					ToolController:call("useTool", tonumber(self.m_curFudaiId), 1, true, false, rewardIds)
					self.waitInterface = GameController:call("showWaitInterface1", self.ui.m_bottomBtn3)
				else
					CCCommonUtilsForLua:call("flyHint", "", "", getLang("9461054"))
				end
			end
		end
	end
end

function DoubleGiftsView:adaptBottomBtn(  )
	local btnOri = self.ui.m_bottomBtn3.m_oriX
	if not btnOri then
		btnOri = self.ui.m_bottomBtn3:getPositionX()
		self.ui.m_bottomBtn3.m_oriX = btnOri
	end

	local s1 = self.ui.m_leftcount:getDimensions()
	local s2 = self.ui.m_leftcount:getContentSize()
	local delta = self.ui.m_leftcount:getPositionX() + self.ui.m_leftcount:getContentSize().width - (btnOri - self.ui.m_bottomBtn3:getContentSize().width/2)
	if delta < 0 then
		self.ui.m_bottomBtn3:setPositionX(btnOri)
	else
		self.ui.m_bottomBtn3:setPositionX(math.min( btnOri + delta, 640 - self.ui.m_bottomBtn3:getContentSize().width/2))
	end
end

function DoubleGiftsView:removeWaitInterface(param)
	
	if self.waitInterface and type(param) == "userdata" then
		self.waitInterface:call("remove")
		self.waitInterface = nil

		if param:getValue() == tonumber(self.m_curFudaiId) then
			self.m_prepareFuDai = nil
			for k,v in pairs(self.m_fudaiArr) do
				v:cleanPicks()
				if v:getItemId() == self.m_curFudaiId then
					self:checkOwnFudai(v:getItemId(),v)
				end
			end
		end

		self.m_mgrIns:postRedCount()
	end
end

function DoubleGiftsView:onClickBtnTip()
	self.m_mgrIns:showIntroduce()
	-- local params = {}
 --    params.title = getLang("102271") --102271=详情
 --    params.info = getLang("9461017",self.m_mgrIns:getMaxBuyTime())
 --    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
 --    PopupViewController:addPopupView(view)
end

return DoubleGiftsView