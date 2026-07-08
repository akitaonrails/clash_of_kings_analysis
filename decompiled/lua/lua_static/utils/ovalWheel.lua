-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-07-03 10:57:09

--[[
    描述:椭圆组件
    对外接口:
]]

local ovalWheel = class("ovalWheel",cc.Node)
utils.ovalWheel = ovalWheel
ovalWheel.__index = ovalWheel

local PI = math.pi
local PI_M2 = 2*PI
local PI_D2 = PI / 2
local PI_23 = PI + PI_D2

function ovalWheel.create(oSize,calls,scale_param,init_offset_rota)

    local ret = ovalWheel.new()
    ret:initWithParam(oSize,calls,scale_param,init_offset_rota)
    return ret
end

function ovalWheel:initWithParam(oSize,calls,scale_param,init_offset_rota)
    assert(oSize.width)
    assert(oSize.height)

    self.m_calls = calls or {}
    self.m_nodeInfo = {}
    local touchLayer = cc.LayerColor:create(cc.c4b(255, 0, 0,122), oSize.width, oSize.height)
    self:addChild(touchLayer)
    self.m_touchLayer = touchLayer
    self.m_scale_param = scale_param or {0.5,1}
    self.m_actTag = 1
    self.m_autoTag = 2
    self.m_bounceTag = 3
    self.m_centerTag = 4


    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            -- return self:onTouchBegan(x, y)
            if isTouchInside(touchLayer, x, y) then
                self.m_prevPos = {x,y}
                self.m_startPos = cc.p(x,y)
                self:tryCleanAllActs()
                self.m_moveSolong = nil
                return true
            end
        elseif eventType == "moved" then
            --self:onTouchMoved(x, y)
            
            if self.m_prevPos and isTouchInside(touchLayer, x, y) then
                -- cclog("ovalWheel touch moved")
                local prev = self.m_prevPos
                local now = {x,y}
                self:moveToRota(prev,now)
                self.m_prevPos = now
            end
        elseif eventType == "ended" then
            -- cclog("ovalWheel touch ended")
            if not utils.lengthBetween2DotsLeValue(self.m_startPos,cc.p(x,y),10) then
                self.m_moveSolong = true
            end
            if self.m_nowRunning ~= "center" then
                self:setBonusAct()
            end
            -- self:adjustAfterMove()
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)


    local oval_a = oSize.width/2
    local oval_b = oSize.height/2
    self.m_centerPos = cc.p(oSize.width/2,oSize.height/2)
    self.m_oval_a = oval_a
    self.m_oval_b = oval_b

    self.m_curRotate = 0
    self.m_startRotate = - PI_D2 + (init_offset_rota or 0)
    self.m_direction = 1
    self.m_lastMoveDir = self.m_direction
    self.m_interval = 2
    self.m_autoSpinTime = 1
    

    self:reAvgAngle()
    self.m_maxOffset = self.m_ave_angel/3
    self:setOvalRota(0)
    self.m_enableAutoSpin = true
    self:_setAutoSpin(true)

    self:setDebug(false)
end

function ovalWheel:tryCleanAllActs(  )
    self:tryCleanAdjustAct()
    self:tryCleanAutoAct()
    self:tryCleanBonuceAct()
    self:tryCleanCenterAct()
end

--[[
    设置是否自动 转动
]]

function ovalWheel:enableAutoSpin( isEnable )
    self.m_enableAutoSpin = isEnable
    if not isEnable then
        self:tryCleanAutoAct()
    end
end

function ovalWheel:enableTouch( isTouch )
    self.m_touchLayer:setTouchEnabled(not not isTouch)
end

function ovalWheel:setDirection( dir )
    assert(dir == 1 or dir == -1,'direction should be 1 or -1')
    self.m_direction = dir
    self.m_lastMoveDir = self.m_direction
end

--[[
    内部方法,外部不要使用,请使用 enableAutoSpin
]]
function ovalWheel:_setAutoSpin( isAuto, interval )
    self.m_interval = interval or self.m_interval
    self:tryCleanAutoAct()
    if self.m_enableAutoSpin and isAuto and self.m_interval and self.m_interval > 0 then
        local dr = self.m_ave_angel * (- self.m_direction)
        local nowRota = self.m_curRotate
        -- local endRota = nowRota + self.m_ave_angel * (- self.m_direction)


        local auAct = cc.RepeatForever:create( cc.Sequence:create(cc.DelayTime:create(self.m_interval),cc.ActionFloat:create(self.m_autoSpinTime,0,dr,function ( v )
            if not nowRota then
                nowRota = self.m_curRotate
            end
            self:setOvalRota(nowRota+v)
        end),cc.CallFunc:create(function (  )
            nowRota = nil
        end)))
        auAct:setTag(self.m_autoTag)
        self:runAction(auAct)
    end
end

function ovalWheel:moveToRota( prev,now )
    local px,py = unpack(prev)
    local nx,ny = unpack(now)

    local tx,ty = nx - px, ny - py
    local dx,dy = math.abs(tx),math.abs(ty)
    
    self.m_lastMoveDir = tx > 0 and self.m_direction or - self.m_direction
    local ps = math.numInRange(tx * 0.01,-self.m_maxOffset,self.m_maxOffset) --dx < dy and ty or tx
    self.m_lastSpeed = ps
    local rota = self:cal_rota(self.m_curRotate or 0,ps)
    self:setOvalRota(rota)
end

function ovalWheel:setBonusAct(  )
    self:tryCleanBonuceAct()
    local bonuceTime = 0.2
    local nowRota = self.m_curRotate
    local auAct = cc.Sequence:create(cc.ActionFloat:create(bonuceTime,0,self.m_lastSpeed or 0,function ( v )
        self:setOvalRota(nowRota + v)
    end),cc.CallFunc:create(function (  )
        self:adjustAfterMove()
    end))

    -- local auAct2 = cc.Sequence:create(cc.DelayTime:create(bonuceTime),cc.CallFunc:create(function (  )
    --     self:adjustAfterMove()
    -- end))
    -- auAct2:setTag(self.m_bounceTag + 1)

    auAct:setTag(self.m_bounceTag)
    self:runAction(auAct)
    -- self:runAction(auAct2)
end

function ovalWheel:setOvalRota( rota )
    -- local rota = self:cal_rota((self.m_curRotate or 0) , rota)
    self.m_curRotate = rota

    local ave_angle = self.m_ave_angel
    local cx,cy = self.m_centerPos.x,self.m_centerPos.y
    local a,b = self.m_oval_a,self.m_oval_b
    local min_s,max_s = unpack(self.m_scale_param)
    local startRotate = self.m_startRotate

    for i,cb in ipairs(self.m_calls) do
        local tr = (startRotate + (i - 1) * ave_angle + rota) % PI_M2
        local bm = math.sin(tr)
        local tx,ty = cx + a * math.cos(tr), cy + b * bm
        local ts = min_s + (max_s - min_s) * (-bm + 1) / 2
        local tz = math.floor(ts * 1000)
        -- cclog("setOvalRota (%s: %s,%s)",math.radian2angle(tr),tx,ty)
        cb(tx,ty,ts,tz)
        self.m_nodeInfo[i] = tr
    end

end

function ovalWheel:centerIndex( idx )
    if self.m_nowRunning == "center" then
        return
    end

    -- cclog("centerIndex m_moveSolong is %s",self.m_moveSolong)
    if self.m_moveSolong then
        return
    end

    assert(idx)
    assert(idx >= 1 and idx <= #self.m_calls,'idx out of range')
    local tr = self.m_nodeInfo[idx]
    -- cclog("tr compare %s,%s,%s",self.m_nodeInfo[idx-1]/PI,self.m_nodeInfo[idx]/PI,self.m_nodeInfo[idx+1]/PI)

    local inLeft = tr >= PI_D2 and tr < PI_23
    local rota_ = inLeft and PI_23 - tr or (tr >= PI_23 and PI_23 - tr or -PI_D2 - tr)
    local now_r = self.m_curRotate
    local end_r = now_r + rota_

    -- cclog("centerIndex of %s,%s %save_angel ",idx,rota_,rota_/self.m_ave_angel)
    self:tryCleanAllActs()
    local act = cc.Sequence:create( cc.ActionFloat:create(1,now_r,end_r,function ( v )
        self:setOvalRota(v)
    end),cc.CallFunc:create(function (  )
        self.m_nowRunning = nil
        self:_setAutoSpin(true)
    end))
    act:setTag(self.m_centerTag)
    self:runAction(act)
    self.m_nowRunning = "center"
end

function ovalWheel:adjustAfterMove(  )
    local nodeInfo = self.m_nodeInfo

    local min_agle,min_idx = PI_M2,nil
    for i,v in ipairs(self.m_calls) do
        local tr = nodeInfo[i]
        local tr1 = math.abs(tr - PI_23)
        if tr1 < min_agle then
            -- cclog("set min_agle %s,%s",i,tr1)
            min_agle = tr1
            min_idx = i
        end
    end

    utils.dump(nodeInfo,"nodeInfo is " .. min_idx)

    -- for _,v in ipairs(nodeInfo) do
    --     cclog("nodeInfo %sPI",v/PI)
    -- end

    local da = PI_23 - nodeInfo[min_idx]
    -- cclog("daaaaaaa is %sPi min_idx %s",da/PI,nodeInfo[min_idx]/PI)
    local start_ang,end_ang = 0,da
    -- self.m_curRotate,self:cal_rota( self.m_curRotate , da)
    self:tryCleanAdjustAct()

    local start_rota = self.m_curRotate
    local te = cc.Sequence:create(cc.ActionFloat:create(0.5,start_ang,end_ang,function ( v )
        self:setOvalRota(self:cal_rota(start_rota,v))
    end),cc.CallFunc:create(function (  )
        self:_setAutoSpin(true)
    end))
    te:setTag(self.m_actTag)

    -- local te = cc.EaseIn:create(cc.Sequence:create(cc.ActionFloat:create(0.5,start_ang,end_ang,function ( v )
    --     self:setOvalRota(v)
    -- end),cc.CallFunc:create(function (  )
    --     cclog("adjustAfterMove end")
    -- end)),2)
    self:runAction(te)
    
end

function ovalWheel:tryCleanAdjustAct(  )
    if self:getActionByTag(self.m_actTag) then
        self:stopActionByTag(self.m_actTag)
    end
end

function ovalWheel:tryCleanAutoAct(  )
    if self:getActionByTag(self.m_autoTag) then
        self:stopActionByTag(self.m_autoTag)
    end
end

function ovalWheel:tryCleanBonuceAct(  )
    if self:getActionByTag(self.m_bounceTag) then
        self:stopActionByTag(self.m_bounceTag)
    end
end

function ovalWheel:tryCleanCenterAct(  )
    if self:getActionByTag(self.m_centerTag) then
        self:stopActionByTag(self.m_centerTag)
    end
    self.m_nowRunning = nil
end

function ovalWheel:addCall( tc )
    table.insert(self.m_calls,tc)
end

function ovalWheel:removeCall( tc )
    table.removebyvalue(self.m_calls,tc)
end

function ovalWheel:reAvgAngle(  )
    local call_len = #self.m_calls
    if call_len == 0 then
        return
    end

    local ave_angle = PI_M2 / call_len
    self.m_ave_angel = ave_angle
end

function ovalWheel:cal_rota( rot1,rot2 )
    return (rot1 + rot2) % PI_M2
end

function ovalWheel:setDebug( isDebug )
    local opa = isDebug and 122 or 0
    self.m_touchLayer:setOpacity(opa)
end

return ovalWheel