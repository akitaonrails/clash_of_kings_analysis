-- @Author: yanwei
-- @Date:   2020-06-23 19:15:50
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-08-26 14:42:17
-- 竞拍弹框
local Utils = Drequire('game.formationTrain.utils.Utils')
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local AuctionType = FormationTrainCtr.AuctionType
local FTAuctionAuct = class('FTAuctionAuct', PopupBaseView)
local ChangeValue = 5 --竞拍改变的值

function FTAuctionAuct:create( data )
	local view = FTAuctionAuct.new()
	Drequire("game.formationTrain.auction.FTAuctionAuct_ui"):create(view, 1)
	if view:initView(data) then
		return view
	end
end

function FTAuctionAuct:initView( data )
	self:registerTouchFuncs()
	self.control = FormationTrainCtr:getInstance()
	self.configModel = self.control:getConfigModel()
	self.configData = self.configModel:getAuctionDataConfig()
	ChangeValue = self.configData.inc/10
	self._ftInfo = data
	self._buyPrice = 0
	if data.buyPrice then
		self._buyPrice = tonumber(data.buyPrice)
	end
	self._auctPrice = tonumber(data.auctionPrice)
	local initPrice = tonumber(data.initPrice or self._auctPrice)
	local originPrice = self._auctPrice
	self.originPrice = originPrice
	if self._auctPrice == 0 then
		self._auctPrice = initPrice
		originPrice = self._auctPrice
	end

	self._currPrice = self._auctPrice
	-- self:createEditBox()
	self.ui.m_lblAuct:setString(self._currPrice)
	self.ui.m_titleLabel:setString(getLang('6000018'))--6000018 	竞排道具
	self.ui.m_lblNowDesc:setString(getLang('6000019'))--6000019 	当前竞价：
	self.ui.m_lblAddDesc:setString(getLang('6000020'))--6000020 	请选择加价金额
	self.ui.m_pLabelBuyTips:setString(getLang('6000021'))--6000021 	您确定竞拍此物品吗？
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAdd, '+'..ChangeValue..'%')
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCut, '-'..ChangeValue..'%')
	self.ui.m_nowPrice:setString(originPrice)
	self.control:setAuctionItem(self.ui.m_sprItem1)
	self.control:setAuctionItem(self.ui.m_sprItem2)
	self:checkCutBtn()
	--属性
	self:setItem()
	return true
end

function FTAuctionAuct:setItem(  )
	local handleID = tonumber(self._ftInfo.handleID) or AuctionType.AuctionFTObj
	if handleID == AuctionType.AuctionFTObj then
		self.ui.m_ftNode:setVisible(true)
		self.ui.m_itemNode:setVisible(false)
		FTIconBase:setNormalPros({
			icon = self.ui.m_icon, 
			bg = self.ui.m_kuang_bg, 
			name_pos = self.ui.m_name, 
		}, self._ftInfo.ftObj)
		FTIconBase:setBestEffectNum(self.ui.m_lblPros, self._ftInfo.ftObj)
	elseif handleID == AuctionType.AuctionItem then
		self.ui.m_ftNode:setVisible(false)
		self.ui.m_itemNode:setVisible(true)
		local itemObj = self._ftInfo.itemObj
		if not itemObj then
			return
		end
		local itemNum = tonumber(itemObj.num)
		CCCommonUtilsForLua:createGoodsIcon(itemObj.itemId, self.ui.m_picNode1, cc.size(94, 94))
		local toolInfo = ToolController:call("getToolInfoByIdForLua",tonumber(itemObj.itemId))
		self.ui.m_itemName:setString(toolInfo:call('getName'))
		self.ui.m_numLabel1:setString(CC_CMDITOA(itemNum))
	end
end

function FTAuctionAuct:createEditBox()
	local editSize = self.ui.m_inputNode:getContentSize()
	-- 输入框
	self.ui.m_inputBg:removeFromParent()
	self.m_editBox = CCEditBox:create(editSize, self.ui.m_inputBg) -- 输入框尺寸，背景图片
	self.m_editBox:setPosition(cc.p(editSize.width / 2, editSize.height / 2))
	self.m_editBox:setAnchorPoint(cc.p(0.5, 0.5))
	self.m_editBox:setFontColor(cc.c3b(0, 0, 0))
	self.ui.m_inputNode:addChild(self.m_editBox)
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE) -- 输入键盘返回类型，done，send，go等
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) -- 输入模型，如整数类型，URL，电话号码等，会检测是否符合
	self.m_editBox:setMaxLength(10)
	local function editCB1(strEventName,pSender)
		if tostring(pSender) == "began" then
			-- 光标进入，选中全部内容
		elseif tostring(pSender) == "ended" then
			-- 当编辑框失去焦点并且键盘消失的时候被调用
		elseif tostring(pSender) == "return" then
			-- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
			self:editBoxTextChanged(self.m_editBox:getText())
		elseif tostring(pSender) == "changed" then
			-- 输入内容改变时调用
			-- self:editBoxTextChanged(self.m_editBox:getText())
		end
	end
	self.m_editBox:registerScriptEditBoxHandler(editCB1)
	self.m_editBox:setText(0)
end

function FTAuctionAuct:editBoxTextChanged( text )
	self:checkValid()
end

function FTAuctionAuct:checkValid(  )
	-- 监测输入值是否合法
	local nowValue = tonumber(self.ui.m_lblAuct:getString())
	if self._buyPrice>0 then
		if nowValue>=self._buyPrice then
			self.ui.m_lblAuct:setString(self._currPrice)
			local dialog = getLang('6000068', self._buyPrice)--6000068 	您的竞价已高于一口价{0}，是否一口价直接购买？
			YesNoDialog:call("showYesNoFun",dialog, cc.CallFunc:create(function ( ... )
				-- 确定
				self:call("closeSelf")
				local view = Drequire('game.formationTrain.auction.FTAuctionBuy'):create(self._ftInfo)
				PopupViewController:addPopupView(view)
			end),getLang("101274"), cc.CallFunc:create(function ( ... )
				-- 取消
			end), getLang("cancel_btn_label"))
			return
		end
	end
	if nowValue < self._auctPrice then
		self.ui.m_lblAuct:setString(self._auctPrice)
		nowValue = self._auctPrice
	end
	self._currPrice = nowValue

	self:checkCutBtn()
end

function FTAuctionAuct:checkCutBtn(  )
	local nowValue = tonumber(self.ui.m_lblAuct:getString())
	self.ui.m_btnCut:setEnabled(nowValue > self._auctPrice)
	local canAuct = nowValue > self._auctPrice
	if self.originPrice<=0 then
		canAuct = nowValue >= self._auctPrice
	end
	self.ui.m_btnBreak:setEnabled(canAuct)
	self.ui.m_changeTip:setVisible(not canAuct)
end

function FTAuctionAuct:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function FTAuctionAuct:onTouchMoved( ... )
	-- body
end

function FTAuctionAuct:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_touchNode, self.touchBeganX, self.touchBeganY)) then
		PopupViewController:call("removePopupView", self)
	end
end

function FTAuctionAuct:onClickClose( ... )
	self:call("closeSelf")
end

function FTAuctionAuct:onClickAdd( ... )
	-- +5%
	local nowValue = tonumber(self.ui.m_lblAuct:getString())
	nowValue = math.ceil(nowValue*(1+ChangeValue/100))
	self.ui.m_lblAuct:setString(nowValue)
	self:checkValid()
end

function FTAuctionAuct:onClickCut( ... )
	-- -5%
	local nowValue = tonumber(self.ui.m_lblAuct:getString())
	nowValue = math.floor(nowValue/(1+ChangeValue/100))
	self.ui.m_lblAuct:setString(nowValue)
	self:checkValid()
end

function FTAuctionAuct:onClickAuct( ... )
	-- 竞拍
	local auctPrice = tonumber(self._ftInfo.auctionPrice or 0)
	if not self.control:checkAuctionItemEnough(self._currPrice) then
		return
	end
	--6000095={0}白金币将被扣除，是否确定竞拍？
	YesNoDialog:call("showYesDialog", getLang("6000095", self._currPrice), false, cc.CallFunc:create(function ( ... )
		local cmd = self.control:getAuctionCmd()
		cmd:reqAuctionCmd(self._ftInfo.uuid, self._currPrice, auctPrice)
		self:call("closeSelf")
	end), false)
	
end

return FTAuctionAuct