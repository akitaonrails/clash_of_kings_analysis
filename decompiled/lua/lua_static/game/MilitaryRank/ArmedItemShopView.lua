--@author:mm
--@date:2017.02.06

--pre decl
local Drequire = Drequire
local Dprint = Dprint

local cc = cc
local CCCommonUtils = CCCommonUtilsForLua
local CCLoadSprite = CCLoadSprite
local _lang = _lang
local _lang_1 = _lang_1
local _lang_2 = _lang_2
local tostring = tostring
local tonumber = tonumber
local GameController = GameController
local ArmedRankController = ArmedRankController

--const
local TOP_HEIGHT = 75
local TOP_HEIGHT_HD = 154
local MILITARY_RANK_SHOP_SKILL = "military.rank.shop.skill" --//打开技能商店界面
local MILITARY_RANKING_LEVEL_UP = "military.rank.skill.levelup"  --//升级技能接口，需要技能ID作为参数

--class
local ArmedItemShopView = class("ArmedItemShopView",
    function()
        return cc.Node:create()
    end
)

--fields
ArmedItemShopView.m_listNode = nil --CCSafeObject<Node> 
ArmedItemShopView.m_armedPoint = nil --CCSafeObject<CCLabelIF> 
ArmedItemShopView.scrollLayer = nil --CCSafeObject<cc.Node>
ArmedItemShopView.m_scrollView = nil --CCSafeObject<CCScrollView> 

--functions
function ArmedItemShopView:create()
    local ret = ArmedItemShopView.new()
    if (ret and ret:initView()) then
        --
    else
        ret = nil
    end
    return ret
end

function ArmedItemShopView:initView()
    MyPrint("ArmedItemShopView:initView")
    -- if self:init(true) == false then
    --     Dprint("ArmedItemShopView init error")
    --     return false
    -- end

    -- self:setIsHDPanel(true)
    CCLoadSprite:doResourceByCommonIndex(513, true)
    CCLoadSprite:doResourceByCommonIndex(4, true)
    CCLoadSprite:doResourceByCommonIndex(518, true)

    local ccb = CCBLoadFile("ArmedItemShop_Lua.ccbi", self)
    MyPrint("ccb, ", ccb)
    if ccb == nil then
        return false
    end

    -- local dh = TOP_HEIGHT + 5
    -- if (CCCommonUtils:isIosAndroidPad()) then
    --     dh = TOP_HEIGHT_HD + 5
    -- end
    -- ccb:setPositionY(ccb:getPositionY()-dh)
    
    -- local extHeight = self:getExtendHeight()-dh

    local winsize = getWinSize()
    local extHeight = winsize.height - 852
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        extHeight = winsize.height - 2048
        extHeight = extHeight / 2.4
    end

    self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width, self.m_listNode:getContentSize().height+extHeight))
    self.m_listNode:setPositionY(self.m_listNode:getPositionY())
    
    self.m_scrollView = cc.ScrollView:create(self.m_listNode:getContentSize())
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_listNode:addChild(self.m_scrollView,100)
    self.scrollLayer = cc.Node:create()
    self.m_scrollView:setContainer(self.scrollLayer)

    self.m_tipNode = cc.Node:create()
    self.m_tipNode:setPosition(ccp(self.m_listNode:getContentSize().width/2, self.m_listNode:getContentSize().height/2))
    self.m_listNode:addChild(self.m_tipNode,101)
    
    
    -- GameController:call("getInstance"):call("showWaitInterface")
    local ArmedCommand = Drequire("game.command.ArmedCommand")
    local function laFunc(dictTable, dict)
        self:getDataCallBack(dictTable, dict)
    end
    local cmd = ArmedCommand:create("military.rank.shop.item", laFunc)
    cmd:sendAndRelease()

    registerNodeEventHandler(self)
    self.showItemId = ""
    return true
end

function ArmedItemShopView:onEnter()
    -- self:setTitleName(_lang("171049"))
    -- PopupBaseView:onEnter()
    registerScriptObserver(self, self.onBuyClicked, "ArmedItemShopView_ShopBuy_Message")
    registerScriptObserver(self, self.onStartShowTip, "ArmedItemShopView_start_show_tip")
    registerScriptObserver(self, self.onStopShowTip, "ArmedItemShopView_stop_show_tip")
end

function ArmedItemShopView:onExit()
    -- PopupBaseView:onExit()
    unregisterScriptObserver(self, "ArmedItemShopView_ShopBuy_Message")
    unregisterScriptObserver(self, "ArmedItemShopView_start_show_tip")
    unregisterScriptObserver(self, "ArmedItemShopView_stop_show_tip")
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
end


function ArmedItemShopView:getDataCallBack(dictTable, dict)
    -- GameController:call("getInstance"):call("removeWaitInterface")
	dump(dictTable,"ArmedItemShopView dictTable: ")
	dump(dict,"ArmedItemShopView dict: ")

    local dataDic = dict
    -- //auto dataDic = (CCDictionary *)info:objectForKey("p")
    local arc = ArmedRankController:call("getInstance")
    arc:call("updateArmedRankData", dataDic)
    CCSafeNotificationCenter:call("postNotification", "msg_refresh_armed_pts")
    -- self.m_armedPoint:setString( tostring(arc:call("getArmedRankInfo"):call("getArmedHonor")) )
    if (dataDic:objectForKey("itemArr")) then
        self:updateScorllView(dataDic:objectForKey("itemArr"))
    end

    if (dataDic:objectForKey("shopInfo")) then
        local shopInfo = dataDic:objectForKey("shopInfo") 
        if (shopInfo and shopInfo:objectForKey("equips")) then
            local equipArr = shopInfo:objectForKey("equips")
            if (equipArr) then
                EquipmentController:call("addEquip", equipArr)
                local itemId = 0
                local cnt = equipArr:count()
                for i=1,cnt do
                    i = i - 1
                    local item = equipArr:objectAtIndex(i)
                    if itemId <= 0 then
                        itemId = item:valueForKey("itemId"):intValue()
                    end
                end
                
                if (itemId>0) then
                    local showTip = CCCommonUtilsForLua:call("getNameById", tostring(itemId))
                    CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", tostring(itemId)), "", _lang_1("104918", showTip))
                end
            end
        end
        
        if (shopInfo and shopInfo:objectForKey("goods")) then
            local item = shopInfo:objectForKey("goods")
            local itemId = item:valueForKey("itemId"):intValue()
            local info = ToolController:call("getToolInfoByIdForLua", itemId)
            local addNum = 1
            if nil ~= info then
                local c1 = info:call("getCNT")
                info:call("SetInfoFromServer", item)
                local c2 = info:call("getCNT")
                if c2-c1 > 1 then
                    addNum = c2-c1
                end
            end
            CCSafeNotificationCenter:call("postNotification", "msg.tool.change")
            local showTip = info:call("getName")
            showTip = showTip .. " x "
            showTip = showTip .. addNum
            CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", tostring(itemId)), "", _lang_1("104918", showTip))
        end
    end

end

function ArmedItemShopView:itemBuyClick(shopId, num) --void|string
    -- GameController:call("getInstance"):call("showWaitInterface")
    local ArmedCommand = Drequire("game.command.ArmedCommand")
    local function laFunc(dictTable, dict)
        self:getDataCallBack(dictTable, dict)
    end
    local cmd = ArmedCommand:create("military.rank.item.buy", laFunc)
    cmd:putParam("shopId", CCString:create(tostring(shopId)))
    local count = 1
    if num and num > 1 then
        count = num
    end
    cmd:putParam("num", CCInteger:create(count))
    cmd:sendAndRelease()
end

function ArmedItemShopView:onBuyClicked( dict )
    local tbl = dictToLuaTable(dict)
    if tbl.shopId and tbl.count then
        self:itemBuyClick(tbl.shopId, tbl.count)
    end
end

function ArmedItemShopView:onStartShowTip( dict )
    local tbl = dictToLuaTable(dict)
    -- pobj:setObject(CCInteger:create(wp.x), "worldPosX")
    -- pobj:setObject(CCInteger:create(wp.y), "worldPosY")
    if tbl.itemId then
        self.showItemId = tbl.itemId
        self.showTipWpx = tbl.worldPosX
        self.showTipWpy = tbl.worldPosY
        self.showItemTip = true
        if self.m_entryId == nil then
            self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:onShowItemTip() end, 0.5, false)
        end
    end
end

function ArmedItemShopView:onStopShowTip( dict )
    self.showItemTip = false
    self.m_tipNode:removeAllChildren()
end

function ArmedItemShopView:onShowItemTip( dt )
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    self.m_entryId = nil
    if self.showItemTip and self.showItemId ~= "" then
        self.m_tipNode:removeAllChildren()
        local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.showItemId))
        if nil == toolInfo then
            return false
        end
        local winsize = cc.Director:getInstance():getIFWinSize()
        local tmpPt = self.m_tipNode:convertToNodeSpace(ccp(self.showTipWpx, self.showTipWpy))
        local description = CCCommonUtilsForLua:getPropById(self.showItemId, "description")
        local descNode = CommonItemDescNode:call("create", toolInfo:call("getName"), getLang(description), false)
        local offx = descNode:getContentSize().width/2
        if self.showTipWpx > winsize.width/2 then
            offx = -offx
        end
        descNode:setPosition(ccp(tmpPt.x+offx, tmpPt.y))
        self.m_tipNode:addChild(descNode)
    end
end

function ArmedItemShopView:updateScorllView(dataArr) --void|arrayT
    self.scrollLayer:removeAllChildren()
    if (dataArr==nil) then
        return
    end

    local rewardHeight = 0
    local designScale = 1
    if (CCCommonUtils:isIosAndroidPad()) then
        -- designScale = 2.4
    end
    local ArmedItemCell = myRequire("game.MilitaryRank.ArmedItemCell")
    local count = dataArr:count()
	local totalLineCount = math.floor((count + 1) / 2)
	local cellHeight = 0;

    for i = 0, count - 1, 1 do
        local dicTemp = dataArr:objectAtIndex(i)
        local cell = ArmedItemCell:create(dicTemp, self)
	    local display = dicTemp:valueForKey("display"):getCString()

		dump(display,"ArmedItemCellTable: ")

        if nil ~= cell then
            cell:setScale(designScale)
            self.scrollLayer:addChild(cell)

            local posX = 5 * designScale
            if i % 2 == 1 then
                posX = cell:getContentSize().width * designScale + 15
            end

			local totalLineCount = math.floor((count + 1) / 2)
			local cellLineIndex = totalLineCount - math.floor(i / 2) - 1   -- 从下往上算的行号
			cellHeight = (cell:getContentSize().height * designScale + 10)
			local posY = cellHeight * cellLineIndex
            cell:setPosition(cc.p(posX, posY))
        end
    end
    self.scrollLayer:setContentSize(cc.size(self.m_scrollView:getViewSize().width, cellHeight * totalLineCount - 10))
    self.scrollLayer:setPosition(cc.p(0, self.m_scrollView:getViewSize().height-self.scrollLayer:getContentSize().height))
    self.m_scrollView:updateInset()
end

return ArmedItemShopView






