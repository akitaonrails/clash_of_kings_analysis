-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-14 13:08:43

local superClass = utils.getReqMultiRewardClass()
local LittlePaymanView = class("LittlePaymanView", superClass ,utils.getExtendClass("adaptPadClass"))

function LittlePaymanView:ctor()
end

function LittlePaymanView:create(data)
    local view = LittlePaymanView.new()
    local flag = CCLoadSprite:call("loadDynamicResourceByName", "LittlePayman_face")
    Drequire("game.activity.LittlePayman.LittlePaymanView_ui"):create(view, 0)
    if view:initView(data) then return view end
end

function LittlePaymanView:onEnter()
	UIComponent:call("showPopupView", 1)
	self:setTitleName(getLang("9900035"))
	if not self.m_hadReqReward then
		self.m_hadReqReward = true

		local rewards = {}
		if not string.isNilOrEmpty(self.m_data.baseReward) then
			table.insert(rewards,self.m_data.baseReward)
		end

		local ep = self.m_data.extra_pool
		if not string.isNilOrEmpty(ep) then
			local ep_arr = string.splitNSep(ep,"|;")
			
			for i,v in ipairs(ep_arr) do
				table.insert(rewards,v[1])
			end

			self:startReqIds(rewards)
		end
	end
end

function LittlePaymanView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function LittlePaymanView:onExit()
  
end

function LittlePaymanView:onCleanup()
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
	self.m_mgrIns:getInfoEvent():remove(self.onInfoResp,self)
end

function LittlePaymanView:isAlwaysId( a_id )
	return (self.m_data and self.m_data.baseReward or "255847") == a_id
end

function LittlePaymanView:isPossibleId( p_id )
	return not self:isAlwaysId(p_id)
end

function LittlePaymanView:getMaxPossbileNumShow(  )
	return 4
end

function LittlePaymanView:onGetRewardDetailBack( data )
	-- utils.dump(data," LittlePaymanView:onGetRewardDetailBack( data )")

	local possible_arr = {}
	local always_arr = {}
	local all_arr = {possible_arr,always_arr}

	for i,v in ipairs(data) do
		if not self:isAlwaysId(data[i].id) then
			table.append(possible_arr,data[i].data)
		else
			table.append(always_arr,data[i].data)
		end
	end

	-- self.m_rewardsData = data

	for i=1,2 do
		local info1 = all_arr[i]
		-- data[i] and data[i].data

		local is_awlays = i == 2
		-- self:isAlwaysId(data[i].id)

		if not is_awlays then
			self:createTableView(info1)
			local r = {}
			for i=1,self:getMaxPossbileNumShow() do
				table.insert(r,info1[i])
			end
			info1 = r
		end

		local is_awlays_idx = is_awlays and 2 or 1

		local n1 = utils.getMultiRewardNode(info1,{540,"icon_kuang.png",
	        64,126,1,{cc.c3b(255, 255, 255),18} , 6})
		self.ui["m_rewardShow"..is_awlays_idx]:addChild(n1)
		n1:setBounceable(false)
	end
	
end

function LittlePaymanView:onInfoResp( tbl )
	if tbl._from == "LittlePaymanView" then
		self:refreshView(tbl)
	end
end

function LittlePaymanView:refreshView( tbl )
	self.m_data = tbl
	self.m_nowMedalIndex = tonumber(self.m_data.nowLevel)
	self:setCurMedalNum(self.m_nowMedalIndex)
	self:setBuyButton(self.m_data.exchangeId,self.m_data.todayAlreadyBuy)
end

function LittlePaymanView:initView(data)
	self.m_data = data
	self.m_mgrIns = require("game.activity.LittlePayman.LittlePaymanMgr").getInstance()
	self.m_mgrIns:getInfoEvent():add(self.onInfoResp,self)

	registerScriptObserver(self, self.onPaymentBack, PAYMENT_COMMAND_RETURN)

	local th = self.ui.m_listNode:getContentSize().height
	local tw = self.ui.m_listNode:getContentSize().width

	self:showALayout(self.ui.m_listNode,cc.size(tw,th))

	local staticTextArr = {
		{self.ui.m_titleTxt,"9900035"},
		{self.ui.m_pLabelTTF59,"9900036"},
		{self.ui.m_alwaysTxt,"9900037"},
		{self.ui.m_pickAlt,"9900038"},
		{self.ui.m_myfudai,"9900043"},
		{self.ui.m_pLabelTTF68,"9900043"},
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2],v[3]))
	end

	local pool = string.splitNSep(data.goldPool,"|;")
	local pool_min = pool and pool[2] and pool[2][1] or '2000'
	local pool_max = pool and pool[#pool] and pool[#pool][1] or '6000'
	self.ui.m_pLabelTTF61:setString(getLang("9900044",pool_min,pool_max))

	-- self:setDynTxt(1,100)
	self:refreshCheckBtn(true)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_chargeBtn, 
		getLang("111910"))
	
	self.m_nowMedalIndex = tonumber(self.m_data.nowLevel)
	self.m_nowMaxSilverIndex = tonumber(self.m_data.goldColorLevel)
	self.m_nowTotalIndex = tonumber(self.m_data.maxLevel)
	self:initGoldIcon(self.m_nowMedalIndex,self.m_nowMaxSilverIndex,self.m_nowTotalIndex)


	local ipad_offy = -15
	self:adaptForPad(
	{
		{node=self.ui.m_greybg1,offy=10},
		{node=self.ui.m_rewardShow1,offy=30},
		{node=self.ui.m_greybg2,offy=65},
		{node=self.ui.m_rewardShow2,offy=9},
		{node=self.ui.m_dynTxt,offy=10},

		{node=self.ui.m_chargeBtn,offy=ipad_offy},
		{node=self.ui.m_pScale9Sprite33,offy=ipad_offy-5},
		{node=self.ui.m_myfudai,offy=ipad_offy},
		{node=self.ui.m_listNode,offy=ipad_offy},
	}
	,nil,
    {
    	{node=self.ui.m_pLayerColor31,addH=ipad_offy-5},
    }
    )

    self:setBuyButton(self.m_data.exchangeId,self.m_data.todayAlreadyBuy)
	utils.attachBackFrom(self,self.m_mgrIns.m_actId)
    return true
end

function LittlePaymanView:createTableView( rewardsInfo )
	local r = {}
	local mn = self:getMaxPossbileNumShow()
	for i,v in ipairs(rewardsInfo) do
		local ti = math.ceil(i/mn)
		r[ti] = r[ti] or {}
		table.insert(r[ti],v)
	end
	self.m_curRewardsInfo = r

	if not self.m_tableView then
		local tw = self.ui.m_listNode:getContentSize().width
		self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)                                                                                                                                                                                                                                                                                                                                                                                                   
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	    self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(function(tab, idx) return tw,120 end,
		 cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(handler(self,self.tableCellAtIndex),cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(function(tab) 
			return #self.m_curRewardsInfo
		end,
		cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	    self.ui.m_listNode:addChild(self.m_tableView)
    end

    self.m_tableView:reloadData()
end


function LittlePaymanView:tableCellAtIndex( tabView, idx )
	if idx >= table.getn(self.m_curRewardsInfo) then return end
    local cell = tabView:dequeueCell()
    if not cell then
        local node = cc.Node:create()
        node:setTag(666)
        cell = cc.TableViewCell:create()
        cell:addChild(node)
    end

    local node = cell.m_contentNode
    if node then
    	cell:removeChild(node,true)
    	 cell.m_contentNode = nil
    end

    local node = cc.Node:create()
    cell:addChild(node)
    cell.m_contentNode = node


    local cellInfo = self.m_curRewardsInfo[idx + 1]
    local n1 = utils.getMultiRewardNode(cellInfo,{540,"icon_kuang.png",
	        64,126,1,{cc.c3b(255, 255, 255),18} , 6})
	node:addChild(n1)
	n1:setBounceable(false)
	n1:setPositionX(40)

    return cell
end

function LittlePaymanView:refreshCheckBtn( isCheck )
	if self.m_isInCheck == isCheck then
		return
	end

	self.m_isInCheck = isCheck
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_folderBtn, 
		getLang(isCheck and "152336" or "108572"))

	local toggleArr = self.m_toggleArr
	if not toggleArr then
		toggleArr = {
			{
				self.ui.m_rewardShow1,
				self.ui.m_rewardShow2,
				self.ui.m_greybg2,
			},
			{
				self.ui.m_listNode,
			}
		}
		self.m_toggleArr = toggleArr
	end

	local idx = self.m_isInCheck and 1 or 2
	for k,v in ipairs(toggleArr) do
		local vFlag = k == idx
		for _,v1 in ipairs(v) do
			v1:setVisible(vFlag)
		end
	end
end

function LittlePaymanView:showALayout( tn,size1 )
    local layerLeft = cc.LayerColor:create(cc.c4b(0x2a, 0x29, 0x2f, 0xFF), size1.width, size1.height)
    tn:addChild(layerLeft)
end

function LittlePaymanView:onFolderClick(pSender, event)
	self:refreshCheckBtn(not self.m_isInCheck)

end

function LittlePaymanView:onChargeClick(pSender, event)
	pSender:setEnabled(false)
    local eid = self.m_data.exchangeId
    LiBaoController.getInstance():callPayment(eid)
end

function LittlePaymanView:setDynTxt( dyMode,v2 )
	dyMode = dyMode or 1
	local dynArr = self.m_dynArr
	if not dynArr then
		dynArr = {
			"9900039",
			"9900040",
			"9900041",
		}
		self.m_dynArr = dynArr
	end
	self.ui.m_dynTxt:setString(getLang(dynArr[dyMode],v2))
end

function LittlePaymanView:initGoldIcon( nowIndex,maxSilverIndex,totalIndex )
	self.m_medals = {}
	local dx = self:getIconWidth()

	local adj_interval = 8
	dx = dx + adj_interval

	local total_len = dx * totalIndex
	local start_x = -total_len/2 + dx/2
	local rt = self.ui.m_iconRoot


	for i=1,totalIndex do
		local t_x = start_x + (i-1) * dx
		local tn = cc.Node:create()
		rt:addChild(tn)
		tn:setPositionX(t_x)
		table.insert(self.m_medals,tn)

		local di_spr = utils.getSafeSprite("BG_tubiaokuang01.png","blank.png")
		tn:addChild(di_spr)
		di_spr:setScale(0.45)

		local isSilver = i <= maxSilverIndex
		local t_sp,isdef = utils.getSafeSprite(isSilver and "lpm_004.png" or "lpm_005.png","blank.png")
		tn:addChild(t_sp)
	end

	local realSizeWidth = self.ui.nodeccb:getContentSize().width
	if total_len > realSizeWidth then
		rt:setScale(realSizeWidth / total_len)
	end

	self:setCurMedalNum(nowIndex)
end

function LittlePaymanView:setCurMedalNum( nowIndex )

	for i,v in ipairs(self.m_medals) do
		local isSilver = i <= self.m_nowMaxSilverIndex

		if i <= nowIndex then
			for i=1,2 do
				local high_spr = v["m_highSpr" .. i]

				if not high_spr then
					local frameName = (i == 1) and (isSilver and "lpm_003.png" or "lpm_002.png") or ("lpm_007.png")
					local def
					high_spr,def = utils.getSafeSprite(frameName,"blank.png")
					v:addChild(high_spr , i == 1 and 0 or -1)
					v["m_highSpr" .. i] = high_spr
				end

				high_spr:setVisible(true)
			end
		end
	end

	if nowIndex < self.m_nowMaxSilverIndex then
		self:setDynTxt(1,self.m_nowMaxSilverIndex - nowIndex)
	elseif nowIndex == self.m_nowMaxSilverIndex then
		self:setDynTxt(2)
	else
		self:setDynTxt(3)
	end
end

function LittlePaymanView:onPaymentBack(  )
	self:runAction(utils.getDelayAction(0.5,function (  )
		self.m_mgrIns:requestInfo("LittlePaymanView")
	end))
end

function LittlePaymanView:getIconWidth(  )
	local t_sp,isdef = utils.getSafeSprite("lpm_003.png","blank.png")
	return isdef and 57 or t_sp:getContentSize().width
end

function LittlePaymanView:onClickBtnTip(  )
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9900046")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function LittlePaymanView:setBuyButton( exchangeId,hadBuyToday )
	local buyButton = self.ui.m_chargeBtn

	if hadBuyToday ~= '0' then
		buyButton:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(buyButton, getLang("9401346"))
		return
	end

	local goldList = LiBaoController.getInstance():getGoldExchangeList()
	local itemData = goldList[exchangeId]

	if not itemData then
        buyButton:setEnabled(false)
        return
    end

    local label = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
    CCCommonUtilsForLua:setButtonTitle(buyButton, label)
end

return LittlePaymanView