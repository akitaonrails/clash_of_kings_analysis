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
local ArmedRankController = ArmedRankController
local YesNoDialog = YesNoDialog

--class
local ArmedItemCell = class("ArmedItemCell",
    function()
        -- return cc.LayerColor:create()
        return cc.Node:create()
    end
)

--fields
ArmedItemCell.m_skillImage = nil --CCSafeObject<CCNode> 
ArmedItemCell.m_skillName = nil --CCSafeObject<CCLabelIF> 
ArmedItemCell.m_skillDesc = nil --CCSafeObject<CCLabelIF> 
ArmedItemCell.m_skillLevel = nil --CCSafeObject<CCLabelIF> 
ArmedItemCell.m_skillRequire = nil --CCSafeObject<CCLabelIF> 
ArmedItemCell.m_skillPrice = nil --CCSafeObject<CCLabelIF> 
ArmedItemCell.m_requireBack = nil --CCSafeObject<CCSprite> 
ArmedItemCell.m_btnLearn = nil --CCSafeObject<CCControlButton> 
ArmedItemCell.skillId = nil --std:string 
ArmedItemCell.myDelegate = nil --CCSafeObject<ArmedSkillShopView >  

--functions
function ArmedItemCell:create(dict, armedItemDelegate) --view|string,ArmedSkillShopView*
    local ret = ArmedItemCell.new()
    if ret and ret:initView(dict, armedItemDelegate) then
    else
        ret = nil
    end
    return ret
end

function ArmedItemCell:initView(dict, armedItemDelegate)
    -- Node:init()
    local node = CCBLoadFile("ArmedItemCell.ccbi", self)
    if (node == nil) then
        return false
    end
    self.ccbNode = node

    if nil == dict then
    	return false
    end
    local arc = ArmedRankController:call("getInstance")
    self.shopId=dict:valueForKey("shopId"):getCString()
    self.itemId=dict:valueForKey("itemId"):getCString()
    self.myDelegate=armedItemDelegate

    local toolInfo = ToolController:call("getToolInfoByIdForLua", dict:valueForKey("itemId"):intValue())
    if nil == toolInfo then
    	return false
    end
    local equipId = tonumber(toolInfo:getProperty("equipId"))
    if equipId and equipId ~= "" then
        self.equipId = equipId
    else
        self.equipId = ""
    end

    local sellid = self.shopId
    local sellItem = ToolController:call("getSellItemInfoBySellId", sellid)
    self.m_itemName:setString(toolInfo:call("getName"))
    fitMarqueeStyle(self.m_itemName)
    local itemBuyNum = dict:valueForKey("leftBuyTimes"):intValue()
    if (itemBuyNum>=0) then
        self.m_itemNum:setString(tostring(itemBuyNum))
    else
        self.m_itemNum:setString("")
		self.m_itemNumBackImage:setVisible(false)
    end
    local itemLevel = dict:valueForKey("needRank"):intValue()
    -- self.m_priceDesc:setString(_lang_1("171050", ArmedRankController:call("getArmedLevelName", itemLevel)))
    self.m_priceDesc:setString(_lang_1("171050", ArmedRankControllerInLua:getArmedLevelName(itemLevel)))
    
    fitMarqueeStyle(self.m_priceDesc)
    self.m_itemPrice:setString(tostring(sellItem:getProperty("m_value1")))
    local armedInfo = arc:call("getArmedRankInfo")
    self.m_btnGet:setEnabled(armedInfo:call("getArmedHonor") >= sellItem:getProperty("m_value1") and armedInfo:call("getLevel") >= itemLevel and itemBuyNum~=0)
    self.m_priceDesc:setVisible(armedInfo:call("getLevel") < itemLevel)

    local iconBg = CCLoadSprite:createSprite(CCCommonUtils:call("getToolBgByColor", toolInfo:getProperty("color")))
    CCCommonUtils:call("setSpriteMaxSize", iconBg, 90, true)
    iconBg:setPosition(cc.p(55, 55))
    self.m_itemImage:addChild(iconBg)
    
    local iconName = toolInfo:getProperty("icon") .. ".png"
    local pic = CCLoadSprite:call("createSprite", iconName, 2)
    self.m_itemImage:addChild(pic)
	CCCommonUtilsForLua:call("setSpriteMaxSize", pic, self.m_itemImage:getContentSize().width * 0.8, false)

    pic:setPosition(cc.p(self.m_itemImage:getContentSize().width/2, self.m_itemImage:getContentSize().height/2))

    self.touchLayer = cc.Layer:create()
    self.ccbNode:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        MyPrint("touchHandle", eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
    
    return true
end

function ArmedItemCell:onGetClick(pSender, event)
    local totalArmedHonor = ArmedRankController:call("getInstance"):call("getArmedRankInfo"):call("getArmedHonor")
    local shopData = ToolController:call("getSellItemInfoBySellId", self.shopId)
    local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
    local params = {}
    params.itemId = self.itemId
    params.messagePosted = "ArmedItemShopView_ShopBuy_Message"
    params.singlePoint = shopData:getProperty("m_value1")
    params.hasNum = totalArmedHonor
    params.maxNum = math.floor(totalArmedHonor/params.singlePoint)
    params.moneyIcon = "militaryRank_honor.png"
    params.id = self.shopId
    if self.equipId ~= "" then
        params.maxNum = 1
    end

    if shopData.m_buy_times_daily and shopData.m_todayBuy and tonumber(shopData.m_buy_times_daily) > 0 then
        local m_buyLeft = tonumber(info.m_buy_times_daily) - tonumber(info.m_todayBuy)
        if m_buyLeft < params.maxNum and m_buyLeft > 0 then
            params.maxNum = m_buyLeft
        end
    end

    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)

    -- local function laFunc()
    --     self:onSureClick()
    -- end
    -- local call = cc.CallFunc:create(laFunc)
    -- YesNoDialog:call("show", _lang("104919"), call)
end

function ArmedItemCell:onSureClick()
    if (self.myDelegate ~= nil) then
        self.myDelegate:itemBuyClick(self.shopId)
    end
end

function ArmedItemCell:onTouchBegan(x, y)
    if isTouchInside(self.ccbNode, x, y) then --
        self.ptx = x
        self.pty = y

        local ccbSize = self.ccbNode:getContentSize()
        local wp = self.ccbNode:convertToWorldSpace(cc.p(ccbSize.width/2, ccbSize.height/2))
        local pobj = CCDictionary:create()
        pobj:setObject(CCInteger:create(wp.x), "worldPosX")
        pobj:setObject(CCInteger:create(wp.y), "worldPosY")
        pobj:setObject(CCString:create(self.itemId), "itemId")
        CCSafeNotificationCenter:postNotification("ArmedItemShopView_start_show_tip", pobj)
        return true
    end
    return false
end

function ArmedItemCell:onTouchMoved( x,y )
    if ccpSquareDistance(cc.p(self.ptx, self.pty), cc.p(x, y)) > 50 then
        CCSafeNotificationCenter:postNotification("ArmedItemShopView_stop_show_tip")
    end
end

function ArmedItemCell:onTouchEnded(x, y)
    CCSafeNotificationCenter:postNotification("ArmedItemShopView_stop_show_tip")
end

return ArmedItemCell


