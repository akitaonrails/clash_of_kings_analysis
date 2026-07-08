--@author:MM
--@date:2017.02.06

--pre decl
local Drequire = Drequire
local Dprint = Dprint

local cc = cc
local CCCommonUtils = CCCommonUtilsForLua
local CCLoadSprite = CCLoadSprite
local ToolController = ToolController
local tonumber = tonumber
local tostring = tostring
local atoi = atoi

--class
local ArmedPrizeNode = class("ArmedPrizeNode",
    function()
        -- return cc.LayerColor:create()
        return cc.Node:create()
    end
)

--fields
ArmedPrizeNode.m_itemId = nil --std:string
ArmedPrizeNode.myDelegate = nil --CCSafeObject<ArmedPrizeView> 

--functions
function ArmedPrizeNode:create(dataDic, touchEnable) --view|dictT,bool
    local ret = ArmedPrizeNode.new()
    if (ret and ret:initView(dataDic,touchEnable)) then
        --
    else
        ret = nil
    end
    return ret
end

function ArmedPrizeNode:initView(item, touchEnable)
    -- Node:init()
    local itemSize = 110
    local back = CCLoadSprite:createSprite("icon_kuang.png")
    self:addChild(back)
    back:setPosition(cc.p(55, 55))
    
    self:setContentSize(cc.size(itemSize, itemSize))
    local color = 1
    local tmpCellName = ""
    local picName = ""
    self.m_itemId = tostring(item["item"])
    local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", atoi(self.m_itemId))
    tmpCellName = toolInfo:call("getName")
    picName = toolInfo:getProperty("icon") .. ".png"
    color = toolInfo:getProperty("color")
    local number = tonumber(item["num"])
    local pic = CCLoadSprite:createSprite(picName)
    if (pic ~= nil) then
        if (color>=0) then
            local iconBg = CCLoadSprite:createSprite(CCCommonUtils:call("getToolBgByColor", color))
            CCCommonUtils:setSpriteMaxSize(iconBg, itemSize, true)
            self:addChild(iconBg)
            iconBg:setPosition(cc.p(itemSize/2, itemSize/2))
        end
        CCCommonUtils:setSpriteMaxSize(pic, itemSize, true)
        self:addChild(pic)
        pic:setPosition(cc.p(itemSize/2, itemSize/2))
    end
    
    -- //CCCommonUtils:createGoodsIcon(toolInfo.itemId, node, CCSize(110, 110))
    
    local strNumber = tostring(number)
    local label = cc.Label:createWithSystemFont(strNumber, "Helvetica", 35)
    self:addChild(label)
    label:setAnchorPoint(cc.p(1, 0))
    label:setPosition(cc.p(self:getContentSize().width-5, 5))
    
    local normalSp = CCLoadSprite:createSprite("blankFrame.png")
    local pressSp = CCLoadSprite:createSprite("blankFrame.png")
    
    local btn = cc.MenuItemSprite:create(normalSp, pressSp) --CC_CALLBACK_1(ArmedPrizeNode:itemPressCall, self)
    local menu = cc.Menu:create()
    local itemList = {} --Vector<MenuItem *>
    itemList[1] = btn
    menu:initWithArray(itemList)
    self:addChild(menu)
    menu:setPosition(cc.p(0, 0))

    btn:setAnchorPoint(cc.p(0, 0))
    btn:setPosition(cc.p(0, 0))
    btn:setScale(itemSize / btn:getContentSize().width)

    local function laFunc(tag, sender)
        self:itemPressCall(nil)
    end
    btn:registerScriptTapHandler(laFunc) --TODO: 这样的话……
    
    menu:setSwallowsTouches(false)
    self.myDelegate = nil
    return true
end

function ArmedPrizeNode:setDelegate(delegate) --void|ArmedPrizeView*
    self.myDelegate = delegate
end

function ArmedPrizeNode:getItemId() --string|void
    return self.m_itemId
end

function ArmedPrizeNode:itemPressCall(ref)
    if(self.myDelegate) then
        self.myDelegate:armedPrizeClick(self.m_itemId, self:getParent():convertToWorldSpace(cc.p(self:getPosition())))
    end
end

return ArmedPrizeNode






