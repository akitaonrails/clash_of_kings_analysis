-- @Author:fenghaibin 
-- @Date: 2020-12-24
-- @Description: 钜惠返利 cell

local BigRebateCell = class("BigRebateCell", cc.TableViewCell)

function BigRebateCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"BigRebateCell.ccbi",0,nil,true,
    {'onClickReward'})
    self:initCell()
end

function BigRebateCell:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.WelfareIntegrate.BigRebate.BigRebateMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function BigRebateCell:initCell()
    local touchLayer = cc.Layer:create()
    self.ui.m_touchNode:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        	return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
    self.ui.m_btnReward:setSwallowsTouches(true)
end

function BigRebateCell:refreshCell( info, idx )
    self.idx = idx
    self.m_data = info
    self.ui.timeSign:setVisible(false)
    self.ui.m_sprRemainNode:setVisible(false)
    self.ui.m_lblTime:setPositionX(320)
    self.ui.m_nodeUp:setPositionY(0)
    self.ui.m_lblTitle1:setPositionY(130)
    self.ui.m_btnReward:setEnabled(false)
    if not string.isNilOrEmpty(info.rebateDay) then
        self.ui.m_sprRemainNode:setVisible(true)
        self.ui.m_lblTitleRemain:setString(getLang('52092007', info.rebateDay))
        local curTime = getTimeStamp()
        local rebateDay = tonumber(info.rebateDay)
        if rebateDay > 0 then
            local nexTime = tonumber(info.nextRebateTime) / 1000
            if nexTime < curTime then
                self.ui.timeSign:setVisible(false)
                self.ui.m_lblTime:setString(getLang('9000054'))
                self.ui.m_btnReward:setEnabled(true)
            end
        else
            self.ui.timeSign:setVisible(false)
            self.ui.m_lblTime:setString(getLang('9700329'))
            self.ui.m_btnReward:setEnabled(false)
        end
    end

    local sprName = table.concat({'BigRebate_',tostring(idx + 1),'.png'})
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprName)
    if sf then
        self.ui.m_touchNode:setSpriteFrame(sf)
        if idx == self:getMgrIns():getMaxCellIdx() then
            self.ui.m_nodeUp:setPositionY(70)
            self.ui.m_lblTitle1:setPositionY(120)
        end
    end

    if info.giftId then
        local exchangeData = LiBaoController.getInstance():getGoldExchangeItemById(info.giftId)
        self.m_exchangeData = exchangeData
        if not table.isNilOrEmpty(exchangeData) then
            local canBuyTime = self:getMgrIns():getCanBuyTime()
            local nowtime = getTimeStamp()
            if canBuyTime > nowtime then
                self.ui.m_btnReward:setEnabled( true )
                local newPrice = LuaController:call("getDollarString", exchangeData.dollar, exchangeData.product_id)
                self.ui.m_lblTime:setString(getLang('101245', newPrice))
            else
                self.ui.m_lblTime:setString(getLang('681009'))    --681009=已结束
            end
        end
        local name_id = self:getMgrIns():getNameByExchangeId(info.giftId)
        self.ui.m_lblTitle1:setString(getLang(name_id))
    end

    local rwdData = {}
    local startPosx = 0
    local itemTbl = string.splitNSep(info.hotItem, ';,')
    for _,v in ipairs(itemTbl) do
        local firstItem_cp = utils.getExtendClass( 'itemComponent' ):create(nil, '1', v[1])
        local iconName = firstItem_cp:getIcon()
        table.insert(rwdData, { 
            ["icon"] = iconName,
            ["num"] = v[2],
        })
    end
    self.ui.m_nodeNew:removeAllChildren()
    for idx, data in ipairs(rwdData) do
        if math.mod(idx, 4) == 0 then
            startPosx = 10
        end
        local twidth = 80
        local numLabel = cc.Label:createWithSystemFont(data.num , "Helvetica", 18, cc.size(0.0,0))
        numLabel:setColor(cc.c3b(255, 228, 0))
        numLabel:setAnchorPoint(ccp(0, 0.5))
        local pos_y = idx > 3 and -30 or 5
        numLabel:setPosition(-twidth-startPosx+2, pos_y)
        self.ui.m_nodeNew:addChild(numLabel)
        startPosx = startPosx + twidth
        local icon = CCLoadSprite:createSprite(data.icon, CCLoadSpriteType.CCLoadSpriteType_GOODS)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 36, true)
        icon:setAnchorPoint(ccp(1, 0.5))
        icon:setPosition(-startPosx, pos_y)
        self.ui.m_nodeNew:addChild(icon)
        startPosx = startPosx + 55
    end
end

function BigRebateCell:onTouchBegan( x,y )
    if isTouchInside(self.ui.m_touchNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function BigRebateCell:onTouchMoved(x, y)
end

function BigRebateCell:onTouchEnded( x,y )
    if ccpDistance(self.touchPoint, ccp(x ,y)) > 10 then 
    	return 
    end
    self:showLibaoData()
end

function BigRebateCell:showLibaoData()
    local rwdData = self:getMgrIns():getRewards(self.m_data.reward) or {}
    local viewClass = Drequire("game.WelfareIntegrate.BigRebate.BigRebatePopView")
    local view = viewClass:create(self.m_data.giftId, rwdData.data)
    PopupViewController:addPopupView(view)
end

function BigRebateCell:onClickReward(pSender)
    if utils.delayClickBtn( pSender, 0.5, true ) then
        return
    end
    if self.m_exchangeData and string.isNilOrEmpty(self.m_data.rebateDay) then
        LiBaoController.getInstance():callPayment(self.m_exchangeData.id)
    else
        self:getMgrIns():reqBuyReward(self.m_data.giftId)
    end
end

function BigRebateCell:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.1, false)
end

function BigRebateCell:onExit()
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
end

function BigRebateCell:update()
    local info = self.m_data
    if info and not string.isNilOrEmpty(info.rebateDay) then
        local rebateDay = tonumber(info.rebateDay)
        if rebateDay > 0 then
            local curTime = getTimeStamp()
            local nexTime = tonumber(info.nextRebateTime) / 1000
            local lastTime = nexTime - curTime
            if lastTime > 0 then
                self.ui.m_lblTime:setPositionX(335)
                self.ui.timeSign:setVisible(true)
                self.ui.m_lblTime:setString(format_time(lastTime))
                self.ui.m_btnReward:setEnabled(false)
            else
                self.ui.m_lblTime:setPositionX(320)
                self.ui.timeSign:setVisible(false)
                self.ui.m_lblTime:setString(getLang('9000054'))
                self.ui.m_btnReward:setEnabled(true)
            end
        end
    end
end

return BigRebateCell