--[[
奖励预览的详细内容页面
--]]

local KingReturnLiBaoShowView = class("KingReturnLiBaoShowView",
	function ( )
		return PopupBaseView:create()
	end)

KingReturnLiBaoShowView.__index = KingReturnLiBaoShowView
local postCMD = "KingReturnLibaoOnClick"

function KingReturnLiBaoShowView:create( param, isBuy, isSpecial )
	local view = KingReturnLiBaoShowView.new()
	Drequire("game.activity.toNewServer.ReturnOfKing_V2.KingReturnLiBaoShowView_ui"):create(view)
	if view:initView(param,isBuy, isSpecial) then
		return view
	end
end


function KingReturnLiBaoShowView:initView( param ,isBuy, isSpecial)
	self.showType = param.showType
    self.reward = param.reward or ""
    self.ctl = ToNewServerController.getInstance()

    self.gold = param.gold
    self.price = param.price
    self.value = param.value
    -- self.title = param.title
    self.itemId = param.itemId
    self.leftTime = param.leftTime
    if self.leftTime then 
    	self.ui.m_remainLabel:setString(getLang("4250064", tostring(self.leftTime)))
    end
	if self.gold then
		self.ui.m_getGoldNumText:setString(CC_CMDITOA(tostring(self.gold)))
	end

	-- if self.title then
	-- 	self.ui.m_ListTitle:setString(getLang(self.title))
	-- end

	if self.value then
		self.ui.m_oldDownPriceLabel:setString("$"..self.value)
	end

	if self.price then
		self.ui.m_newDownPriceLabel:setString("$"..self.price)
	end

	if nil ~= isSpecial then
		self.ui.m_nodeBuy:setVisible(false)
		self.ui.m_tipLabel:setVisible(false)
		self.ui.m_eventBtn:setVisible(true)
		CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_eventBtn, getLang("4249894")) -- 4249894=进入活动
	else
		self.ui.m_eventBtn:setVisible(false)
		if nil ~= isBuy then
			self.isBuy = isBuy
			self.ui.m_nodeBuy:setVisible(true)
			self.ui.m_tipLabel:setVisible(false)		
			if isBuy == 1 then
				self.ui.m_costBtn:setEnabled(true)
			else
				-- self.ui.m_costBtn:setEnabled(false)
			end
		else
			self.ui.m_nodeBuy:setVisible(false)
			self.ui.m_tipLabel:setVisible(true)
			self.ui.m_tipLabel:setString(getLang("4249613"))
			local viewSize =  self.ui.m_tableView:getViewSize()
			self.ui.m_tableView:setViewSize(cc.size(viewSize.width,viewSize.height+40))
			self.ui.m_tableView:setPositionY(self.ui.m_tableView:getPositionY()-40)
		end
	end

    if self.showType == "serverold" then
		-----------oldServerData------------
		-- dump(self.ctl.oldServerData,"hxq self.ctl.oldServerData is")
		self.rewards = self.ctl.oldServerData.rewards
		-----------oldServerData------------

    elseif self.showType == "servernew" then
	    -----------newServerData------------
	    -- dump(self.ctl.newServerData,"hxq self.ctl.newServerData is")
	    self.extraExp =	self.ctl.newServerData.extraExp
	    self.extraGold = self.ctl.newServerData.extraGold
	    self.extraVIPScore = self.ctl.newServerData.extraVIPScore
	    -----------newServerData------------
    end
	self:setShowData()
	self.ui:setTableViewDataSource("m_tableView",self.TblData)
	-- self.ui.m_ListTitle:setString(getLang(self.title))
	--有动态资源，替换高清图
	if DynamicResourceController2:call("checkDynamicResource", "king_return_face") == true then	
		CCLoadSprite:call("loadDynamicResourceByName", "king_return_face")	
		local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_item_new.png")
		if frame and not self.gold then
			self.ui.m_sprGoldTitle:setSpriteFrame(frame)
			self.ui.m_sprGoldTitle:setFlipX(false)
		end
	end
	return true
end

function KingReturnLiBaoShowView:setShowData()
	self.metaData = {}
	self.TblData = {}
	local itemType = {}
	local function setRewardIds( rewardTbl )
		for k,v in pairs(rewardTbl) do
			local rwdId = v or ""
			local rwd = GlobalData:call("getCachedRewardData", rwdId)
			local rwdData = arrayToLuaTable(rwd)
			-- dump(rwdData,"hxq rwdData is")

			for key, info in pairs(rwdData or {}) do
				local itemId = info.value.id or ""
				local num = tonumber(info.value.num)
				if itemId ~= "" then
					if self.metaData[itemId] == nil then
						self.metaData[itemId] = num
					else
						self.metaData[itemId] = self.metaData[itemId] + num
					end
					if itemType[itemId] == nil and info.type ~= nil then
						itemType[itemId] = info.type
					end
				end
			end
		end

		for k, v in pairs(self.metaData) do
			local _type = "7"
			if itemType[k] ~= nil then
				_type = itemType[k]
			end
			self.TblData[#self.TblData+1]={id=k,count=v,type = _type,showType=self.showType}
		end
		-- dump(self.metaData,"hxq self.metaData is")
		local function sortByItemId( a,b)
			return tonumber(a.id) < tonumber(b.id)
		end
		table.sort(self.TblData,sortByItemId)
	end

	if self.showType == "xml" then
		local rewardTbl = string.split(self.reward,"|") or {}
		setRewardIds(rewardTbl)
	elseif self.showType == "serverold" then
		if self.rewards ~= nil then
			setRewardIds(self.rewards)
		end

	elseif self.showType == "servernew" then
		if self.extraExp ~= nil and self.extraGold ~= nil and self.extraVIPScore ~= nil then
			self.TblData[#self.TblData+1] = {showType = self.showType,id = "extraExp",count = self.extraExp}
			self.TblData[#self.TblData+1] = {showType = self.showType,id = "extraGold",count = self.extraGold}
			self.TblData[#self.TblData+1] = {showType = self.showType,id = "extraVIPScore",count = self.extraVIPScore}
		end
	end
	-- dump(self.TblData,"hxq self.TblData is")
	--回归礼包数据打点
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if playerInfo == nil then
		return
	end
	local myUid = playerInfo:getProperty("uid")
	if self.ctl.status == 1 or self.ctl.status == 5 then
		if self.showType == "xml" then
			local now = GlobalData:call("getTimeStamp")
		end
	end	
end

function KingReturnLiBaoShowView:onEnter()
	local function onClaimed (ref)
        local tbl = dictToLuaTable(ref)
		if tbl.rewardArray then
			self:showLibaoResultView() 
            GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(tbl.rewardArray), false)
        end
    end
    local handler1 = self:registerHandler(onClaimed)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, 'KingReturnLiBaoShowView:showLibaoResultView')
end

function KingReturnLiBaoShowView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'KingReturnLiBaoShowView:showLibaoResultView')
end

function KingReturnLiBaoShowView:showLibaoResultView()
	local rewardsTbl = {}
	for k, v in pairs(self.metaData or {}) do
		rewardsTbl[#rewardsTbl+1] = {type = "7",value={itemId=k,rewardAdd=v}}
	end	
	local _liBaoInfo = {gold_doller = self.gold, product_id = "gold_5", rewards = rewardsTbl }
	-- dump(_liBaoInfo,"hxqq liBaoInfo is")
	liBaoInfo = luaToDict(_liBaoInfo)
	local view = Drequire("game.LiBao.RechargeFeedBack.RechargeFeedBackView").create(liBaoInfo)
    if view then
		self:call("closeSelf")
		CCSafeNotificationCenter:postNotification("KingReturnView:jumpToIndexView",CCString:create("discount"))
    	PopupViewController:call("addPopupView", view)
    else
		self:call("closeSelf")
		CCSafeNotificationCenter:postNotification("KingReturnView:jumpToIndexView",CCString:create("discount"))
	    local view = Drequire("game.LiBao.RechargeFeedBack.RechargeFeedBackDefaultView").create(liBaoInfo)
	    PopupViewController:call("addPopupView", view)
	end
end

function KingReturnLiBaoShowView:onClickCommonCostBtn( )
	if self.isBuy and self.isBuy == 1 then
		self.ui.m_costBtn:setEnabled(false)
		self.ctl.discountCtl:requestGetReward(self.itemId)			
	else
		local function confirmFunc()
			self:call("closeSelf")
			CCSafeNotificationCenter:postNotification("KingReturnView:getMoreMoney")
        end
        local dialog = YesNoDialog:call("show", getLang("4249658"), cc.CallFunc:create(confirmFunc)) --显示美元不足信息
        dialog:call("setYesButtonTitle", getLang("4249654")) --赚取美元
        return
	end
end

function KingReturnLiBaoShowView:onClickBack( )
	PopupViewController:call("removeLastPopupView")
end

function KingReturnLiBaoShowView:onClickEventBtn(pSender, event)
	local status =  ToNewServerController.getInstance().status
	if status ~= 0 then
		local view = Drequire("game.activity.toNewServer.KingReturnView"):create()
		PopupViewController:addPopupInView(view)
		CCSafeNotificationCenter:postNotification("KingReturnView:jumpToIndexView", CCString:create("discount"))
		self:call("closeSelf")
	end
end

return KingReturnLiBaoShowView