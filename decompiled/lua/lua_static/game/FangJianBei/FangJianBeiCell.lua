
--@author: mm
--@date: 2016-11-24

--pre decl
local print = print
local math = math
local loprint = function(...)
    -- print(...)
end
local WorldResourceType = WorldResourceType
local CC_SECTOA = format_time
local CC_ITOA = tostring
local isTouchInside = isTouchInside
local CC_CMDITOA = CC_CMDITOA 
local CCCommonUtilsForLua = CCCommonUtilsForLua
local _lang = _lang
local _lang_1 = _lang_1
local _lang_2 = _lang_2
--local tc = ToolController:call("getInstance")
--local ec = EquipmentController:call("getInstance")
local CCLoadSprite = CCLoadSprite
local GameController = GameController
local ccud = cc.UserDefault:getInstance()

--class
local FangJianBeiCell = class("FangJianBeiCell",
    function()
        return cc.LayerColor:create() --cc.c4b(255,0,0,255)
    end
)

--functions
function FangJianBeiCell:create(itemIds, idx) -- FangJianBeiCell*-int/int(注意，这个值和你理解的不一样)
    local ret = FangJianBeiCell.new()
    if ret and ret:initView(itemIds, idx) then
        return ret
    end
    return nil
end

function FangJianBeiCell:initView(itemIds, idx) --bool-int/int
    local ret = true
    
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "FangJianBeiCell_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        print("FangJianBeiCell loadccb error")
        return false
    else
        loprint("FangJianBeiCell loadccb done")
    end

    self.ccbNode = nodeccb
    self:addChild(nodeccb)

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self:setData(itemIds, idx)

    return ret
end

function FangJianBeiCell:setData(itemId, idx)
    self.m_itemId = itemId[idx + 1];
    self.m_itemSize = #itemId
    self.m_idx = idx;
    self.m_isClick = false;
    
    if (idx%2==1) then
        self.m_subLineNode:setVisible(false)
        self.m_openSubLNode:setVisible(false)
        self.m_lineNode:setRotation(90)
        self.m_openLNode:setRotation(90)
    else 
        self.m_subLineNode:setVisible(true)
        self.m_openSubLNode:setVisible(true)
        if (idx == 0) then
            self.m_lineNode:setRotation(90)
            self.m_openLNode:setRotation(90)
            self.m_subLineNode:setRotation(90)
            self.m_openSubLNode:setRotation(90)
        elseif (idx%4==0) then
            self.m_lineNode:setRotation(180)
            self.m_openLNode:setRotation(180)
        end
    end
    self.m_openLNode:setVisible(self.m_idx < self.m_itemSize - 1)
    self.m_lineNode:setVisible(self.m_idx < self.m_itemSize - 1)
    self:makeDataState()

end

function FangJianBeiCell:getIdx()
    return self.m_idx + 1
end

function FangJianBeiCell:onUpdateUI()
    -- body
    dump(self.m_itemId, "@@ FangJianBeiCell:onUpdateUI")

    if (self.m_itemId.isSelect) then
        self.m_putMarkNode:setVisible(true)
    else 
        self.m_putMarkNode:setVisible(false)
    end
end

function FangJianBeiCell:makeDataState()
    self.m_equipUUid = ""
    self.m_state = 0
    
    self.m_parNode:removeAllChildren()
    self.m_nameLabel:setString("")
    self.m_newTipSpr:setVisible(false)
    self.m_putMarkNode:setVisible(false)
    
    self.m_nameLabel:setString( _lang(self.m_itemId.name)  )

    local iconBg = CCLoadSprite:call("createSprite", "color_c_1.png")
    self.m_picNode:addChild(iconBg)
    
    local icon = CCLoadSprite:call("createSprite", self.m_itemId.icon .. ".png")
    self.m_picNode:addChild(icon)

    if (self.m_itemId.isSelect) then
        self.m_putMarkNode:setVisible(true)
    else 
        self.m_putMarkNode:setVisible(false)
    end

    if not self.m_itemId.isOpen then
        CCCommonUtilsForLua:call("setSpriteGray", icon, true)
        CCCommonUtilsForLua:call("setSpriteGray",iconBg, true)
    end

    
end

function FangJianBeiCell:onEnter()

end

function FangJianBeiCell:onExit() 
end

function FangJianBeiCell:cellTouchEnded(x, y) --bool-int/int
    if isTouchInside(self.m_touchNode, x, y) then
        return true
    end

    return false
end



return FangJianBeiCell