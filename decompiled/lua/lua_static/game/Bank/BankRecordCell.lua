--@author: mm
--@date: 2017.02.07

--pre decl
--local Drequire = Drequire
--local Dprint = Dprint

--local math = math
--local cc = cc
--local isTouchInside = isTouchInside
--local CC_CMDITOA = CC_CMDITOA 
--local CC_ITOA = CC_ITOA
local CCCommonUtils = CCCommonUtilsForLua
--local _lang = _lang
--local _lang_1 = _lang_1
--local _lang_2 = _lang_2
--local PopupViewController = PopupViewController
--local CCLoadSprite = CCLoadSprite
--local pairs = pairs
--local ipairs = ipairs
--local table = table
--local tonumber = tonumber
--local tostring = tostring
--local isTouchTriggered = isTouchTriggered

--class
local BankRecordCell = class("BankRecordCell",
    function()
        return cc.Node:create()
        -- return cc.LayerColor:create(cc.c4b(255,0, 0, 255))
    end
)

--fields
BankRecordCell.m_type = 0 --int


--functions
function BankRecordCell:create(type, info) -- BankRecordCell|int,info
    local view = BankRecordCell.new()
    if view and view:initView(type, info) then
        --
    else
        view = nil
    end
    return view
end

function BankRecordCell:initView(type, info) -- bool|info
    --读取ccbi
    if CCBLoadFile("ccbi/BankRecordCell_Lua.ccbi", self) == nil then
        return false
    end

    -- if CCCommonUtils:isIosAndroidPad() then
        -- self:setScale(2.0)
    -- end

    self:refreshView(type, info)

    return true
end

function BankRecordCell:refreshView(type, info) -- void|info
    self.m_type = type

    local size = nil
    if 1 == self.m_type then
        size = cc.size(530, 42)
        self.m_incomeCell:setVisible(true)
        self.m_savedrawCell:setVisible(false)

        self.m_incomeDate:setString(CCCommonUtils:call("timeStampToYMD", info["time"] / 1000))
        self.m_incomeDesc:setString(_lang("149226"))
        local num = tonumber(info["num"])
        if num <= 0 then
            self.m_incomeNum:setString(_lang("149258"))
        else
            self.m_incomeNum:setString(CC_CMDITOA(info["num"]))
        end
    else
        size = cc.size(530, 65)
        self.m_incomeCell:setVisible(false)
        self.m_savedrawCell:setVisible(true)

        local actionText = "0" == info["type"] and _lang("149217") or _lang("149218") --0存1取
        local numPre = "0" == info["type"] and "+" or "-"
        self.m_saveDrawAction:setString(actionText)
        self.m_savedrawTotal:setString(CC_CMDITOA(tostring(info["currSum"])))
        self.m_savedrawNum:setString(numPre .. CC_CMDITOA(info["num"]))
        self.m_savedrawDate:setString(CCCommonUtils:call("timeStampToYMD", info["time"] / 1000))
    end

    self:setContentSize(size)
end


return BankRecordCell


