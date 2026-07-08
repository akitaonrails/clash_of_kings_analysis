--@author: mm
--@date: 2017-01-22

--pre decl
--local math = math
--local print = print
--local Drequire = Drequire
--local Dprint = Dprint

--local cc = cc
--local tostring = tostring
--local isTouchInside = isTouchInside
--local CC_CMDITOA = CC_CMDITOA 
--local CC_ITOA = CC_ITOA
local CCCommonUtils = CCCommonUtilsForLua
--local _lang = _lang
--local _lang_1 = _lang_1
--local _lang_2 = _lang_2

--class
local WorldMineHowCell = class("WorldMineHowCell",
    function()
        -- return CCTableViewCell:new()
        -- return cc.LayerColor:create()
        return cc.Layer:create()
    end
)

--fields
WorldMineHowCell.m_index = 0
WorldMineHowCell.m_info = nil --string
WorldMineHowCell.m_descLabel = nil
WorldMineHowCell.m_touchNode = nil
WorldMineHowCell.m_beganPoint = nil

--functions
function WorldMineHowCell:create(index, info) -- WorldMineHowCell-int/dictTable
    local view = WorldMineHowCell.new()
    if view:initView(index, info) == false then
        return nil
    end
    return view
end

function WorldMineHowCell:initView(index, info)
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/WorldMineHowCell_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("WorldMineHowCell loadccb error")
        return false
    else
        Dprint("WorldMineHowCell loadccb done")
    end

    self.ccbNode = nodeccb
    self:addChild(nodeccb)
    -- local ndSize = nodeccb:getContentSize()
    -- Dprint("WorldMineHowCell ndsize=", ndSize.width, ndSize.height)
    self:setContentSize(cc.size(540, 92))

    registerNodeEventHandler(self)
    registerTouchHandler(self)

    self:refreshView(index, info)

    return true
end

function WorldMineHowCell:onEnter()
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function WorldMineHowCell:onExit()
    self:setTouchEnabled(false)
end

function WorldMineHowCell:refreshView(index, info)
    self.m_index = index
    self.m_info = info
    self.m_descLabel:setString(self.m_info)
end

function WorldMineHowCell:onTouchBegan(x, y)
    Dprint("WorldMineHowCell:onTouchBegan! x/y=", x, y)
    if (self.m_touchNode and isTouchInside(self.m_touchNode, x, y)) then
        Dprint("WorldMineHowCell:onTouchBegan! hit touchnode!")
        self.m_beganPoint = cc.p(x, y)
        return true
    end
    return false
end

function WorldMineHowCell:onTouchEnded(x, y)
    Dprint("WorldMineHowCell:onTouchEnded")
    -- if (math.abs(y - self.m_beganPoint.y) >= 20 or math.abs(x - self.m_beganPoint.x) >= 20) then
    --     return
    -- end
end

return WorldMineHowCell


