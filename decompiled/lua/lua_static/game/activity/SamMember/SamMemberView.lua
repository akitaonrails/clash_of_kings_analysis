-- @Author:fenghaibin 
-- @Date: 2021-09-29
-- @Description: 山姆会员活动 主页面

local SamMemberView = class("SamMemberView", PopupBaseView)

local SHOP_NUM = 3
function SamMemberView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"SamMemberView.ccbi",0,nil,true,
    {"onClickBtnFaq", "onClickRate", 'onBtnTab1', 'onBtnTab2', 'onBtnTab3', 'onBtnBuy1', 'onBtnBuy2', 'onBtnBuy3', 
    'onBtnVipCard1','onBtnVipCard2','onBtnVipCard3','onClickBuyAll','onBtnRefresh','onBtnBuyDiamond'})
	self:initView()
end

function SamMemberView:initView()
    self.m_curTabIdx = 1
    self:resetTabBtn()
    self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshView,self)
    self:initTableView()
    self:initStaticTxt()
    self:initAnimAndParNode( )
    self:getMgrIns():reqData()
    utils.attachBackFrom(self,self:getMgrIns():getActId())
    return true
end

function SamMemberView:initStaticTxt()
    local staticTextArr = {
		{self.ui.m_headTxt, '60000009'},
        {self.ui.m_vipName1, '60000011'},
        {self.ui.m_vipName2, '60000012'},
        {self.ui.m_vipName3, '60000013'},
        {self.ui.m_shopDes, '60000018'},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2]))
	end

    local buttonTextArr = {
		{self.ui.m_buyAllBtn, "60000024"},
        {self.ui.m_rateBtn, "60000031"},
        {self.ui.m_tabButton1, "60000021"},
        {self.ui.m_tabButton2, "60000022"},
        {self.ui.m_tabButton3, "60000023"},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end
end

function SamMemberView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.SamMember.SamMemberMgr").getInstance()
    end
    return self.m_mgrIns
end

--特殊特效动画在这里添加
function SamMemberView:initAnimAndParNode( )
    local colorMap = self:getParticleRedColor()
    for index = 1, SHOP_NUM do
        local nodeName = "m_parNode" .. tostring(index)
        for i = 1, 2 do
            local pname = string.format("Achievement_%d", i)
            local particle = ParticleController:call("createParticle", pname)
            if particle then 
                self.ui[nodeName]:addChild(particle)
            end
            local v = colorMap[i]
            if (#v ~= 8) then return end
            local sColor = cc.c4f(v[1], v[2], v[3], v[4])
            particle:setStartColor(sColor)
            local eColor = cc.c4f(v[5], v[6], v[7], v[8])
            particle:setEndColor(eColor)
        end

        local redDot = utils.getExtendClass("redDot"):create()
        local basename = "m_redDotBase" .. tostring(index)
        self.ui[basename]:addChild(redDot)
        self.ui[basename]:setVisible(false)
    end
end

function SamMemberView:getParticleRedColor()
	local colorMap = {}
	local color1 = "255,100,0,100,0,0,0,0"
    local color2 = "200,50,0,100,5,0,10,0"
    local strVec = string.split(color1, ",")
    local floVec = {}
    for i = 0, #strVec - 1, 1 do
    	floVec[#floVec + 1] = tonumber(strVec[i + 1]) / 255
    end
    colorMap[1] = floVec
    local strVec = string.split(color2, ",")
    local floVec2 = {}
    for i = 0, #strVec - 1, 1 do
    	floVec2[#floVec2 + 1] = tonumber(strVec[i + 1]) / 255
    end
    colorMap[2] = floVec2
    return colorMap
end

function SamMemberView:refreshView(data)
    if not table.isNilOrEmpty(data) then
        self.m_data = data
    end

    if not self.m_hadInit then
        self.m_hadInit = true
        local para1 = luaXmlController:getPropByIdGroup("activity_panel", self:getMgrIns():getActId(), "para1")
        -- local para1 = '5;2;1'
        local discountTbl = string.split(para1,';')
        for i = 1, SHOP_NUM do
            local shopData = self:getMgrIns():getShopDataByIndex(i)
            local discountDesName = 'm_discountDes' .. tostring(i)
            self.ui[discountDesName]:setString(getLang('60000017', discountTbl[i]))
            self:refreshRedDots(i)
        end 
    end

    local currComp = utils.getExtendClass( "currencyComponent" ):create(nil, '2')
    -- self.ui.m_diamondNum:setString(CC_CMDITOA(currComp:getNum()))
    self.ui.m_diamondNum:setString(currComp:getNum())

    local curShopData = self:getMgrIns():getShopDataByIndex(self.m_curTabIdx)
    self.ui.m_buyAllBtn:setEnabled(curShopData.hasBuy == '1')

    self:refreshVipBtns()
    self.m_tableView:reloadData()
end

function SamMemberView:refreshRedDots(idx)
    local curTime = getTimeStamp()
    local saveKey = 'SamMember_Preview_key' .. tostring(idx)
    local markTime = cc.UserDefault:getInstance():getIntegerForKey(saveKey, 0)
    local redBaseName = "m_redDotBase" .. tostring(idx)
    self.ui[redBaseName]:setVisible(curTime > markTime)
end

function SamMemberView:refreshVipBtns()
    if table.isNilOrEmpty(self.m_data) then
        return 
    end
    local curTime = getTimeStamp() * 1000
    for i = 1, SHOP_NUM do
        local shopData = self:getMgrIns():getShopDataByIndex(i)
        local buyButton = "m_buyButton" .. tostring(i)
        local goldNode = "m_coinSpr" .. tostring(i)
        local timeSprNode = "m_timeSign" .. tostring(i)
        local nodeName = "m_parNode" .. tostring(i)
        self.ui[buyButton]:setEnabled(false)
        self.ui[nodeName]:setVisible(shopData.hasBuy == '1')
        self.ui[goldNode]:setVisible(false)
        if shopData.hasBuy == '0' then
            self.ui[timeSprNode]:setVisible(false)
            local buyEndTime = atoi(self:getMgrIns():getCurDataMem('buyVipEndTime'))
            -- local buyEndTime = curTime - 1
            if buyEndTime <= curTime then
                -- 9461162=购买已结束
                CCCommonUtilsForLua:setButtonTitle(self.ui[buyButton], getLang('9461162'))
            elseif shopData.cost ~= '-1' then
                self.ui[buyButton]:setEnabled(true)
                self.ui[goldNode]:setVisible(true)
                CCCommonUtilsForLua:setButtonTitle(self.ui[buyButton], shopData.cost)
            else
                local exchangeData = LiBaoController.getInstance():getGoldExchangeItemById(shopData.exchangeId)
                if not table.isNilOrEmpty(exchangeData) then
                    self.ui[buyButton]:setEnabled(true)
                    local newPrice = LuaController:call("getDollarString", exchangeData.dollar, exchangeData.product_id)
                    CCCommonUtilsForLua:setButtonTitle(self.ui[buyButton], newPrice)
                else
                    CCCommonUtilsForLua:setButtonTitle(self.ui[buyButton], getLang('5600250'))
                end
            end
        elseif not self.m_hadInitUpdate then
            self.m_hadInitUpdate = true
            self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0, false)
        end
    end 
end

function SamMemberView:tryStopUpdate()
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
end

function SamMemberView:update()
    if table.isNilOrEmpty(self.m_data) then
        return 
    end
    local curTime = getTimeStamp()
    for i = 1, SHOP_NUM do
        local shopData = self:getMgrIns():getShopDataByIndex(i)
        if shopData.hasBuy == '1' then
            local lblTimeTxt = "m_lblTime" .. tostring(i)
            local buyButton = "m_buyButton" .. tostring(i)
            local timeSprNode = "m_timeSign" .. tostring(i)

            local shopEndTime = math.floor(atoi(shopData.shopEndTime) / 1000)
            local lastTime = shopEndTime - curTime
            if lastTime > 0 then
                self.ui[timeSprNode]:setVisible(true)
                self.ui[lblTimeTxt]:setString(format_time(lastTime))
                CCCommonUtilsForLua:setButtonTitle(self.ui[buyButton], '')
            else
                self.ui[timeSprNode]:setVisible(false)
                self.ui[lblTimeTxt]:setString('')
                CCCommonUtilsForLua:setButtonTitle(self.ui[buyButton], getLang('60000102'))
            end
        end
    end

    local curShopData = self:getMgrIns():getShopDataByIndex(self.m_curTabIdx)
    if curShopData.hasBuy == '1' then
        local curShopEndTime = math.floor(atoi(curShopData.shopEndTime) / 1000)
        local curShopEnd = curShopEndTime < curTime
        self.ui.m_buyAllBtn:setEnabled(not curShopEnd )
    end
end

function SamMemberView:initTableView( )
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_listNode:removeAllChildren()
    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    -- self.m_tableView.m_tableView:setBounceable(false)
    self.ui.m_listNode:addChild(self.m_tableView)
end

function SamMemberView:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    local curShopData = self:getMgrIns():getShopDataByIndex(self.m_curTabIdx)
    local shopItemList = curShopData.shopItemList
    if luaIdx > #shopItemList then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.activity.SamMember.SamMemberCell"):create() 
    end
    local params = {
        parentIns = self,
        shopItem = shopItemList[luaIdx],
        shopAllData = curShopData,
        curTabIdx = self.m_curTabIdx,
    } 
    cell:refreshCell(params, idx)
    return cell
end

function SamMemberView:numberOfCellsInTableView()
    local curShopData = self:getMgrIns():getShopDataByIndex(self.m_curTabIdx)
    local shopItemList = curShopData.shopItemList
    return shopItemList and math.ceil(#shopItemList / 3) or 3
    -- return 3
end

function SamMemberView:numberOfGridsInCell()
    return 3
end

function SamMemberView:gridSizeForTable()
    return 200, 160
end

function SamMemberView:onCleanup()
    self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshView,self)
end

function SamMemberView:onEnter()
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    local nameId = luaXmlController:getPropByIdGroup("activity_panel", self:getMgrIns():getActId(), "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "60000003"
    end
    self:setTitleName(getLang(nameId))
    UIComponent:call("showPopupView", 4)
    self:updateTimer()
end

function SamMemberView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self:tryStopUpdate()
end

function SamMemberView:payFinished()
    self:getMgrIns():reqData()
end

function SamMemberView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("60000004")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function SamMemberView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    -- 140485=活动倒计时:
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("140485") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_timeActTxt:setString(strTmp)
        else
            self.ui.m_timeActTxt:setString(strTmp .. format_time(last))
            local buyEndTime = atoi(self:getMgrIns():getCurDataMem('buyVipEndTime')) / 1000
            self.ui.m_desBuyTxt:setString(getLang('60000104')) --60000104=会员购买已结束
            local nowtime = getTimeStamp()
            local buyLast = buyEndTime - nowtime
            if buyLast >= 0 then 
                self.ui.m_desBuyTxt:setString(getLang('60000103',format_time(buyLast))) --60000103=距离会员购买结束：{0} 
                if buyLast == 0 and not self.m_hadSetBuyEnd then
                    self.m_hadSetBuyEnd = true
                    self:refreshVipBtns()
                end
            end
        end
    end)
end

function SamMemberView:onClickRate()
    local view = Drequire("game.activity.SamMember.SamMemberPreView"):create()
    PopupViewController:addPopupView(view)
end

function SamMemberView:onBtnTab1(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    self.m_curTabIdx = 1
    self:resetTabBtn()
    self:refreshView()
end

function SamMemberView:onBtnTab2(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    self.m_curTabIdx = 2
    self:resetTabBtn()
    self:refreshView()
end

function SamMemberView:onBtnTab3(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    self.m_curTabIdx = 3
    self:resetTabBtn()
    self:refreshView()
end

function SamMemberView:resetTabBtn()
    self.ui.m_tabButton1:setEnabled(self.m_curTabIdx ~= 1)
    self.ui.m_tabButton2:setEnabled(self.m_curTabIdx ~= 2)
    self.ui.m_tabButton3:setEnabled(self.m_curTabIdx ~= 3)
end

function SamMemberView:onBtnVipCard1(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) or table.isNilOrEmpty(self.m_data) then
        return
    end
    self:showLibaoData(1)
end

function SamMemberView:onBtnVipCard2(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) or table.isNilOrEmpty(self.m_data) then
        return
    end
    self:showLibaoData(2)
end

function SamMemberView:onBtnVipCard3(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) or table.isNilOrEmpty(self.m_data) then
        return
    end
    self:showLibaoData(3)
end

function SamMemberView:showLibaoData(idx)
    local shopData = self:getMgrIns():getShopDataByIndex(idx)
    local rwdData = self:getMgrIns():getRewards(shopData.signReward) or {}
    local params = rwdData.data
    if shopData.exchangeId ~= '-1' then
        local exchangeData = LiBaoController.getInstance():getGoldExchangeItemById(shopData.exchangeId)
        if not table.isNilOrEmpty( exchangeData ) then
            local itemDataTbl = string.splitNSep(exchangeData.item, '|;')
            local rewardData = {}
            table.reverse(itemDataTbl)
            for _,v in ipairs(itemDataTbl) do
                local data = {
                    type = v[3] or "7",
                    value = {
                        id = v[1],
                        num = v[2] or "1"
                    }
                }
                table.insert(rewardData,data)
            end
            params = rewardData
        end
    end
    local viewClass = Drequire("game.WelfareIntegrate.BigRebate.BigRebatePopView")
    local view = viewClass:create('-1', params)
    local txtTbl = {'60000011','60000012','60000013'}
    view.ui.m_titleLabel:setString(getLang(txtTbl[idx]))
    -- view.ui.m_immedLabel:setString(getLang('350112'))
    view.ui.m_desLabel:setString(getLang('350112'))
    PopupViewController:addPopupView(view)

    local saveKey = 'SamMember_Preview_key' .. tostring(idx)
    local endTime = self:getMgrIns():getActivityEndAt()
    cc.UserDefault:getInstance():setIntegerForKey(saveKey, endTime)
    self:refreshRedDots(idx)
end

function SamMemberView:checkAllCanBuyByCount()
    local curShopData = self:getMgrIns():getShopDataByIndex(self.m_curTabIdx)
    local countCostTbl = {}
    local canBuyAll = true
    for k,v in ipairs(curShopData.shopItemList) do
        if atoi(v.remainNum) > 0 then
            local currType = v.payType
            if currType == '1' or currType == '2' then
                countCostTbl[currType] = atoi(countCostTbl[currType]) + atoi(v.cost)
            else
                countCostTbl[v.payItem] = atoi(countCostTbl[v.payItem]) + atoi(v.cost)
            end
        end
    end
    
    if table.isNilOrEmpty(countCostTbl) then
        return false, getLang('9440329')
    end

    local countTxt = ''
    for key, value in pairs(countCostTbl) do
        local currComp = utils.getExtendClass( "currencyComponent" ):create(nil,key)
        if key ~= '1' and key ~= '2' then
            currComp = utils.getExtendClass( "currencyComponent" ):create(nil,'3',key)
        end
        local curNum = currComp:getNum()
        if value > curNum then
            local remindeTxt = getLang("145029",currComp:getName())
            return false, remindeTxt
        else
            -- 52045341={0}金币
            local txtAdd = string.isNilOrEmpty(countTxt) and '' or '+'
            if key == '1' then
                countTxt = table.concat({countTxt, txtAdd, getLang('52045341', value)})
            elseif key == '2' then
                -- 60000041={0}钻石
                countTxt = table.concat({countTxt, txtAdd, getLang('60000041', value)})
            else
                countTxt = table.concat({countTxt, txtAdd, currComp:getName(), value})
            end
        end
    end
    return true, countTxt
end

function SamMemberView:onClickBuyAll(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) or table.isNilOrEmpty(self.m_data) then
        return
    end
    local canBuyAll, countCostTxt = self:checkAllCanBuyByCount()
    if not canBuyAll then
        LuaController:flyHint("", "", countCostTxt)
        return
    end
    local curShopData = self:getMgrIns():getShopDataByIndex(self.m_curTabIdx)
    local cb = function (  )
        self:getMgrIns():reqQuickBuy(curShopData.shopId)
    end
    
    local y_view = utils.getExtendClass("cusYesNoDialog",true).create(getLang("107527"),
    getLang("60000025", countCostTxt),cb,{
        {order=2,title=getLang("52045242")},
        {order=1,title=getLang("9900241")}
    })
    PopupViewController:addPopupView(y_view)
end

function SamMemberView:onBtnBuy1(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) or table.isNilOrEmpty(self.m_data) then
        return
    end
    self:clickBuyOrSign(1)
end

function SamMemberView:onBtnBuy2(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) or table.isNilOrEmpty(self.m_data) then
        return
    end
    self:clickBuyOrSign(2)
end

function SamMemberView:onBtnBuy3(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) or table.isNilOrEmpty(self.m_data) then
        return
    end
    self:clickBuyOrSign(3)
end

function SamMemberView:clickBuyOrSign(idx)
    local shopData = self:getMgrIns():getShopDataByIndex(idx)
    if shopData.hasBuy == '1' then
        self:getMgrIns():reqRwdData(shopData.shopId)
    else
        local curTime = getTimeStamp()
        local activityEndTime = self:getMgrIns():getCurDataMem('activityEndTime')
        local lastTime = math.floor(atoi(activityEndTime) / 1000) - curTime
        local para2 = luaXmlController:getPropByIdGroup("activity_panel", self:getMgrIns():getActId(), "para2")
        -- local para2 = '2'
        local remindeTime = atoi(para2) * Seconds_Per_Day
        if lastTime > remindeTime  then
            self:buyVipCard(idx)
        else
            local cb = function (  )
                self:buyVipCard(idx)
            end
            
            local lastDays = math.ceil(lastTime / Seconds_Per_Day)
            local y_view = utils.getExtendClass("cusYesNoDialog",true).create(getLang("107527"),
            getLang("60000037", lastDays),cb,{
                {order=2,title=getLang("52045242")},
                {order=1,title=getLang("9900241")}
            })
            PopupViewController:addPopupView(y_view)
        end
    end
end

function SamMemberView:buyVipCard(idx)
    local shopData = self:getMgrIns():getShopDataByIndex(idx)
    if shopData.cost ~= '-1' then
        self:getMgrIns():reqBuyVip(shopData.shopId)
    else
        local exchangeData = LiBaoController.getInstance():getGoldExchangeItemById(shopData.exchangeId)
        if not table.isNilOrEmpty(exchangeData) then
            LiBaoController.getInstance():callPayment(exchangeData.id)
        end
    end 
end

function SamMemberView:onBtnRefresh(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) or table.isNilOrEmpty(self.m_data) then
        return
    end
    local curShopData = self:getMgrIns():getShopDataByIndex(self.m_curTabIdx)
    self:getMgrIns():reqRefreshShop(curShopData.shopId)
end

function SamMemberView:onBtnBuyDiamond(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) or table.isNilOrEmpty(self.m_data) then
        return
    end
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
    PopupViewController:call("addPopupView", view)
end

return SamMemberView
