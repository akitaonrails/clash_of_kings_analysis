-- @Author: yanwei
-- @Date:   2020-06-22 16:58:55
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-10-20 17:41:45
-- 阵法拍卖行主界面
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTAuctionView = class('FTAuctionView', PopupBaseView)

function FTAuctionView:create(  )
	CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
	CCLoadSprite:call("loadDynamicResourceByName", "FormationTrain_face")
	CCLoadSprite:call("loadDynamicResourceByName", "FormationTrainAuct_face")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
	local view = FTAuctionView.new()
	Drequire("game.formationTrain.auction.FTAuctionView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function FTAuctionView:initView(  )
	if FunOpenController:isUnlock("fun_trainAuction", true) == false then
		return false
	end
	--适配
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		local cSize = self.ui.m_nodeContent:getContentSize()
		self.ui.m_nodeContent:setContentSize(cc.size(cSize.width, cSize.height-Cocos_iPhoneXBottomSpace))
	end
	--打点
	
	if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("6100015"))
        return false
    end
	self.control = FormationTrainCtr:getInstance()
	self.auctionModel = self.control:getAuctionModel()
	self.auctionModel:initLocalOpIndex()
	self._tabIdx = 1 --点击哪一个tab
	self._nodeAuctionAll = nil
	self._nodeAuctionOwn = nil
	self._nodeAuctionShop = nil
	self.ui.m_titleTxt:setString(getLang('6000001'))--6000001 	阵法拍卖行
	self.ui.m_switchLabel1:setString(getLang('6000002'))--6000002 	我的竞拍
	self.ui.m_switchLabel2:setString(getLang('6000003'))--6000003 	我的贸易
	self.ui.m_switchLabel3:setString(getLang('6000100'))--6000100=白金商店
	self.control:setAuctionItem(self.ui.m_sprItem)
	self:refreshTab(1)
	return true
end

function FTAuctionView:refreshTab( idx )
	-- 刷新tab
	self._tabIdx = idx;
	for i = 1, 3 do
		self.ui['m_switchBtn'..i]:setEnabled(i ~= idx)
	end
	if self._nodeAuctionAll then
		self._nodeAuctionAll:setVisible(false)
	end
	if self._nodeAuctionOwn then
		self._nodeAuctionOwn:setVisible(false)
	end
	if self._nodeAuctionShop then
		self._nodeAuctionShop:setVisible(false)
	end
	if idx == 1 then
		self.control:setAuctionTab('TabAuction')
		if not self._nodeAuctionAll then
			local contentSize = self.ui.m_nodeContent:getContentSize()
			self._nodeAuctionAll = Drequire('game.formationTrain.auction.FTAuctionAll'):create(contentSize)
			self.ui.m_nodeContent:addChild(self._nodeAuctionAll);
		end
		self._nodeAuctionAll:setVisible(true)
		self._nodeAuctionAll:refreshView();

		self.ui.m_nodeCell:setVisible(true)
	elseif idx == 2 then
		if not self._nodeAuctionOwn then
			local contentSize = self.ui.m_nodeContent:getContentSize()
			self._nodeAuctionOwn = Drequire('game.formationTrain.auction.FTAuctionOwn'):create(contentSize)
			self.ui.m_nodeContent:addChild(self._nodeAuctionOwn);
		end
		self._nodeAuctionOwn:setVisible(true)
		self._nodeAuctionOwn:refreshView();

		self.ui.m_nodeCell:setVisible(true)
	else
		self.control:setAuctionTab('TabShop')
		if not self._nodeAuctionShop then
			local contentSize = self.ui.m_nodeContent:getContentSize()
			contentSize.height = contentSize.height+60
			self._nodeAuctionShop = Drequire('game.formationTrain.auction.FTAuctionShop'):create(contentSize)
			self.ui.m_nodeContent:addChild(self._nodeAuctionShop);
		end
		self._nodeAuctionShop:setVisible(true)
		self._nodeAuctionShop:refreshView()

		self.ui.m_nodeCell:setVisible(false)
	end
end

function FTAuctionView:updateNum(  )
	local itemInfo = self.control:getAuctionItemInfo()
	if itemInfo then
		local num = itemInfo:call("getCNT")
		self.ui.m_pointDesc:setString(table.concat({getLang('6000004', CC_CMDITOA(num))}))--6000004 	我的阵法点
	end
end

function FTAuctionView:onSwitch1Click( ... )
	-- 竞购界面
	self:refreshTab(1)
end
function FTAuctionView:onSwitch2Click( ... )
	-- 我的贸易
	self:refreshTab(2)
end

function FTAuctionView:onSwitch3Click( ... )
	-- 商店
	self:refreshTab(3)
end

function FTAuctionView:onClickGet( ... )
	-- 获取阵法点
	local itemInfo, itemId = self.control:getAuctionItemInfo()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
	if view then
		PopupViewController:call("addPopupView", view)
    end
end

function FTAuctionView:onClickMails(  )
	local view = Drequire('game.formationTrain.auction.FTAuctionMails'):create()
	PopupViewController:addPopupInView(view)
end

function FTAuctionView:onMailRedPoint(  )
	-- 邮件的红点刷新
	local redNum = self.auctionModel:getMailRedPoint()
	self.ui.m_redPoint:setVisible(redNum>0)
	self.ui.m_lblRedPoint:setString(redNum)
end

function FTAuctionView:onEnter(  )
	registerScriptObserver(self,self.updateNum, MSG_TOOL_CHANGE)
	gNotifierCenter:listen(Events.FormationTrainMailRedPoint, self.onMailRedPoint, self)

	self:onMailRedPoint()
	self:updateNum()
end

function FTAuctionView:onExit(  )
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
	gNotifierCenter:ignore(Events.FormationTrainMailRedPoint, self.onMailRedPoint, self)

	gNotifierCenter:printEvents()
end

function FTAuctionView:onCleanup(  )
end

return FTAuctionView