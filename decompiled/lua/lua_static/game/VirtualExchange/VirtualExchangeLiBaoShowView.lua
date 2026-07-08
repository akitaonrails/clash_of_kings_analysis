--[[
奖励预览的详细内容页面
--]]

local VirtualExchangeLiBaoShowView = class("VirtualExchangeLiBaoShowView",
	function ( )
		return PopupBaseView:create()
	end)

VirtualExchangeLiBaoShowView.__index = VirtualExchangeLiBaoShowView
local postCMD = "KingReturnLibaoOnClick"

function VirtualExchangeLiBaoShowView:create(libaoInfo, params)
	local view = VirtualExchangeLiBaoShowView.new()
	Drequire("game.activity.toNewServer.ReturnOfKing_V2.KingReturnLiBaoShowView_ui"):create(view)
	if view:initView(libaoInfo, params) then
		return view
	end
end


function VirtualExchangeLiBaoShowView:initView(libaoInfo, params)
	self.showType = libaoInfo.showType
    self.reward = libaoInfo.reward or ""

    self.gold = libaoInfo.gold
    self.price = libaoInfo.price
    self.value = libaoInfo.value
    self.libaoId = libaoInfo.id
    self.leftTime = libaoInfo.leftTime
    self.m_params = params
    local isBuy = params.isBuy
    if self.leftTime then 
    	self.ui.m_remainLabel:setString(getLang("4250064", tostring(self.leftTime)))
    end
	if self.gold then
		self.ui.m_getGoldNumText:setString(CC_CMDITOA(tostring(self.gold)))
	end

	if params.dollarId then
	    local epicStr = CCCommonUtilsForLua:call("getIcon", tostring(params.dollarId))
	    local adSprSF = CCLoadSprite:call("getSF", epicStr)
	    if adSprSF then
	        self.ui.m_dollarSign:setSpriteFrame(adSprSF)
	    end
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

	self:setShowData()
	self.ui:setTableViewDataSource("m_tableView",self.TblData)

	--有动态资源，替换高清图
	if DynamicResourceController2:call("checkDynamicResource", "king_return_face") == true then	
		CCLoadSprite:call("loadDynamicResourceByName", "king_return_face")	
		local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("activityBankSign1_new.png")
		if frame then
			self.ui.m_sprGoldTitle:setSpriteFrame(frame)
		end
	end
	return true
end

function VirtualExchangeLiBaoShowView:setShowData()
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
				if itemId ~= "" then
					self.metaData[itemId] = info
				end
			end
		end

		for k, v in pairs(self.metaData) do
			self.TblData[#self.TblData+1]={
				id=k, 
				infoReward = v, 
				showType = "reward",
				-- buyFunc = 
			}
		end
		-- dump(self.metaData,"hxq self.metaData is")
		local function sortByItemId( a,b)
			return tonumber(a.id) < tonumber(b.id)
		end
		table.sort(self.TblData,sortByItemId)
	end

	setRewardIds({self.reward})
	-- dump(self.TblData,"hxq self.TblData is")
end

function VirtualExchangeLiBaoShowView:onEnter()
	local function onClaimed (ref)
        local tbl = dictToLuaTable(ref)
		if tbl.rewardArray then
			self:showLibaoResultView() 
            GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(tbl.rewardArray), false)
        end
    end
    local handler1 = self:registerHandler(onClaimed)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, 'VirtualExchangeLiBaoShowView:showLibaoResultView')
end

function VirtualExchangeLiBaoShowView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'VirtualExchangeLiBaoShowView:showLibaoResultView')
end

function VirtualExchangeLiBaoShowView:showLibaoResultView()
	local rewardsTbl = {}
	for k, v in pairs(self.metaData or {}) do
		rewardsTbl[#rewardsTbl+1] = {type = "7",value={itemId=v.value.id,rewardAdd=v.value.num}}
	end
	local _liBaoInfo = {gold_doller = self.gold, product_id = "gold_5", rewards = rewardsTbl }
	liBaoInfo = luaToDict(_liBaoInfo)
	local view = Drequire("game.LiBao.RechargeFeedBack.RechargeFeedBackView").create(liBaoInfo)
    if view then
		self:call("closeSelf")
    	PopupViewController:call("addPopupView", view)
    else
		self:call("closeSelf")
	    local view = Drequire("game.LiBao.RechargeFeedBack.RechargeFeedBackDefaultView").create(liBaoInfo)
	    PopupViewController:call("addPopupView", view)
	end
end

function VirtualExchangeLiBaoShowView:onClickCommonCostBtn( )
	-- self:showLibaoResultView()
	if self.isBuy and self.isBuy == 1 then
		if self.m_params.buyRewardFunc then
			self.m_params.buyRewardFunc(self.libaoId)
			return
		end
	else
		local function confirmFunc()
			self:call("closeSelf")
        end
        local dialog = YesNoDialog:call("show", getLang(self.m_params.tipDialog or "9700341"), cc.CallFunc:create(confirmFunc)) --显示美元不足信息
        dialog:call("setYesButtonTitle", getLang("4249654")) --赚取美元
        return
	end
end

function VirtualExchangeLiBaoShowView:onClickBack( )
	PopupViewController:call("removeLastPopupView")
end

function VirtualExchangeLiBaoShowView:onClickEventBtn(pSender, event)
	local status =  ToNewServerController.getInstance().status
	if status ~= 0 then
		local view = Drequire("game.activity.toNewServer.KingReturnView"):create()
		PopupViewController:addPopupInView(view)
		CCSafeNotificationCenter:postNotification("KingReturnView:jumpToIndexView", CCString:create("discount"))
		self:call("closeSelf")
	end
end

return VirtualExchangeLiBaoShowView