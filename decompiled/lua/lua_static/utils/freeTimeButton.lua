-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-11-19 13:56:51

--[[
    描述:对计时按钮封装,计时结束回调0 计时中回调传入coin值
    对外接口:
    create: param1: 实际btn, 
            param2: 时间cuo 或者 时间间隔 
            param3: 计时中回调的值
            param4: 点击回调函数

    setTimeStamp: 时间cuo 有变化时 调用些方法更新
    onClick: 按钮点击时调用
    getCDComp: 返回计时组件
    
    button结构参考 GoldBasinNafu下 m_oneTime 按钮,通过tag识别各子结点
]]

local child_tag = utils.toNumberEnum({
    {"CDTimeTxt",1},
    {"CoinTxt",2},
    {"CoinImage",3},
    {"FreeDesc",4},
    {"CurrentFree",5},
})

local freeTimeButton = class("freeTimeButton")
utils.freeTimeButton = freeTimeButton

function freeTimeButton.create(btn,timeStamp,coins,callback)
    assert(btn)
    local ret = freeTimeButton.new()
    ret:initWithParam(btn,timeStamp,coins,callback,timeEndCallback)
    return ret
end

function freeTimeButton:initWithParam(btn,timeStamp,coins,callback,timeEndCallback)
    
    self.m_innerBtn = btn
    self.m_costWhenNotFree = coins
    self.m_callback = callback
    self.m_timeEndCallback = timeEndCallback

    local inner_mt = getmetatable(btn)
    inner_mt.setTimeStamp = handler(self, self.setTimeStamps)

    timeStamp = timeStamp or 0

    if btn.m_uiarrs then
        self.m_uiarrs = btn.m_uiarrs
    else
        local t = {}
        t[child_tag.CDTimeTxt] = btn:getChildByTag(child_tag.CDTimeTxt)
        t[child_tag.CoinTxt] = btn:getChildByTag(child_tag.CoinTxt)
        t[child_tag.CoinImage] = btn:getChildByTag(child_tag.CoinImage)
        t[child_tag.FreeDesc] = btn:getChildByTag(child_tag.FreeDesc)
        self.m_uiarrs = t
    end


    self:_setFreeButton(timeStamp)
end

function freeTimeButton:setTimeStamp( timeStamp )
    self:_setFreeButton(timeStamp)
end

function freeTimeButton:onClick(  )
    cclog("freeTimeButton:onClick %s",self.m_curCoinNum)
    if self.m_callback then
        self.m_callback(self.m_curCoinNum)
    end
end

function freeTimeButton:getCDComp(  )
    return self.m_freeComp
end

--[[
    private function start
]]

function freeTimeButton:_setFreeButton( timeStamp )
    timeStamp = timeStamp or 0
    local timeNow = utils.timeNow()
    local leftTime = timeStamp - timeNow
    local canFree = leftTime <= 0
    
    for k,v in ipairs(self.m_uiarrs) do
        if k == child_tag.FreeDesc or k == child_tag.CurrentFree then
            v:setVisible(canFree)
        else
            v:setVisible(not canFree)
        end
    end

    if not canFree then
        self:_setButtonUseCoin(true,tonumber(self.m_costWhenNotFree))
        self:_refreshFreeCD(timeStamp)
    else
        self:_setButtonUseCoin(false,0)
    end
end

function freeTimeButton:_setButtonUseCoin( isUse,coinNum )
    local _,txt1,spr1 = unpack(self.m_uiarrs)
    spr1:setVisible(isUse)
    txt1:setString(utils.splitNum(coinNum))
    self.m_curCoinNum = isUse and coinNum or 0
end

function freeTimeButton:_refreshFreeCD( timeStamp )
    local t2 = self.m_uiarrs[child_tag.CDTimeTxt]
    local tc = self.m_freeComp
    if not tc then
        tc = utils.attachCDForLabel(t2,timeStamp,{{func = function (  )
            self:_setFreeButton(0)
            if self.m_timeEndCallback then
                self.m_timeEndCallback()
            end
        end}})
        self.m_freeComp = tc
    else
        tc:reset(timeStamp)
    end
end

--[[
    private function end
]]

return freeTimeButton