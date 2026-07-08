local MSG_DRAGON_STORE_CHANGE = "msg_dragon_store_change"

local AllStoreDragonView = class("AllStoreDragonView",
    function()
        return cc.Layer:create()
    end
)
AllStoreDragonView.__index = AllStoreDragonView


function AllStoreDragonView:create(viewSize)
 local view = AllStoreDragonView.new()
    Drequire("game.shop.dragonShop.AllStoreDragonView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function AllStoreDragonView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "dragonNpc")
    --触控系列
    local function onTouch(eventType, x, y)  
        if eventType == "began" then
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:registerScriptTouchHandler(onTouch)

    self:initUI()
    return true
end

function AllStoreDragonView:initUI(  )
    --dragon
    local sprScale = 0.5
    local blueSpr = CCLoadSprite:call("createSprite","item1091.png")
    blueSpr:setScale(sprScale)
    self.ui.m_bPicNode:removeAllChildren()
    self.ui.m_bPicNode:addChild(blueSpr)

    local redSpr = CCLoadSprite:call("createSprite","item1125.png")
    redSpr:setScale(sprScale)
    self.ui.m_rPicNode:removeAllChildren()
    self.ui.m_rPicNode:addChild(redSpr) 

    -- self.ui.m_dayLabel:setString(getLang("104950"))
    self.ui.m_timeWords:setString(getLang("102164"))
    
    --ad
    -- self.ui.m_bgPicNode:addChild(CCLoadSprite:createSprite("dragonShopAd.png"))
    -- self.ui.m_lblTitleRefresh:setString(getLang("150330"))
    self.deltaTime = 0

    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.ui.m_descNode:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode

    self.ui.m_descNode:setZOrder(999)
    self:onRefresh()
end

function AllStoreDragonView:onEnter()
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.onRefresh, MSG_DRAGON_STORE_CHANGE)

    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update(0)
end

function AllStoreDragonView:onExit()
    unregisterScriptObserver(self, MSG_DRAGON_STORE_CHANGE)
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function AllStoreDragonView:onRefresh( ref )
    -- local tbl = dictToLuaTable(ref)
    -- dump(tbl , "cjy AllStoreDragonView tbl")

    --方案一：按照旅行商人数据解析
    --tbl
    -- if tbl.goldCost then
    --     self.ui.m_lblRefresh:setString(tbl.goldCost)
    -- end
    -- if tbl.refreshTime then
    --     self.deltaTime = tonumber(tbl.refreshTime) / 1000 - LuaController:call("getTimeStamp")
    --     print("cjy refreshTime " , self.deltaTime , tbl.refreshTime , LuaController:call("getTimeStamp"))
    -- end
    -- if tbl.bestItem then
    --     local sprScale = 0.5
    --     local tempScale = 0.6
    --     if tbl.bestItem.priceType == WorldResourceType.dragonBluePieces then
    --         local blueSpr = CCLoadSprite:call("createSprite","item1091.png")
    --         blueSpr:setScale(sprScale)
    --         self.ui.m_costNode1:addChild(blueSpr)
    --     elseif tbl.bestItem.priceType == WorldResourceType.dragonRedPieces then
    --         local redSpr = CCLoadSprite:call("createSprite","item1125.png")
    --         redSpr:setScale(sprScale)
    --         self.ui.m_costNode1:addChild()
    --     end
    --     local itemId = tostring(string.split(tbl.bestItem.goodsId , ";")[1])
    --     local color = math.tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "color"))
    --     local colorstr = CCCommonUtilsForLua:call("getToolBgByColor", color)
    --     local spr = CCLoadSprite:call("createSprite", colorstr)
    --     spr:setScale(tempScale)
    --     self.ui.m_iconNode:addChild(spr)
    --     local iconStr = CCCommonUtilsForLua:call("getPropById", itemId, "icon") .. ".png"
    --     local spr1 = CCLoadSprite:call("createSprite", iconStr, CCLoadSpriteType.CCLoadSpriteType_GOODS)
    --     spr1:setScale(tempScale)
    --     self.ui.m_iconNode:addChild(spr1)

    --     self.ui.m_iconNumLabel:setString("x" .. string.split(tbl.bestItem.goodsId , ";")[2])
    --     self.ui.m_pLabelTTF23:setString(getLang(CCCommonUtilsForLua:call("getPropById", tostring(itemId), "description")))
    --     self.ui.m_priceLabel1:setString(tbl.bestItem.price)
    --     self.ui.m_hotpriceLabel1:setString(tbl.bestItem.price_hot)
    --     if tonumber(tbl.bestItem.price_hot) <= 0 then
    --         self.ui.m_hotpriceLabel1:setVisible(false)
    --         self.ui.m_hotLineSpr1:setVisible(false)
    --         self.ui.m_priceLabel1:setPositionY(self.ui.m_hotpriceLabel1:getPositionY() + 13)
    --     else
    --         self.ui.m_hotpriceLabel1:setVisible(true)
    --         self.ui.m_hotLineSpr1:setVisible(true)
    --         self.ui.m_priceLabel1:setPositionY(self.ui.m_hotpriceLabel1:getPositionY() + 26)
    --     end
    -- end

    -- if tbl.hotItem then
    local blueItemId = 211095
    local toolInfo = ToolController:call("getToolInfoForLua", blueItemId)
    if toolInfo == nil then
        MyPrint("AllStoreDragonView initUI fail with itemId "..tostring(blueItemId))
    else
        local toolNum = toolInfo:call("getCNT")
        self.ui.m_bNumLabel:setString(toolNum)
    end
    
    local redItemId = 211320
    local toolInfo = ToolController:call("getToolInfoForLua", redItemId)
    if toolInfo == nil then
        MyPrint("AllStoreDragonView initUI fail with itemId "..tostring(redItemId))
    else
        local toolNum = toolInfo:call("getCNT")
        self.ui.m_rNumLabel:setString(toolNum)
    end

    --gold
    -- local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    -- self.ui.m_goldNumLabel:setString(CC_CMDITOA(playerInfo:getProperty("gold")))

    local tbl = ToolController:getSellItemsByScaleType("18")
    if tbl and #tbl > 0 then
        local function _touchFunc(beShow, itemData, x, y)
            if beShow then
                self.descNode:setVisible(true)
                local itemId = tostring(itemData)
                local name = CCCommonUtilsForLua:getPropById(itemId, "name")
                local content = CCCommonUtilsForLua:getPropById(itemId, "description")
                self.descNode:call("setItemNameAndContent", getLang(name), getLang(content))
                local contentSize = self.descNode:getContentSize()
            else
                self.descNode:setVisible(false)
            end
        end
        for k,v in pairs(tbl) do
            v.touchFunc = _touchFunc
            v.parent = self.ui.m_listTableView
        end
        self.ui:setTableViewDataSource("m_listTableView", tbl)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("140218"))
    end
end

function AllStoreDragonView:update(dt)
    --方案1 按照后台时间戳刷新
    -- if self.deltaTime > 0 then
    --     self.deltaTime = self.deltaTime - 1
    --     self.ui.m_timeLabel:setString(format_time(self.deltaTime))
    -- else
    --     self.ui.m_timeLabel:setString("")
    -- end

    --方案2 按照隔天刷新
    local curTime = GlobalData:call("getTimeStamp")
    local timeZone = GlobalDataCtr.getTimeZone()
    local tomorrowTime = GlobalDataCtr.getTomorrowTime()
    if not self.tomorrowTime then
        self.tomorrowTime = tomorrowTime
    else
        if self.tomorrowTime < tomorrowTime then
            -- 隔天，重新整理数据
            self.tomorrowTime = tomorrowTime
            ToolController:resetSellTimesByDayChange()
            self:onRefresh()
            return
        end
    end
    local time = format_time(tomorrowTime - curTime)
    self.ui.m_timeLabel:setString(time)
end

function AllStoreDragonView:onTouchBegan(x, y)

    return true
end

function AllStoreDragonView:onTouchMoved(x, y)
end

function AllStoreDragonView:onTouchEnded(x, y)
end

-- function AllStoreDragonView:onGoldButton(  )
--     UIComponent:call("getInstance"):call("showGoldBuyPanel")
-- end

return AllStoreDragonView

