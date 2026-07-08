-- @Author: tangwen
-- @Desc:   货币组件
-- @Note:   None

local currencyComponent = class("currencyComponent")
utils.currencyComponent = currencyComponent

local GetIconHandler = {}
local GetNumHandler = {}
local GetNameHandler = {}

function currencyComponent:ctor( cfg, tType, tId )
    self.m_currCfg = cfg or {
        ['1'] = 'coin',
        ['2'] = 'diamond',
        ['3'] = 'item',
    }
    self.m_curType = nil
    self.m_curId = nil

    if tType or tId then
        self:setCurrency(tType, tId)
    end
end

function currencyComponent:setCurrency( tType, tId )
    if not self.m_currCfg[tostring(tType)] then
        cclog("unknow currency")
    end

    self.m_curType = tType
    self.m_curId = tId
end

function currencyComponent:getShortName(  )
    return self.m_curType and self.m_currCfg[self.m_curType]
end

function currencyComponent:isValid(  )
    return not not self.m_curType
end

function currencyComponent:getIcon(  )
    local hd = self.m_curType and GetIconHandler[self.m_currCfg[self.m_curType]]
    if hd then
        return hd(self)
    end
end

function currencyComponent:getNum(  )
    local hd = self.m_curType and GetNumHandler[self.m_currCfg[self.m_curType]]
    if hd then
        return hd(self)
    end
end

function currencyComponent:getName(  )
    local hd = self.m_curType and GetNameHandler[self.m_currCfg[self.m_curType]]
    if hd then
        return hd(self)
    end
end

function currencyComponent:hasEnoughCurrency( targetNum )
    if targetNum and tonumber(targetNum) then
        return tonumber(targetNum) <= self:getNum()
    end

    return false
end

-- coin
GetIconHandler['coin'] = function ( self )
    return "UI_Glod_Coin.png"
end

GetNumHandler['coin'] = function (  )
    return GlobalDataCtr.getPlayerGold() or 0
end

GetNameHandler['coin'] = function (  )
    return getLang( '107518' )
end

-- diamond
GetIconHandler['diamond'] = function ( self )
    return "diamond.png"
end

GetNumHandler['diamond'] = function (  )
    return PlayerInfoController:getCrystalGold() or 0
end

GetNameHandler['diamond'] = function (  )
    return getLang( '9440678' )
end

-- item
GetIconHandler['item'] = function ( self )
    return CCCommonUtilsForLua:call("getIcon", tostring(self.m_curId)) or "blankFrame.png"
end

GetNumHandler['item'] = function ( self )
    local _,mygold = utils.getItemNameByItemId(self.m_curId)
    return mygold and mygold:call("getCNT") or 0
end

GetNameHandler['item'] = function ( self )
    local t_name = utils.getItemNameByItemId(self.m_curId)
    return t_name
end

return currencyComponent