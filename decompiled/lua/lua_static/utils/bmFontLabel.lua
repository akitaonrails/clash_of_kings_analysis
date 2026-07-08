-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-07-04 21:22:06

--[[
    描述:美术字封装，原bmFont 字体需要 交字体打入包体，不能走dynamicResource热更
    对外接口:
]]

local bmFontLabel = class("bmFontLabel",cc.Node)
utils.bmFontLabel = bmFontLabel

function bmFontLabel.create(strlValue,config_map,adapt_config)
    local ret = bmFontLabel.new()
    ret:initWithParam(strlValue,config_map,adapt_config)
    return ret
end

function bmFontLabel:initWithParam(strlValue,config_map,adapt_config)
    assert(not table.isNilOrEmpty(config_map),"config_map must not be nil")
    self.m_curStr = strlValue
    self.m_config_map = config_map
    self.m_nowSpriteArr = {}

    adapt_config = adapt_config or {6,640,2}
    local interval,panel_width,direciton = unpack(adapt_config)
    interval = interval or 6
    panel_width = panel_width or 6
    direciton = direciton or 6

    local pClass = Drequire("utils.arrangeHorrizenCenter")
    self.m_adaptCenterCp = pClass.create(self,interval,panel_width,direciton,handler(self,self._findUsablePic))

    self:setString(strlValue)
end

function bmFontLabel:_findUsablePic(  )
    return table.findAll(self:getChildren(),function ( cur )
        return cur:isVisible()
    end)
end

function bmFontLabel:_value2pngName( tv )
    return self.m_config_map[tv] or "blankFrame.png"
end

function bmFontLabel:setString( strlValue )
    if strlValue == self.m_curStr then
        return
    end

    local be_nil = string.isNilOrEmpty(strlValue)
    self:setVisible(not be_nil)

    if not be_nil then
        local str_len = string.len(strlValue)
        local char_arr = {}
        for i=1,str_len do
            table.insert(char_arr,string.sub(strlValue,i,i))
        end

        local ac = self:getChildren()
        for i=#ac,1,-1 do
            self:_releaseToPool(ac[i])
        end

        for _,v in ipairs(char_arr) do
            local tn = self:_getFromPool(self:_value2pngName(v))
        end

        self.m_adaptCenterCp:refreshLayout()
    end
end

function bmFontLabel:_getFromPool( picName )
    picName = picName or "blankFrame.png"
    local ts = table.remove(self.m_nowSpriteArr)
    if not ts then
        ts = utils.getSafeSprite(picName,"blankFrame.png")
        self:addChild(ts)
    else
        local sf = utils.getSafeSpriteFrame(picName,"blankFrame.png")
        ts:setSpriteFrame(sf)
    end
    ts:setVisible(true)
end

function bmFontLabel:_releaseToPool( ts )
    self.m_nowSpriteArr = self.m_nowSpriteArr or {}
    table.insert(self.m_nowSpriteArr,ts)
    ts:setVisible(false)
end

return bmFontLabel