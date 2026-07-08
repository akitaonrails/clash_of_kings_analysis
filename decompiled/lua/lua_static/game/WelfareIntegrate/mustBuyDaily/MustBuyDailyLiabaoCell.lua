-- @Author:fenghaibin 
-- @Date: 2020-01-06
-- @Description: 每日必买礼包cell

local MustBuyDailyLibaoCell = class("MustBuyDailyLibaoCell", function()
    return cc.Layer:create()
end)
MustBuyDailyLibaoCell.__index = MustBuyDailyLibaoCell

function MustBuyDailyLibaoCell:ctor()
    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
end

function MustBuyDailyLibaoCell:create(idx, selectEvent, listNode)
    local cell = MustBuyDailyLibaoCell.new()
    Drequire("game.WelfareIntegrate.mustBuyDaily.MustBuyDailyLiabaoCell_ui"):create(cell)
    cell.idx = idx
    cell:initParticle()
    cell:initLocalData()

    cell.selectEvent = selectEvent
    cell.selectEvent:add(function() return cell:onSelect() end ,cell)
    cell.listNode = listNode

    return cell
end

function MustBuyDailyLibaoCell:initParticle()
    self.ui.m_particleNode:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    for index = 1,8 do
        local particle = ParticleController:call("createParticleForLua", plistPath..'fangzhenlp_'..index)
        if particle then
            particle:setDuration(-1)
            particle:setLife(2)
            particle:setContentSize( cc.size(9999, 9999) )
            self.ui.m_particleNode:addChild(particle)
        end
    end
end

function MustBuyDailyLibaoCell:onSelect( )
    if self.selectCb(self.idx) then
        self.ui.m_particleNode:setVisible( true )
        self.ui.m_showPic:setVisible( true )
    else
        self.ui.m_particleNode:setVisible( false )
        self.ui.m_showPic:setVisible( false )
    end
end

function MustBuyDailyLibaoCell:refreshCell(info , idx, selectCb)
    self.info = info
    local buyTimes = tonumber(self.info.alreadyBuyTimes)
    local allTimes = tonumber(self.info.allBuyTimes)
    if buyTimes < allTimes then
        self.ui.m_completedPic:setVisible( false )
    else
        self.ui.m_completedPic:setVisible( true )
    end   

    self.selectCb = selectCb
    self:onSelect()
    self:initLibaoIcon()
end

function MustBuyDailyLibaoCell:initLocalData()
    self.localDatas = CCCommonUtilsForLua:getGroupByKey("every_day_must_buy")
end

function MustBuyDailyLibaoCell:initLibaoIcon( )
    local localInfo = table.find( self.localDatas, function ( cur )
        return cur.exchange_id == self.info.exchangeId
    end )

    if table.isNilOrEmpty( localInfo ) then return end
    local picFrame = localInfo.icon
    local res_ready = CCLoadSprite:call("getSF", picFrame)
    if not res_ready then
        CCLoadSprite:call("loadDynamicResourceByName", "goods")
        res_ready = CCLoadSprite:call("getSF", picFrame)
    end
    
    if res_ready then
        self.ui.m_libaoIcon:setSpriteFrame(res_ready)
    end
end

function MustBuyDailyLibaoCell:onTouchBegan(x, y)
    if isTouchInside(self.listNode, x, y) and isTouchInside(self.ui.m_touchNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function MustBuyDailyLibaoCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x ,y)) > 10 then return end
    local tbl = { ["index"] = self.idx, }
    self.selectEvent:emit(tbl)
end

return MustBuyDailyLibaoCell