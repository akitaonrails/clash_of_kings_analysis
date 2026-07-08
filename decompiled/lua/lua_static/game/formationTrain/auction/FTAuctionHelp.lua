-- @Author: yanwei
-- @Date: 2020-11-19 17:45:27
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-04 10:35:25
-- 阵法拍卖行筛选、自动扫货
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTAuctionHelp = class("FTAuctionHelp", PopupBaseView)
local MAX_VALUE = math.pow(2, 31)-1
local ChangeValue = 10--增减的值
function FTAuctionHelp:create(selects, callback)
    local view = FTAuctionHelp.new()
    Drequire("game.formationTrain.auction.FTAuctionHelp_ui"):create(view, 1)
    if view:initView(selects, callback) then
        return view
    end
end

function FTAuctionHelp:initView(selects, callback)
    self.control = FormationTrainCtr:getInstance()
    self.configModel = self.control:getConfigModel()
    self.auction_dataConfig = self.configModel:getAuctionDataConfig()
    self.auctionModel = self.control:getAuctionModel()
    self.m_selects = self:copySelects(selects) --选中的key
    self.m_callback = callback
    self.m_items = {}--所有button
    self.m_tabIdx = 1
    self.m_checkIdx = 2 --自动购买中选中的条目
    --一键竞拍开关
    if not isFunOpenByKey('ftAuction_auto_auction') then
        self.ui.m_nodeAuct:setVisible(false)
        self.ui.m_nodeBuy:setPositionY(self.ui.m_nodeBuy:getPositionY()+70)
    end

    self:initContent()
    self:refreshTab()
    self.ui.m_titleLabel:setString(getLang('6100036'))--6100036=辅助功能
    self.control:setAuctionItem(self.ui.m_sprItem1)
	self.control:setAuctionItem(self.ui.m_sprItem2)
    self.control:setAuctionItem(self.ui.m_sprItem3)
    self.control:setAuctionItem(self.ui.m_sprItem4)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCutPrice, '-'..ChangeValue)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAddNum, '+'..ChangeValue)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCutPriceAuct, '-'..ChangeValue)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAddNumAuct, '+'..ChangeValue)
    
    self.ui.m_switchNode:setVisible(isFunOpenByKey('ftAuction_autobuy'))
    return true
end

function FTAuctionHelp:refreshTab()
    local contentNodes = {self.ui.m_filterNode, self.ui.m_searchNode}
    for i = 1, 2 do
        self.ui['m_switchBtn'..i]:setEnabled(i ~= self.m_tabIdx)
        contentNodes[i]:setVisible(i == self.m_tabIdx)
    end
end

function FTAuctionHelp:refreshCheck()
    for i = 1, 2 do
        self.ui['m_sprSelect'..i]:setVisible(i == self.m_checkIdx)
    end
end

function FTAuctionHelp:initContent()
    -- 初始化
    self:initFilterContent()
    self:initSearchContent()
end

function FTAuctionHelp:initFilterContent()
    -- 初始化筛选
    self:createFilterBtn("combination", self.ui.m_nSuit)
end

function FTAuctionHelp:initSearchContent()
    -- 初始化自动扫货
    self.m_weekCard, self.m_weekCardLeftTime = self.control:checkQuickBuyCard()
    self.m_nowFreeTimes = self.auctionModel:getLeftQuickBuyNum() --免费玩家扫货次数

    self.m_currPriceAuct = self.auction_dataConfig.quick_buy_min_price
    self.m_editBoxPriceAuct = self:createEditBox('Auct', self.m_currPriceAuct, cc.c3b(0, 0, 0))

    self.m_currPrice = self.auction_dataConfig.quick_buy_min_price
    self.m_editBoxPrice = self:createEditBox('Price', self.m_currPrice, cc.c3b(0, 0, 0))

    self.m_maxNum = self.auction_dataConfig.quick_buy_max_count
    self.m_currNum = 1
    self.m_editBoxNum= self:createEditBox('Num', self.m_currNum)
    self:createSlideBar()
    self.ui.m_numMaxText:setString(self.m_maxNum)
    
    self:refreshCheck()
    self:refreshWeekCard()
    self:refreshCoins()
end

function FTAuctionHelp:createSlideBar(  )
	--滑动条
	local thunmImg = CCLoadSprite:createSprite("ICON_huakuai.png")
	local progImg = CCLoadSprite:createSprite( "PRO_lvse.png") 
	local m_sliderBg = self.ui.m_barNodeSpr
	m_sliderBg:removeFromParent()
    -- m_sliderBg:setVisible(false)
    progImg:setScaleY((self.ui.m_barNode:getContentSize().height - 6) / progImg:getContentSize().height)
	self.m_controlSlider = CCSliderBar:call("createSlider",m_sliderBg,progImg,thunmImg) 
	self.m_controlSlider:call("setProgressScaleX", self.ui.m_barNode:getContentSize().width / progImg:getContentSize().width)
	self.m_controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
	self.m_controlSlider:setPosition(CCPoint(self.ui.m_barNode:getContentSize().width / 2,self.ui.m_barNode:getContentSize().height / 2))
	self.m_controlSlider:setEnabled( true )
	self.m_controlSlider:setMinimumValue( 1 )
	self.m_controlSlider:setMaximumValue(self.m_maxNum)

	--注册
  	local function valueChanged(pSender)
	    self:sliderValueChanged(pSender)
	end
	self.m_controlSlider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)
	self.ui.m_barNode:addChild(self.m_controlSlider)
	self.m_controlSlider:setValue(self.m_currNum)
end

function FTAuctionHelp:sliderValueChanged(pSender)
    -- 滑动条值改变
    self.m_currNum = pSender:getValue()
    self.m_currNum = math.ceil(self.m_currNum)
    self.m_editBoxNum:setText(self.m_currNum)
    self:refreshCoins()
end

function FTAuctionHelp:checkNumValid(value)
    value = tonumber(value) or 0
    if value<=1 then
        value = 0
    end
    if value>self.m_maxNum then
        value = self.m_maxNum
    end
    self.m_currNum = value
    self.m_controlSlider:setValue(value)
end

function FTAuctionHelp:onClickNumCut()
    self:checkNumValid(self.m_currNum-1)
end

function FTAuctionHelp:onClickNumAdd()
    self:checkNumValid(self.m_currNum+1)
end

function FTAuctionHelp:createEditBox(tpe, value, color)
	local editSize = self.ui['m_inputNode'..tpe]:getContentSize()
	-- 输入框
	self.ui['m_inputBg'..tpe]:removeFromParent()
	local editBox = CCEditBox:create(editSize, self.ui['m_inputBg'..tpe]) -- 输入框尺寸，背景图片
	editBox:setPosition(cc.p(editSize.width / 2, editSize.height / 2))
	editBox:setAnchorPoint(cc.p(0.5, 0.5))
	editBox:setFontColor(color or cc.c3b(255, 255, 255))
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

function FTAuctionHelp:editBoxTextChanged(value, editBox)
    -- 输入的num值改变时
    if editBox == self.m_editBoxPrice then
        self:checkPriceValid(value)
    elseif editBox == self.m_editBoxPriceAuct then
        self:checkPriceAuctValid(value)
    else
        self:checkNumValid(value)
    end
end

function FTAuctionHelp:checkPriceValid(value)
    -- 检查 输入的价格是否合法
    value = tonumber(value) or 0
    local minPrice = self.auction_dataConfig.quick_buy_min_price
    if value<minPrice then
        value = minPrice
    end
    local maxPrice = self.auction_dataConfig.quick_buy_max_price
    if value>maxPrice then
        value = maxPrice
    end
    self.m_editBoxPrice:setText(value)
    self.m_currPrice = value
    self:refreshCoins()
    return value
end

function FTAuctionHelp:checkPriceAuctValid(value)
    -- 检查 输入的价格是否合法
    value = tonumber(value) or 0
    local minPrice = self.auction_dataConfig.quick_buy_min_price
    if value<minPrice then
        value = minPrice
    end
    local maxPrice = self.auction_dataConfig.quick_buy_max_price
    if value>maxPrice then
        value = maxPrice
    end
    self.m_editBoxPriceAuct:setText(value)
    self.m_currPriceAuct = value
    self:refreshCoins()
    return value
end

function FTAuctionHelp:onClickCutPrice()
    local nowValue = self.m_currPrice
	nowValue = nowValue-ChangeValue
	self:checkPriceValid(nowValue)
end

function FTAuctionHelp:onClickAddPrice()
    local nowValue = self.m_currPrice
	if nowValue < 10 then
		nowValue = 10
	else
		nowValue = nowValue+ChangeValue
	end
	self:checkPriceValid(nowValue)
end

function FTAuctionHelp:onClickCutPriceAuct()
    local nowValue = self.m_currPriceAuct
	nowValue = nowValue-ChangeValue
	self:checkPriceAuctValid(nowValue)
end

function FTAuctionHelp:onClickAddPriceAuct()
    local nowValue = self.m_currPriceAuct
	if nowValue < 10 then
		nowValue = 10
	else
		nowValue = nowValue+ChangeValue
	end
	self:checkPriceAuctValid(nowValue)
end

function FTAuctionHelp:onClickCheck(pSender)
    local tag = pSender:getTag()
    if tag == self.m_checkIdx then
        return
    end
    self.m_checkIdx = tag
    self:refreshCheck()
    self:refreshCoins()
end

function FTAuctionHelp:getCurrentPrice(  )
    -- 当前选择的单价
    if self.m_checkIdx == 1 then
        return self.m_currPriceAuct
    end
    return self.m_currPrice
end

function FTAuctionHelp:refreshCoins()
    local price = self:getCurrentPrice()
    local needNum = self.m_currNum*price
    local itemInfo = self.control:getAuctionItemInfo()
    local sumNum = itemInfo:call("getCNT")
    self.ui.m_currCoin:setString(sumNum)
    self.ui.m_needCoin:setString(needNum)
    local color = cc.WHITE
    if needNum>sumNum then
        color = cc.RED
    end
    self.ui.m_needCoin:setColor(color)
    return needNum, sumNum
end

function FTAuctionHelp:copySelects( selects )
	-- 深拷贝
	local _res = {}
	local function deepCpy( origin, tbl )
		for k,v in pairs(tbl) do
			if type(v) == 'table' then
				origin[k] = {}
				deepCpy(origin[k], v)
			else
				origin[k] = v
			end
		end
	end
	deepCpy(_res, selects)
	return _res
end

function FTAuctionHelp:createFilterBtn(key, node)
    -- 创建cell
	local FTFilterBtn = Drequire('game.formationTrain.bag.FTFilterBtn')
	local createBtns = function ( node, data )
		-- 创建button
		local parent = node:getChildByTag(100)
		if not parent or not data then
			return
		end
		local startX = 0
		local startY = -27
		for i,v in ipairs(data) do
			local btn = FTFilterBtn:create(key, v, self.m_selects)
			parent:addChild(btn)
			local idx1 = math.floor((i-1)/4)
			local idx2 = (i-1)%4
			local x = startX+idx2*130
			local y = startY-idx1*60
			btn:setPosition(ccp(x, y))
			self.m_items[#self.m_items+1] = btn
		end
    end
    local ViewConfig = {
        combination = {--套装
            1,2,3,4--,5,6,7,8 --如果回到8个，需要同步修改ccb中节点尺寸
        },
    }
    local data = ViewConfig[key]
	node:setVisible(true)
	createBtns(node, data)
end

function FTAuctionHelp:refreshWeekCard()
    -- 刷新周卡UI
    -- self.m_weekCard
    self.m_editBoxNum:setTouchEnabled(self.m_weekCard)
    self.m_controlSlider:setEnabled(self.m_weekCard)
    self.ui.m_btnBuyCard:setVisible(not self.m_weekCard)
    self.ui.m_leftTime:setVisible(self.m_weekCard)
    self.ui.m_layerBlack:setVisible(not self.m_weekCard)
    self.ui.m_leftNum:setVisible(not self.m_weekCard)
    self.ui.m_subBtn:setEnabled(self.m_weekCard)
    self.ui.m_addBtn:setEnabled(self.m_weekCard)
    if not self.m_weekCard then
        self.ui.m_leftNum:setString(getLang('180116', self.m_nowFreeTimes))--180116=剩余次数：{0}
    else
        --6200035=自动购买功能还可以使用{0}天{1}小时
        local day = math.floor(self.m_weekCardLeftTime/(24*3600))
        local hour = math.floor((self.m_weekCardLeftTime-day*24*3600)/3600)
        Dprint('day:'..day..' hour:'..hour)
        self.ui.m_leftTime:setString(getLang('6200035', day, hour))
    end
end

function FTAuctionHelp:checkFreeLevel(  )
	-- 检查免费玩家搜索开启等级
	local openLevel = self.auction_dataConfig.quick_buy_free_level
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv>=openLevel then
    	return true
    end
    return false
end

function FTAuctionHelp:onClickOK( ... )
	-- 点击确定
	if self.m_callback then
		self.m_callback(self.m_selects)
	end
	self:onClickClose()
end

function FTAuctionHelp:onClickClose(  )
	-- 关闭
	PopupViewController:call("removePopupView", self)
end

function FTAuctionHelp:onClickClear(  )
	-- 清空
	self.m_selects = {}
	for i,item in ipairs(self.m_items) do
		item:reset(self.m_selects)
	end
end

function FTAuctionHelp:onSwitch1Click()
    self.m_tabIdx = 1
    self:refreshTab()
end

function FTAuctionHelp:onSwitch2Click()
    self.m_tabIdx = 2
    self:refreshTab()
end

function FTAuctionHelp:onClickSearch()
    --开始搜索
    --判断白金币
    local price = self:getCurrentPrice()
    local needNum = price*self.m_currNum
    if not self.control:checkAuctionItemEnough(needNum) then
        return
    end
    
    --判断付费免费
    if not self.m_weekCard then
        --城堡等级
        if not self:checkFreeLevel() then
            --城堡等级不够
            local openLevel = self.auction_dataConfig.quick_buy_free_level
            LuaController:flyHint("", "", getLang("6100037", openLevel))--6100037=城堡等级不足，最低需要{0}级城堡
            return
        end
        if self.m_nowFreeTimes<=0 then
            --没有免费次数了 169948=剩余次数不足
             LuaController:flyHint("", "", getLang("169948"))
            return
        end
        local cmdManager = self.control:getAuctionCmd()
        local flush = 2
        if self.m_checkIdx == 1 then
            flush = 3
        end
        cmdManager:reqAuctionAllCmd(flush, FormationTrainCtr.AuctionType.AuctionFTObj, price)
        self:onClickClose()
        return
    end
    --付费玩家
    local view = Drequire('game.formationTrain.auction.FTAuctionSearchResult'):create(self.m_checkIdx, price, self.m_currNum)
    PopupViewController:addPopupView(view)
end

function FTAuctionHelp:onClickBuyCard()
    -- 购买月卡
    PopupViewController:call("removeAllPopupView")
    local params = {}
	params.firstViewKey = "integrateMonthCard"
	local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
	PopupViewController:addPopupInView(view)
end

function FTAuctionHelp:onClickGet(  )
    -- 获取阵法点
    local itemInfo, itemId = self.control:getAuctionItemInfo()
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
    if view then
        PopupViewController:call("addPopupView", view)
    end
end

function FTAuctionHelp:onEnter(  )
	registerScriptObserver(self,self.refreshCoins, MSG_TOOL_CHANGE)
end

function FTAuctionHelp:onExit(  )
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)

	gNotifierCenter:printEvents()
end

return FTAuctionHelp