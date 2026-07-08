--@author: mm
--@date: 2016-12-08

--pre decl
-- local Drequire = Drequire
-- local Dprint = Dprint

-- local math = math
-- local cc = cc
-- local _lang = _lang
-- local _lang_1 = _lang_1
-- local _lang_2 = _lang_2
-- local CCLoadSprite = CCLoadSprite
-- local isTouchInside = isTouchInside

--class
local AllRankListSmallCell = class("AllRankListSmallCell",
    function()
        return cc.Layer:create()
    end
)

--fields
AllRankListSmallCell.m_nameLabel = nil --CCSafeObject<CCLabelIF>
AllRankListSmallCell.m_desLabel = nil--CCSafeObject<CCLabelIF>
AllRankListSmallCell.m_cellBG = nil--CCSafeObject<CCScale9Sprite>
AllRankListSmallCell.m_cellBG2 = nil --CCSafeObject<CCScale9Sprite>
AllRankListSmallCell.m_type = 0 --int
AllRankListSmallCell.m_startPoint = nil --ccpoint

-- 新增data参数，对应type 为 100，避免每次都修改这个文件
--functions
function AllRankListSmallCell:create(type, data) -- AllRankListSmallCell-int
    local view = AllRankListSmallCell.new()
    if view:initView(type, data) == false then
        return nil
    end
    return view
end

function AllRankListSmallCell:initView(type, data) --bool-int
    if type == nil then
        return false
    end

    self.m_type = type

    local proxy = cc.CCBProxy:create()
    local ccbiURL = "AllRankListSmallCell_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("AllRankListSmallCell loadccb error")
        return false
    else
        Dprint("AllRankListSmallCell loadccb done")
    end

    self.ccbNode = nodeccb
    self:addChild(nodeccb)

    local name =""
    local picStr = ""
    self.m_cellBG2:setVisible(false)

    if (self.m_type==1) then
        name = _lang("108101") .. " " ..  _lang("108103")
    elseif(self.m_type==2) then
        name = _lang("108101") .. " " ..  _lang("108108")
    elseif(self.m_type==3) then
        name = _lang("108101") .. " " ..  _lang("108110")
    elseif(self.m_type==4) then
        name = _lang("108101") .. " " ..  _lang("108112")
    elseif(self.m_type==20) then
        name = _lang("108102") .. " " .. _lang("102163") .. " " .. _lang("108100")
    elseif(self.m_type==21) then
        name = _lang("108102") .. " " .. _lang("108108")
    elseif (self.m_type==5) then
        name = _lang("108101") .. " " ..  _lang("171028")
    elseif (self.m_type==6) then
        name = _lang("171034")
    elseif (self.m_type==7) then
        name = _lang("164260")
    elseif data then
        self._touchFunc = data.touchFunc
        name = data.name or ""
    end

    self.m_nameLabel:setString(name)

    registerNodeEventHandler(self)
    registerTouchHandler(self)

    return true
end

function AllRankListSmallCell:onEnter()
    -- CCNode:onEnter()
    -- setTouchMode(Touch:DispatchMode:ONE_BY_ONE)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    -- //CCDirector:sharedDirector():getTouchDispatcher():addTargetedDelegate(this, 1, false)
end

function AllRankListSmallCell:onExit()
    self:setTouchEnabled(false)
    -- CCNode:onExit()
end

function AllRankListSmallCell:onTouchBegan(x, y) 
    if (isTouchInside(self.m_cellBG, x, y)) then
        self.m_startPoint = cc.p(x, y)
        return true
    end
    return false
end

function AllRankListSmallCell:onTouchEnded(x, y)
    if (isTouchInside(self.m_cellBG, x, y)) then
        -- local endPoint = cc.p(x, y)
        if (math.abs(y-self.m_startPoint.y)>20 or math.abs(x-self.m_startPoint.x)>20) then
          return
        end

        if (self.m_type == 1 or self.m_type == 2 or self.m_type == 3 or self.m_type == 4 or self.m_type == 5 or self.m_type == 6 or self.m_type == 7) then
            local prlvPath = "game.rank.PlayerRankListView"
            -- package.loaded[prlvPath] = nil
            local PlayerRankListView = myRequire(prlvPath)
            PopupViewController:call("addPopupInView", PlayerRankListView:create(self.m_type))
        elseif (self.m_type == 20 or self.m_type == 21) then 
            local arvPath = "game.rank.AllianceRankView"
            -- package.loaded[arvPath] = nil
            local AllianceRankView = Drequire(arvPath)
            PopupViewController:call("addPopupInView", AllianceRankView:create(self.m_type - 19))
        elseif self._touchFunc then
            self._touchFunc()
        end
    end
end

return AllRankListSmallCell
