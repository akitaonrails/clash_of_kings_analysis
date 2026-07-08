-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-02 13:06:44

--[[
    描述:bmfont 倒计时
    对外接口:
]]

local numLabel = class("numLabel",cc.Node)
utils.numLabel = numLabel

function numLabel:ctor( num_png_map,dynRes,num_len )
    num_len = num_len or 6
    if dynRes then
        CCLoadSprite:call("loadDynamicResourceByName", dynRes)
    end
    utils.loadCCB(self,"ccbi/NumLabel.ccbi")

    local num_png_map = {
            ["0"] = "mul_gi_000.png",
            ["1"] = "mul_gi_001.png",
            ["2"] = "mul_gi_002.png",
            ["3"] = "mul_gi_003.png",
            ["4"] = "mul_gi_004.png",
            ["5"] = "mul_gi_005.png",
            ["6"] = "mul_gi_006.png",
            ["7"] = "mul_gi_007.png",
            ["8"] = "mul_gi_008.png",
            ["9"] = "mul_gi_009.png",
        }

    local minute_layout = {
        {self.m_numkuang1,-139},
        {self.m_numkuang3,99},
        {self.m_spl1,-72},
        {self.m_spl2,169},
    }

    local hour_layout = {
        {self.m_numkuang1,-109},
        {self.m_numkuang3,131},
        {self.m_spl1,-177},
        {self.m_spl2,62},
    }

    self.m_allLayout = {minute_layout,hour_layout}


    local spr_arr = {}
    for i=1,num_len do
        table.insert(spr_arr,self[string.format("m_num%d",i)])
    end
    local sprLabel = Drequire("utils.spriteLabel").create("",num_png_map,spr_arr)
    -- sprLabel:setString("1234")
    self:addChild(sprLabel)

    local sprLabel2 = Drequire("utils.spriteLabel").create("",num_png_map,{self.m_lastNum})
    self:addChild(sprLabel2)

    self.m_sprLabel1 = sprLabel
    self.m_sprLabel2 = sprLabel2


    self.m_lastNum:setVisible(false)
    if num_len == 5 then
        sprLabel2:runAction(cc.RepeatForever:create(cc.ActionFloat:create(1,99,0,function ( tv )
            sprLabel2:setString(tostring(math.floor(tv/10)))
        end)))
    end

    if num_len == 6 then
        self.m_numRoot:setPositionX( -47 )
    end
end

function numLabel:switchTimeLayout( isMinite )
    local idx = isMinite and 1 or 2
    local tl = self.m_allLayout[idx]

    if isMinite then
        if not self.m_hadSetMinuteLayout then
            self.m_hadSetMinuteLayout = true
            self:_switchTimeLayout(isMinite,tl)
        end
    else
        if not self.m_hadSetHourLayout then
            self.m_hadSetHourLayout = true
            self:_switchTimeLayout(isMinite,tl)
        end
    end
end

function numLabel:_switchTimeLayout( isMinite,tl )
    self.m_num5:setVisible(not isMinite)
    self.m_lastNum:setVisible(isMinite)

    for _,v in ipairs(tl) do
        v[1]:setPositionX(v[2])
    end
end


return numLabel