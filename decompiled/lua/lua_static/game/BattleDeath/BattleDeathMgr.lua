-- @Author:fenghaibin 
-- @Date: 2022-08-09
-- @Description: 战斗展示优化 信息管理类
local BattleDeathMgr = class("BattleDeathMgr")
local _instance = _instance or nil

function BattleDeathMgr.getInstance()
    if not _instance then 
        _instance = BattleDeathMgr.new() 
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function BattleDeathMgr:purge()
    self.m_firstInfo = nil
    self.m_secInfo = nil
    self.m_showTime = nil
    self.m_delayTimeTbl = nil
    self.m_moveTbl = nil
    self.m_scale = nil
end

function BattleDeathMgr:checkMail(dict)
    local contents = dict:objectForKey("contents"):getCString()
    if not string.isNilOrEmpty(contents) then
        local contentsData = utils.jsonDecode(contents)
        if contentsData and contentsData.defReport and contentsData.warPoint then
            local warPoint = atoi(contentsData.warPoint)
            local defReportTbl = contentsData.defReport
            if not table.isNilOrEmpty(defReportTbl) then
                local mergeTbl = self:parseData(defReportTbl)

                local picTbl = {}
                for idx = 1,8 do
                    local armPic = string.format("%s.png", idx)
                    table.insert(picTbl, armPic)
                end

                math.randomseed(tostring(os.time()):reverse():sub(1, 7))
                local deathTbl = {}
                local firstInfo = self:getFirstDeathInfo()
                local firtOrder = atoi(firstInfo[1])
                local iconKey = table.findVar(picTbl, mergeTbl[1].iconName)
                table.remove(picTbl, iconKey)
                deathTbl[firtOrder] = {
                    scale = firstInfo[2],
                    pos = self:getShowPosition(),
                    deathNum = mergeTbl[1].deathNum,
                    hurtNum = mergeTbl[1].hurtNum,
                    liveNum = mergeTbl[1].liveNum,
                    iconName = mergeTbl[1].iconName,
                }

                local secInfo = self:getSecDeathInfo()
                local secOrder = atoi(secInfo[1])
                deathTbl[secOrder] = {
                    scale = secInfo[2],
                    pos = self:getShowPosition(),
                    deathNum = mergeTbl[2] and mergeTbl[2].deathNum or 0,
                    hurtNum = mergeTbl[2] and mergeTbl[2].hurtNum or 0,
                    liveNum = mergeTbl[2] and mergeTbl[2].liveNum or 0,
                    iconName = mergeTbl[2] and mergeTbl[2].iconName or picTbl[1],
                }
                if mergeTbl[2] then
                    local idx = table.findVar(picTbl, mergeTbl[2].iconName)
                    table.remove(picTbl, idx)
                else
                    table.remove(picTbl, 1)
                end

                local curIdx = 0
                for i = 3, 8 do
                    repeat
                        curIdx = curIdx + 1
                    until table.isNilOrEmpty(deathTbl[curIdx])
                    deathTbl[curIdx] = {
                        scale = self:getShowSize(),
                        pos = self:getShowPosition(),
                        deathNum = mergeTbl[i] and mergeTbl[i].dead or 0,
                        hurtNum = mergeTbl[i] and mergeTbl[i].hurtNum or 0,
                        liveNum = mergeTbl[i] and mergeTbl[i].liveNum or 0,
                        iconName = mergeTbl[i] and mergeTbl[i].iconName or picTbl[1],
                    }
                    if mergeTbl[i] then
                        local idx = table.findVar(picTbl, mergeTbl[i].iconName)
                        table.remove(picTbl, idx)
                    else
                        table.remove(picTbl, 1)
                    end
                end

                for k,v in ipairs(deathTbl) do
                    v.delayTime = self:getDelayTime(k)
                    self:addShowNodes(warPoint, v)
                end 
            end
        end
    end
end

function BattleDeathMgr:parseData(defReportTbl)
    local mergeTbl = { }
    local tmpData = { }
    for _,v in ipairs(defReportTbl) do
        local armType = CCCommonUtilsForLua:call("getPropByIdGroup","arms", v.armId, "arm")
        if atoi(armType) <= 8 then
            if tmpData[armType] then
                tmpData[armType].deathNum = atoi(v.dead) + tmpData[armType].deathNum
                tmpData[armType].hurtNum = atoi(v.hurt) + tmpData[armType].hurtNum
                tmpData[armType].liveNum = atoi(v.num) + tmpData[armType].liveNum
            else
                tmpData[armType] = {
                    deathNum = atoi(v.dead),
                    hurtNum = atoi(v.hurt),
                    liveNum = atoi(v.num),
                    iconName = string.format("%s.png", armType),
                }
            end
        end
    end
    for _,data in pairs(tmpData) do
        table.insert(mergeTbl,data)
    end
    table.sort(mergeTbl, function(a,b)
        return atoi(a.deathNum) > atoi(b.deathNum)
    end)
    return mergeTbl
end

function BattleDeathMgr:addShowNodes( index, info )
	local world = WorldMapView:call("instance")
    if world == nil then return end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if cityInfo == nil then return end
    if cityInfo:getProperty("cityType") ~= WorldCityType.CityTile then return end
    local delayTime = info.delayTime
    world:runAction(utils.getDelayAction( delayTime, function (  )
        local pos = cityInfo:call("GetPositionInMap")    
        local under = Drequire('game.BattleDeath.BattleDeathNode'):create(info)
        under:setTag(index)
        under:setPosition(cc.p(pos.x + info.pos.x, pos.y + 100 + info.pos.x))
        under:setScale(info.scale)
        world:call("getTipSingleNode"):addChild(under, index)
        local showTime = self:getShowTime()
        local durationTime = atoi(showTime[1])
        local fadeTime = atoi(showTime[2])
        local delT = cc.DelayTime:create(durationTime)
        local fade_out = cc.FadeOut:create(fadeTime)
        local moveLen = self:getMoveLength()
        local move_to = cc.MoveTo:create(durationTime+fadeTime, ccp(under:getPositionX(),under:getPositionY()+moveLen))
        local function callback()
            under:removeFromParent()
        end
        local callfunc = cc.CallFunc:create(callback)
        under:setCascadeOpacityEnabled(true)
        local spwan = cc.Spawn:create(cc.Sequence:create(delT, fade_out, callfunc), move_to)
        under:runAction(spwan)
	end ))
end

function BattleDeathMgr:getFirstDeathInfo()
    if self.m_firstInfo then
        return self.m_firstInfo
    end
    local firstInfo = luaXmlController:getPropByIdGroup("data_config", "boomkill", "k1")
    if not string.isNilOrEmpty(firstInfo) then
        self.m_firstInfo = string.split(firstInfo, ';')
    end
    return self.m_firstInfo
end

function BattleDeathMgr:getSecDeathInfo()
    if self.m_secInfo then
        return self.m_secInfo
    end
    local secInfo = luaXmlController:getPropByIdGroup("data_config", "boomkill", "k2")
    if not string.isNilOrEmpty(secInfo) then
        self.m_secInfo = string.split(secInfo, ';')
    end
    return self.m_secInfo
end

function BattleDeathMgr:getShowPosition(sed)
    local border_x = atoi(luaXmlController:getPropByIdGroup("data_config", "boomkill", "k3"))
    local border_y = atoi(luaXmlController:getPropByIdGroup("data_config", "boomkill", "k4"))
    local cur_x = math.random(-border_x, border_x)
    local cur_y = math.random(-border_y, border_y)
    -- cclog("BattleDeathMgr:getShowPosition------x:"..cur_x..'------y:'..cur_y)
    return ccp(cur_x,cur_y)
end

function BattleDeathMgr:getShowTime()
    if self.m_showTime then
        return self.m_showTime
    end
    local showTime = luaXmlController:getPropByIdGroup("data_config", "boomkill", "k5")
    if not string.isNilOrEmpty(showTime) then
        self.m_showTime = string.split(showTime, ';')
    end
    return self.m_showTime
end

function BattleDeathMgr:getShowSize()
    if not self.m_scale then
        local sizeStr = luaXmlController:getPropByIdGroup("data_config", "boomkill", "k6")
        self.m_scale = string.split(sizeStr, ';')
    end
    if table.isNilOrEmpty(self.m_scale) or #self.m_scale ~= 2 then
        return 1
    end
    local minSize = atoi(self.m_scale[1])
    local maxSize = atoi(self.m_scale[2])
    local scale = math.random( minSize * 1000, maxSize * 1000 ) / 1000
    -- cclog("BattleDeathMgr:getShowSize------scale:"..scale)
    return scale
end

function BattleDeathMgr:getDelayTime(idx)
    if not self.m_delayTimeTbl then
        local delayTimeStr = luaXmlController:getPropByIdGroup("data_config", "boomkill", "k8")
        if not string.isNilOrEmpty(delayTimeStr) then
            self.m_delayTimeTbl = string.split(delayTimeStr, ';')
        end
    end
    return self.m_delayTimeTbl and atoi(self.m_delayTimeTbl[idx]) or 0
end

function BattleDeathMgr:getMoveLength()
    if not self.m_moveTbl then
        local moveStr = luaXmlController:getPropByIdGroup("data_config", "boomkill", "k9")
        if not string.isNilOrEmpty(moveStr) then
            self.m_moveTbl = string.split(moveStr, ';')
        end
    end
    if self.m_moveTbl and #self.m_moveTbl == 2 then
        local min_len = atoi(self.m_moveTbl[1])
        local max_len = atoi(self.m_moveTbl[2])
        local move_len = math.random(min_len, max_len)
        return move_len
    end
    return 0
end

return BattleDeathMgr