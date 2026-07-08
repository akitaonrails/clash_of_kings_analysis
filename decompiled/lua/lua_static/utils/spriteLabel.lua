-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-02-18 09:52:10

--[[
    描述: sprite字封装
    对外接口: setString
]]

local spriteLabel = class("spriteLabel",cc.Node)
utils.spriteLabel = spriteLabel

function spriteLabel.create(strlValue,config_map,spr_arr)
    local ret = spriteLabel.new()
    ret:initWithParam(strlValue,config_map,spr_arr)
    return ret
end

function spriteLabel:initWithParam(strlValue,config_map,spr_arr)
    assert(not table.isNilOrEmpty(config_map),"config_map must not be nil")
    self.m_config_map = config_map
    self.m_nowSpriteArr = spr_arr


    self:setString(strlValue)
end

function spriteLabel:_value2pngName( tv )
    return self.m_config_map[tv] or "blankFrame.png"
end

function spriteLabel:setString( strlValue )
    if strlValue == self.m_curStr then
        return
    end

    self.m_curStr = strlValue

    if string.isNilOrEmpty(strlValue) then
        strlValue = string.rep(table.keys(self.m_config_map)[1],#self.m_nowSpriteArr)
    end

    local str_len = string.len(strlValue)
    if str_len ~= #self.m_nowSpriteArr then
        return
    end

    local s = {}
    for i=1,str_len do
        table.insert(s,string.sub(strlValue,i,i))
    end

    for i,v in ipairs(s) do
        local ts = self:_value2pngName(v)
        self.m_nowSpriteArr[i]:setSpriteFrame(self:_value2pngName(v))
        if not table.isNilOrEmpty( self.m_hideWhenZeroMap ) and self.m_hideWhenZeroMap[i] == true then
            local is_zero = v == '0'
            self.m_nowSpriteArr[i]:setVisible( not is_zero )
        end
    end
end

function spriteLabel:setHideWhenZero( sprIdx )
    self.m_hideWhenZeroMap = self.m_hideWhenZeroMap or {}
    self.m_hideWhenZeroMap[sprIdx] = true
end

return spriteLabel