-- @Author: yanwei
-- @Date:   2020-06-24 16:48:20
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-11-27 15:23:24
-- 上架的详细内容
local EditBoxType = {
	Buy = 'Buy', --一口价
	Auct = 'Auct' --竞拍
}
local MAX_VALUE = math.pow(2, 31)-1
local ChangeValue = 5--增减的值百分比
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTAuctionPutOnInfo = class('FTAuctionPutOnInfo', PopupBaseView, FTIconBase)

function FTAuctionPutOnInfo:create( ftobj )
	local view = FTAuctionPutOnInfo.new()
	Drequire('game.formationTrain.auction.FTAuctionPutOnInfo_ui'):create(view, 1)
	if view:initView(ftobj) then
		return view
	end
end

function FTAuctionPutOnInfo:initView( ftobj )
	self:registerTouchFuncs()
	self.control = FormationTrainCtr:getInstance()
	self.configData = self.control:getConfigModel():getAuctionDataConfig()
	self._ftObj = ftobj

	self._buyPrice = 0 --一口价价格
	self._auctPrice = 0 --竞拍价格
	self._times = self.configData.sell_time--上架时间
	self._timeIdx = 1--默认第一个
	ChangeValue = self.configData.inc/10
	self.m_editBoxAuct = self:createEditBox(EditBoxType.Auct, self._auctPrice)
	self.m_editBoxBuy = self:createEditBox(EditBoxType.Buy, self._buyPrice)
	self:refreshTimeCheck()
	self:setItem()

	self.ui.m_titleLabel:setString(getLang('6000039'))--6000039 	上架商品
	self.ui.m_lblRate:setString(getLang('6000047', (self.configData.tax/10)..'%'))--6000047 	商品卖出税率：{0}
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAddBuy, '+'..ChangeValue..'%')
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCutBuy, '-'..ChangeValue..'%')
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAddAuct, '+'..ChangeValue..'%')
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCutAuct, '-'..ChangeValue..'%')
	self.control:setAuctionItem(self.ui.m_sprItem1)
	self.control:setAuctionItem(self.ui.m_sprItem2)
	self.control:setAuctionItem(self.ui.m_sprItem3)
	self.control:setAuctionItem(self.ui.m_sprItem4)
	self.control:setAuctionItem(self.ui.m_sprItem5)
	for i=1,4 do
		local name = 'm_btnTime'..i
		if self._times[i] then
			self._times[i] = tonumber(self._times[i])
			CCCommonUtilsForLua:setButtonTitle(self.ui[name], self._times[i]..getLang('6000049'))--6000049 	小时
		else
			self.ui[name]:setVisible(false)
		end
	end
	local itemInfo = self.control:getAuctionItemInfo()
	if itemInfo then
		local num = itemInfo:call("getCNT")
		self.ui.m_pointDesc:setString(table.concat({getLang('6000004', num)}))--6000004 	我的阵法点
	end
	--帮助的配置
	--[[
	6000086 	提示标题1
	6000087 	提示内容1
	6000088 	提示标题2
	6000089 	提示内容2
	6000090 	提示标题3
	6000091 	提示内容3
	]]
	self.descConfig = {
		m_sprDes1 = {pos = ccp(-89,	344), name = getLang('6000086'), content = getLang('6000087')},
		m_sprDes2 = {pos = ccp(134,	273), name = getLang('6000088'), content = getLang('6000089')},
		m_sprDes3 = {pos = ccp(-118, -99), name = getLang('6000090'), content = getLang('6000091')},
	}
	self.descNode = CommonItemDescNode:call("create", "", "", false)
    self.descNode:setVisible(false)
    self.ui.m_rootNode:addChild(self.descNode)

	return true
end

function FTAuctionPutOnInfo:setItem(  )
	--设置显示道具
	self:setNormalPros({icon = self.ui.m_icon, 
		bg = self.ui.m_kuang_bg, 
		name_pos = self.ui.m_name,}, self._ftObj)
end

function FTAuctionPutOnInfo:updateView(  )
	--刷新界面
	local minAuctPrice = tonumber(self._info.minAuctPrice)
	local minBuyPrice = tonumber(self._info.minBuyPrice)
	self.ui.m_desPriceAuct:setString(minAuctPrice)
	self.ui.m_desPriceBuy:setString(minBuyPrice)
	local fix_init_price = tonumber(self.configData.fix_init_price)
	local minValue = math.ceil(minBuyPrice*fix_init_price/100)
	minAuctPrice = math.max(minValue, minAuctPrice)
	self._buyPrice = minBuyPrice
	self._auctPrice = minAuctPrice
	self.m_editBoxAuct:setText(minAuctPrice)
	self.m_editBoxBuy:setText(minBuyPrice)
	self:refreshRateFee()
end

function FTAuctionPutOnInfo:createEditBox(tpe, value)
	local editSize = self.ui['m_inputNode'..tpe]:getContentSize()
	-- 输入框
	self.ui['m_inputBg'..tpe]:removeFromParent()
	local editBox = CCEditBox:create(editSize, self.ui['m_inputBg'..tpe]) -- 输入框尺寸，背景图片
	editBox:setPosition(cc.p(editSize.width / 2, editSize.height / 2))
	editBox:setAnchorPoint(cc.p(0.5, 0.5))
	editBox:setFontColor(cc.c3b(0, 0, 0))
	self.ui['m_inputNode'..tpe]:addChild(editBox)
	editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE) -- 输入键盘返回类型，done，send，go等
	editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) -- 输入模型，如整数类型，URL，电话号码等，会检测是否符合
	editBox:setMaxLength(10)
	local function editCB1(strEventName,pSender)
		if tostring(pSender) == "began" then
			-- 光标进入，选中全部内容
		elseif tostring(pSender) == "ended" then
			-- 当编辑框失去焦点并且键盘消失的时候被调用
		elseif tostring(pSender) == "return" then
			-- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
			self:editBoxTextChanged(editBox:getText(), editBox)
		elseif tostring(pSender) == "changed" then
			-- 输入内容改变时调用
			-- self:editBoxTextChanged(editBox:getText(), editBox)
		end
	end
	editBox:registerScriptEditBoxHandler(editCB1)
	editBox:setText(value)
	return editBox
end

function FTAuctionPutOnInfo:editBoxTextChanged( text, editBox )
	-- body
	if editBox == self.m_editBoxAuct then
		self:checkAuctValid()
	elseif editBox == self.m_editBoxBuy then
		self:checkBuyValid()
	end
end

function FTAuctionPutOnInfo:checkBuyValid(  )
	-- 6000071 	该价格低于竞拍价，操作无效
	local nowValue = tonumber(self.m_editBoxBuy:getText())
	if not nowValue or nowValue<0 then
		nowValue = 0
	end
	if nowValue>MAX_VALUE then
		nowValue = MAX_VALUE
	end
	if nowValue ~=0 and nowValue<self._auctPrice then
		LuaController:flyHint("", "", getLang('6000071'))
		nowValue = self._buyPrice
	end
	self.m_editBoxBuy:setText(nowValue)
	self._buyPrice = nowValue
end

function FTAuctionPutOnInfo:checkAuctValid(  )
	--6000070 	该价格已经超过了一口价，操作无效
	local nowValue = tonumber(self.m_editBoxAuct:getText())
	if not nowValue or nowValue<0 then
		nowValue = 0
	end
	if nowValue>MAX_VALUE then
		nowValue = MAX_VALUE
	end
	if self._buyPrice>0 then
		if nowValue>self._buyPrice then
			LuaController:flyHint("", "", getLang('6000070'))
			nowValue = self._auctPrice
		end
	end
	self.m_editBoxAuct:setText(nowValue)
	self._auctPrice = nowValue

	self:refreshRateFee()
end

function FTAuctionPutOnInfo:refreshTimeCheck(  )
	-- 时间选中
	for i = 1, 4 do
		local btn = self.ui['m_btnTime'..i]
		btn:setEnabled(i~=self._timeIdx)
	end
	self:refreshRateFee()
end

function FTAuctionPutOnInfo:refreshRateFee(  )
	-- 刷新手续费
	local timeRate = self.configData.sell_coin[self._timeIdx]
	timeRate = tonumber(timeRate)
	local fixCoin = self.configData.sell_fix_coin[self._timeIdx]
	fixCoin = tonumber(fixCoin) or 0
	local fee = fixCoin+timeRate*self._auctPrice/1000
	fee = math.ceil(fee)
	self.ui.m_rateFee:setString(fee)
end

function FTAuctionPutOnInfo:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y

	for k,v in pairs(self.descConfig) do
		local tNode = self.ui[k]
		if isTouchInside(tNode, x, y) then
			self.descNode:call("setItemNameAndContent", v.name, v.content)
			self.descNode:setPosition(v.pos)
			self.descNode:setVisible(true)
			break
		end
	end
	return true
end

function FTAuctionPutOnInfo:onTouchMoved( ... )
	-- body
end

function FTAuctionPutOnInfo:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_touchNode, self.touchBeganX, self.touchBeganY)) then
		PopupViewController:call("removePopupView", self)
	end
	self.descNode:setVisible(false)
end

function FTAuctionPutOnInfo:onClickGet( ... )
	-- 获取阵法点
	local itemInfo, itemId = self.control:getAuctionItemInfo()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
	if view then
		PopupViewController:call("addPopupView", view)
    end
end

function FTAuctionPutOnInfo:onClickClose( ... )
	self:call("closeSelf")
end

function FTAuctionPutOnInfo:onClickAddBuy( ... )
	-- 一口价+
	local nowValue = tonumber(self.m_editBoxBuy:getText())
	if nowValue == 0 then
		nowValue = 150
	else
		nowValue = math.ceil(nowValue*(1+ChangeValue/100))
	end
	self.m_editBoxBuy:setText(nowValue)
	self:checkBuyValid()
end
function FTAuctionPutOnInfo:onClickCutBuy( ... )
	-- body
	local nowValue = tonumber(self.m_editBoxBuy:getText())
	nowValue = math.floor(nowValue/(1+ChangeValue/100))
	self.m_editBoxBuy:setText(nowValue)
	self:checkBuyValid()
end
function FTAuctionPutOnInfo:onClickAddAuct( ... )
	-- 竞拍价格+
	local nowValue = tonumber(self.m_editBoxAuct:getText())
	if nowValue == 0 then
		nowValue = 100
	else
		nowValue = math.ceil(nowValue*(1+ChangeValue/100))
	end
	self.m_editBoxAuct:setText(nowValue)
	self:checkAuctValid()
end
function FTAuctionPutOnInfo:onClickCutAuct( ... )
	-- body
	local nowValue = tonumber(self.m_editBoxAuct:getText())
	nowValue = math.floor(nowValue/(1+ChangeValue/100))
	self.m_editBoxAuct:setText(nowValue)
	self:checkAuctValid()
end

function FTAuctionPutOnInfo:onClickTime( pSender )
	local tag = pSender:getTag()
	self._timeIdx = tonumber(tag)
	self:refreshTimeCheck()
end

function FTAuctionPutOnInfo:onClickPutOn( ... )
	--上架
	if(self._auctPrice<=0) then
		LuaController:flyHint("", "", getLang('6000085'))--6000085 	竞拍价格不能为0
		return
	end
	if(self._buyPrice<=0) then
		LuaController:flyHint("", "", getLang('6200011'))--6200011=一口价不能设置为0
		return
	end

	if(self._auctPrice == self._buyPrice) then
		LuaController:flyHint("", "", getLang('6100014'))--6100014=竞拍价不能和一口价相等
		return
	end
	if(self._buyPrice>=0) then
		--6100018=竞拍价不能低于一口价的30%
		local fix_init_price = tonumber(self.configData.fix_init_price)
		local minBuyPrice = math.ceil(fix_init_price/100*self._buyPrice)
		if self._auctPrice<minBuyPrice then
			LuaController:flyHint("", "", getLang('6100018', fix_init_price))
			return
		end
	end
	--检查费用
	local free = self.ui.m_rateFee:getString()
	if not self.control:checkAuctionItemEnough(free) then
		return
	end
	
	self:reqPutOn(free, self._auctPrice, self._buyPrice, self._times[self._timeIdx])
end

function FTAuctionPutOnInfo:reqPutOn(free, auctPrice, buyPrice, time )
	-- 请求上架
	--6000097={0}白金币将被扣除，是否确定上架？
	--6100039={0}即将上架，竞拍价{1}，一口价{2}，上架手续费{3},以及如果提前下架需要支持一定比例的手续费，是否确认上架？
	local ftQua = self:getColorsDialogByQuality(self._ftObj.baseConfig.quality)
	ftQua = getLang(ftQua)
	local ftName = self:getFTName(self._ftObj.baseConfig.group)
	ftName = ftQua..getLang(ftName)
	local fee = self.ui.m_rateFee:getString()
	YesNoDialog:call("showYesDialog", getLang("6100039", ftName, auctPrice, buyPrice, fee), false, cc.CallFunc:create(function ( ... )
		local cmd = self.control:getAuctionCmd()
		cmd:reqPutOn(self._ftObj.uuid, auctPrice, buyPrice, time)
		self:call("closeSelf")

		PopupViewController:call("goBackPopupView")
	end), false)
end

function FTAuctionPutOnInfo:onGetInfo( tbl )
	self._info = tbl
	self:updateView()
end

function FTAuctionPutOnInfo:reqGetPutOnInfo(  )
	local AuctionType = FormationTrainCtr.AuctionType
	local cmd = self.control:getAuctionCmd()
	cmd:reqGetPutOnInfo(self._ftObj.basicId, AuctionType.AuctionFTObj)
end

function FTAuctionPutOnInfo:onEnter(  )
	gNotifierCenter:listen(Events.FTAuctionGetPutOnInfo, self.onGetInfo, self)
	self:reqGetPutOnInfo()
end

function FTAuctionPutOnInfo:onExit(  )
	gNotifierCenter:ignore(Events.FTAuctionGetPutOnInfo, self.onGetInfo, self)
end

return FTAuctionPutOnInfo