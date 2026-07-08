--@author: mm
--@date: 2017-01-24

--pre decl
-- local Drequire = Drequire
-- local Dprint = Dprint

-- local math = math
-- local string = string
-- local cc = cc
-- local _lang = _lang
-- local _lang_1 = _lang_1
-- local _lang_2 = _lang_2
-- local CCLoadSprite = CCLoadSprite
local CCCommonUtils = CCCommonUtilsForLua

--class
local ItemDescPanel = class("ItemDescPanel",
    function()
        -- return cc.LayerColor:create(cc.c4b(255,0, 0, 255))
        return cc.Node:create()
    end
)

--functions
function ItemDescPanel:create(itemId) -- ItemDescPanel|string
    local view = ItemDescPanel.new()
    if view:initView(itemId) == false then
        return nil
    end
    return view
end

function ItemDescPanel:initView(itemId)
    -- Node:init()
    local size = cc.size(540, 100)
    self:setContentSize(size)
    local back = CCLoadSprite:call("createScale9Sprite", "Items_tips2.png")
    back:setContentSize(size)
    back:setAnchorPoint(cc.p(0, 0))
    self:addChild(back)
    
    local name = _lang(CCCommonUtils:getPropById(itemId, "name"))
    local description = _lang(CCCommonUtils:getPropById(itemId, "description"))
    
    local title = cc.Label:createWithSystemFont(name, "Helvetica", 22)
    self:addChild(title)
    title:setAnchorPoint(cc.p(0, 0.5))
    title:setPosition(cc.p(20, 66))
    
    local desc = cc.Label:createWithSystemFont(description, "Helvetica", 20)
    self:addChild(desc)
    desc:setAnchorPoint(cc.p(0, 0.5))
    desc:setPosition(cc.p(20, 30))
    desc:setDimensions(500, 0)
end

function ItemDescPanel:addArrow(worldPoint) --void|Vec2
    local arrow = CCLoadSprite:createSprite("Forging_tips_kuang1.png")
    arrow:setScaleY(-1)
    self:addChild(arrow)
    arrow:setPosition(self:convertToNodeSpace(worldPoint))
end

return ItemDescPanel

